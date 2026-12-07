/*  lesson.pl -- Lesson 22: Mr. Owl's quiz shell.

    A shell is one general program that runs many applications.  The
    applications are data: each quiz is a card box (a text file of
    Prolog terms) in quizzes/.  The shell has two phases:

      setup      load_quiz(File)  reads the cards and stores them as
                                  quiz_title/1, question/3, feedback/3
      execution  play_quiz(In, Out, Score)  asks the questions, reads the
                                  answers, adds up the points and gives
                                  the feedback for the total

    Every predicate that talks to the player takes the input and output
    streams as arguments, so the tests can play a whole quiz from a
    string.  quiz/1 is the keyboard version.

    Load it with:   swipl lessons/22-quiz-shell/lesson.pl
    Then play:      ?- quiz(quizzes('village.txt')).
*/

:- ensure_loaded('../../village/village').

%   quizzes('village.txt') names a card box in this lesson's quizzes/
%   folder, wherever Prolog was started from: a path alias, like a
%   named directory.

:- prolog_load_context(directory, Here),
   directory_file_path(Here, quizzes, Box),
   (   user:file_search_path(quizzes, Box)
   ->  true
   ;   asserta(user:file_search_path(quizzes, Box))
   ).


/* ---------------------------------------------------------------------
   The facts the setup phase creates: one table per kind of card
   --------------------------------------------------------------------- */

:- dynamic quiz_title/1, question/3, feedback/3.

%!  quiz_title(?Title)
%
%   CREATE TABLE quiz (title).  One row.

%!  question(?Text, ?Answers, ?MaxPoints)
%
%   Answers is a list of ans(Answer, Points).  MaxPoints is the best
%   score this question can give, worked out while the cards are read.

%!  feedback(?Low, ?High, ?Message)
%
%   A total from Low to High (both included) earns Message.

%!  clear_quiz
%
%   TRUNCATE all three tables, so a new card box starts from nothing.

clear_quiz :-
    retractall(quiz_title(_)),
    retractall(question(_, _, _)),
    retractall(feedback(_, _, _)).


/* ---------------------------------------------------------------------
   Setup phase: read the card box
   --------------------------------------------------------------------- */

%!  load_quiz(+Spec)
%
%   Replace the quiz in memory by the one in the file Spec, a plain path
%   or quizzes(Name) (≈ TRUNCATE + LOAD DATA).

load_quiz(Spec) :-
    absolute_file_name(Spec, File, [access(read)]),
    setup_call_cleanup(open(File, read, In),
                       read_quiz(In),
                       close(In)).

read_quiz(In) :-
    clear_quiz,
    read(In, Title),
    assertz(quiz_title(Title)),
    read_questions(In),
    read_feedback(In).

%!  read_questions(+In)
%
%   A repeat loop: read a question text, store the question, and stop
%   once the text was the marker endquestions.  It works only because
%   read/2 and assertz/1 are side effects that backtracking never undoes.

read_questions(In) :-
    repeat,
        read(In, Text),
        store_question(In, Text),
        Text == endquestions,
    !.

store_question(_, endquestions) :- !.
store_question(_, end_of_file) :- !,
    throw(quiz_error(missing_marker(endquestions))).
store_question(In, Text) :-
    read_answers(In, -inf, Answers, Max),
    assertz(question(Text, Answers, Max)).

%!  read_answers(+In, +MaxSoFar, -Answers, -Max)
%
%   Recursion: read Answer. Points. pairs up to the marker end.  The best
%   points so far travel along as an accumulator; -inf is where a running
%   maximum starts, because max(-inf, P) = P.

read_answers(In, MaxSoFar, Answers, Max) :-
    read(In, Answer),
    (   Answer == end
    ->  Answers = [],
        Max = MaxSoFar
    ;   Answer == end_of_file
    ->  throw(quiz_error(missing_marker(end)))
    ;   read(In, Points),
        Max1 is max(MaxSoFar, Points),
        Answers = [ans(Answer, Points) | Rest],
        read_answers(In, Max1, Rest, Max)
    ).

