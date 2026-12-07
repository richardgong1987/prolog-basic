/*  Lesson 22 solutions -- Capstone: a quiz shell.

    Check them:  swipl -g run_tests -t halt lessons/22-quiz-shell/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 22.1 -- the answer key.  question/3 already knows the best
%   score of each question, so the best answer is the one worth exactly
%   that many points: a join on two columns.

best_answer(Text, Answer) :-
    question(Text, Answers, Max),
    member(ans(Answer, Max), Answers).


%   Exercise 22.2 -- split off the last word, join the rest with commas,
%   then glue them together with "and".  answer_words/2 (lesson.pl) turns
%   numbers such as 70 into the words a player types.  once/1: there is
%   only one way to split off the last word, so leave no choice point.
%   An empty list has no last word, so answers_text([], _) fails.

answers_text(Answers, Text) :-
    answer_words(Answers, Words),
    once(append(Front, [Last], Words)),
    (   Front == []
    ->  Text = Last
    ;   atomic_list_concat(Front, ', ', FrontText),
        atomic_list_concat([FrontText, ' and ', Last], Text)
    ).


%   Exercise 22.3 -- one card is one term, so the reader is the plain
%   read-until-end_of_file loop.  The best points of a question are not on
%   the card, so they are computed: aggregate_all(max) over the answers.
%   An unknown card is an error, not something to skip silently.

load_cards(Spec) :-
    absolute_file_name(Spec, File, [access(read)]),
    clear_quiz,
    setup_call_cleanup(open(File, read, In),
                       read_cards(In),
                       close(In)).

read_cards(In) :-
    read(In, Card),
    (   Card == end_of_file
    ->  true
    ;   store_card(Card),
        read_cards(In)
    ).

store_card(quiz_title(Title)) :- !,
    assertz(quiz_title(Title)).
store_card(question(Text, Answers)) :- !,
    aggregate_all(max(Points), member(ans(_, Points), Answers), Max),
    assertz(question(Text, Answers, Max)).
store_card(feedback(Low, High, Message)) :- !,
    assertz(feedback(Low, High, Message)).
store_card(Card) :-
    throw(quiz_error(unknown_card(Card))).


%   Exercise 22.4 -- number the questions by pairing them with 1..N, then
%   fold over the pairs exactly as play_quiz/3 folds over the questions.
%   score_answer/5 and finish/2 come from lesson.pl unchanged.

play_numbered(In, Out, Score) :-
    quiz_title(Title),
    format(Out, "~w~n~n", [Title]),
    findall(question(Text, Answers, Max), question(Text, Answers, Max), Questions),
    length(Questions, Count),
    numlist(1, Count, Numbers),
    pairs_keys_values(Numbered, Numbers, Questions),
    foldl(add_numbered_points(In, Out), Numbered, 0, Score),
    finish(Out, Score).

add_numbered_points(In, Out, Number-question(Text, Answers, Max), Score0, Score) :-
    format(Out, "Question ~w. ~w~n", [Number, Text]),
    answers_text(Answers, Choices),
    format(Out, "Possible answers are ~w~n", [Choices]),
    score_answer(In, Out, Answers, Max, Points),
    Score is Score0 + Points.


%   Exercise 22.5 -- the setup phase in reverse.  ~q quotes what needs
%   quotes, so read/2 gets back exactly the same terms.  Every term ends
%   with a full stop and a space, as read/2 expects.

save_quiz(File) :-
    setup_call_cleanup(open(File, write, Out),
                       write_quiz(Out),
                       close(Out)).

write_quiz(Out) :-
    quiz_title(Title),
    format(Out, "~q.~n~n", [Title]),
    forall(question(Text, Answers, _),
           write_question(Out, Text, Answers)),
    format(Out, "endquestions.~n~n", []),
    forall(feedback(Low, High, Message),
           format(Out, "~q. ~q. ~q.~n", [Low, High, Message])),
    format(Out, "~nendmarkscheme.~n", []).

write_question(Out, Text, Answers) :-
    format(Out, "~q.~n   ", [Text]),
    forall(member(ans(Answer, Points), Answers),
           format(Out, " ~q. ~q.  ", [Answer, Points])),
    format(Out, " end.~n", []).


%   Exercise 22.6 -- the shell idea used for guessing.  Content: the
%   guess_question/2 and trait_of/2 facts in lesson.pl.  Engine: keep the
%   animals that are still possible; ask the next question only if it
%   splits them (some yes, some no); stop when one is left.

guess(In, Out, Animal) :-
    findall(Name, animal(Name, _, _, _), Candidates),
    findall(Question-Trait, guess_question(Question, Trait), Questions),
    narrow(Questions, Candidates, In, Out, Animal).

narrow(_, [Animal], _, Out, Animal) :- !,
    format(Out, "It is ~w!~n", [Animal]).
narrow([], _, _, Out, _) :-
    format(Out, "I give up!~n", []),
    fail.
narrow([Question-Trait | Questions], Candidates, In, Out, Animal) :-
    partition(trait_of(Trait), Candidates, Yes, No),
    (   Yes \== [], No \== []
    ->  format(Out, "~w~n", [Question]),
        ask_choice(In, Out, [yes, no], Reply),
        (   Reply == yes
        ->  Left = Yes
        ;   Left = No
        ),
        narrow(Questions, Left, In, Out, Animal)
    ;   narrow(Questions, Candidates, In, Out, Animal)   % tells us nothing new
    ).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