%!  read_feedback(+In)
%
%   Recursion again: Low. High. Message. triples up to endmarkscheme.

read_feedback(In) :-
    read(In, Low),
    (   Low == endmarkscheme
    ->  true
    ;   Low == end_of_file
    ->  throw(quiz_error(missing_marker(endmarkscheme)))
    ;   read(In, High),
        read(In, Message),
        assertz(feedback(Low, High, Message)),
        read_feedback(In)
    ).


/* ---------------------------------------------------------------------
   Checking the cards: the CHECK constraints of the quiz
   --------------------------------------------------------------------- */

%!  total_points(-Total)
%
%   The best possible total: SELECT SUM(max_points) FROM questions.

total_points(Total) :-
    aggregate_all(sum(Max), question(_, _, Max), Total).

%!  quiz_problem(?Problem)
%
%   One answer per broken rule, like a query that returns the rows that
%   violate a CHECK constraint.

quiz_problem(too_few_answers(Text)) :-
    question(Text, Answers, _),
    length(Answers, N),
    N < 2.
quiz_problem(no_feedback_for(Score)) :-
    total_points(Total),
    between(0, Total, Score),
    \+ feedback_covers(Score).
quiz_problem(two_feedbacks_for(Score)) :-
    total_points(Total),
    between(0, Total, Score),
    aggregate_all(count, feedback_covers(Score), N),
    N > 1.

feedback_covers(Score) :-
    feedback(Low, High, _),
    between(Low, High, Score).

%!  valid_quiz
%
%   No problem can be found: \+ is NOT EXISTS (lesson 10).

valid_quiz :-
    \+ quiz_problem(_).

%!  every_question_has_choices
%
%   The same first rule, said with forall/2: for every question, at least
%   two answers.

every_question_has_choices :-
    forall(question(_, Answers, _),
           ( length(Answers, N), N >= 2 )).


/* ---------------------------------------------------------------------
   Execution phase: one question
   --------------------------------------------------------------------- */

%!  ask_question(+In, +Out, +Question, -Points)
%
%   Show the question and its answers, read answers until one of them is
%   given, and say how many points it earned.

ask_question(In, Out, question(Text, Answers, Max), Points) :-
    format(Out, "~w~n", [Text]),
    answer_words(Answers, Words),
    atomic_list_concat(Words, ', ', Choices),
    format(Out, "Possible answers: ~w~n", [Choices]),
    score_answer(In, Out, Answers, Max, Points).

%!  score_answer(+In, +Out, +Answers, +Max, -Points)
%
%   Read the player's choice and tell them what it was worth.

score_answer(In, Out, Answers, Max, Points) :-
    answer_words(Answers, Words),
    ask_choice(In, Out, Words, Word),
    points_for(Word, Answers, Points),
    format(Out, "You chose ~w: ~w points out of ~w.~n~n", [Word, Points, Max]).

points_for(Word, Answers, Points) :-
    member(ans(Answer, Points), Answers),
    answer_word(Answer, Word),
    !.

%!  ask_choice(+In, +Out, +Allowed, -Choice)
%
%   Read whole lines until one of them, tidied up, is in Allowed.  The
%   player types plain words: no quotes and no full stop, unlike read/1.

ask_choice(In, Out, Allowed, Choice) :-
    format(Out, "Your answer?~n", []),
    read_line_to_string(In, Line),
    (   Line == end_of_file
    ->  throw(quiz_error(no_more_input))
    ;   tidy_line(Line, Word),
        memberchk(Word, Allowed)
    ->  Choice = Word
    ;   format(Out, "Hmm, \"~w\" is not one of the answers. Try again!~n", [Line]),
        ask_choice(In, Out, Allowed, Choice)
    ).

%!  tidy_line(+Line, -Word)
%
%   "  Bruno " becomes bruno: no outer spaces, lower case.

tidy_line(Line, Word) :-
    normalize_space(atom(Trimmed), Line),
    downcase_atom(Trimmed, Word).

%!  answer_word(?Answer, ?Word)
%
%   How the player types an answer: 70 is typed as '70'.

answer_word(Answer, Word) :-
    format(atom(Text), "~w", [Answer]),
    downcase_atom(Text, Word).

answer_words(Answers, Words) :-
    findall(Word, ( member(ans(Answer, _), Answers),
                    answer_word(Answer, Word) ),
            Words).


/* ---------------------------------------------------------------------
   Execution phase: the whole game, two ways to keep the score
   --------------------------------------------------------------------- */

%!  play_quiz(+In, +Out, -Score)
%
%   The pure way: the score travels through foldl/4 as an accumulator.

play_quiz(In, Out, Score) :-
    quiz_title(Title),
    format(Out, "~w~n~n", [Title]),
    findall(question(Text, Answers, Max), question(Text, Answers, Max), Questions),
    foldl(add_question_points(In, Out), Questions, 0, Score),
    finish(Out, Score).

add_question_points(In, Out, Question, Score0, Score) :-
    ask_question(In, Out, Question, Points),
    Score is Score0 + Points.

%!  finish(+Out, +Score)
%
%   The total and the feedback whose range holds it:
%   JOIN feedback ON score BETWEEN low AND high.

finish(Out, Score) :-
    total_points(Total),
    format(Out, "Your total is ~w points out of ~w.~n", [Score, Total]),
    (   feedback(Low, High, Message),
        between(Low, High, Score)
    ->  format(Out, "~w~n", [Message])
    ;   throw(quiz_error(no_feedback_for(Score)))
    ).

%!  play_quiz_scoreboard(+In, +Out)
%
%   The old way: a failure-driven loop over the questions, with the
%   running score kept in a dynamic scoreboard/1 fact.

:- dynamic scoreboard/1.

play_quiz_scoreboard(In, Out) :-
    retractall(scoreboard(_)),
    assertz(scoreboard(0)),
    quiz_title(Title),
    format(Out, "~w~n~n", [Title]),
    ask_every_question(In, Out),
    scoreboard(Score),
    finish(Out, Score).

ask_every_question(In, Out) :-
    question(Text, Answers, Max),
    ask_question(In, Out, question(Text, Answers, Max), Points),
    retract(scoreboard(Old)),
    New is Old + Points,
    assertz(scoreboard(New)),
    fail.
ask_every_question(_, _).


/* ---------------------------------------------------------------------
   The keyboard version
   --------------------------------------------------------------------- */

%   How a quiz_error(Problem) is printed when nobody catches it.

:- multifile prolog:message//1.

prolog:message(quiz_error(Problem)) -->
    [ 'Quiz problem: ~q'-[Problem] ].

%!  quiz(+File)
%
%   Load a card box, refuse broken cards, then play at the keyboard.

quiz(File) :-
    load_quiz(File),
    (   quiz_problem(Problem)
    ->  throw(quiz_error(Problem))
    ;   play_quiz(user_input, user_output, _)
    ).


/* ---------------------------------------------------------------------
   Content for a second shell: "Guess the villager" (exercise 22.6)
   --------------------------------------------------------------------- */

%!  guess_question(?Question, ?Trait)
%
%   Yes/no questions, in the order the guesser may ask them.  Like the
%   quiz cards, they are data: add a question and the game knows more.

guess_question('Is it a bear?',                   kind(bear)).
guess_question('Does it live on Meadow Lane?',    street(meadow_lane)).
guess_question('Is it older than 10?',            older_than(10)).
guess_question('Does it live in the blue house?', house(blue_house)).
guess_question('Does it like carrots?',           likes(carrot)).
guess_question('Does it like apples?',            likes(apple)).
guess_question('Is it older than 50?',            older_than(50)).

%!  trait_of(+Trait, ?Animal)
%
%   What each kind of Trait means, read from the village tables.

trait_of(kind(Kind), Animal) :-
    animal(Animal, Kind, _, _).
trait_of(street(Street), Animal) :-
    animal(Animal, _, _, House),
    house(House, Street).
trait_of(older_than(Years), Animal) :-
    animal(Animal, _, Age, _),
    Age > Years.
trait_of(house(House), Animal) :-
    animal(Animal, _, _, House).
trait_of(likes(Food), Animal) :-
    likes(Animal, Food).
