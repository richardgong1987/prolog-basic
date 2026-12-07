/*  Lesson 22 exercises -- Capstone: a quiz shell.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/22-quiz-shell/exercises.pl

    lesson.pl is loaded too: load_quiz/1, clear_quiz/0, question/3,
    feedback/3, total_points/1, ask_choice/4, score_answer/5,
    answer_words/2, finish/2, guess_question/2 and trait_of/2 are ready to
    use.  quizzes('village.txt') names a card box in quizzes/.
    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
    Exercise illustration: [README.md#exercise-illustration](README.md#exercise-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 22.1 ★  best_answer(?Text, ?Answer)

    Mr. Owl wants an answer key.  Answer is the answer to the question
    Text that earns the most points.

        ?- load_quiz(quizzes('village.txt')),
           best_answer('How old is Grandma Rosie?', A).
        A = 70.

    Hint: question/3 already stores the best points of each question.
*/

best_answer(_Text, _Answer) :- fail.                    % TODO


/*  Exercise 22.2 ★  answers_text(+Answers, -Text)

    Answers is a list of ans(Answer, Points).  Text lists the answers the
    way people say them: commas between them and "and" before the last.

        ?- answers_text([ans(rabbit, 0), ans(bear, 10), ans(owl, 0)], T).
        T = 'rabbit, bear and owl'.
        ?- answers_text([ans(yes, 5), ans(no, 0)], T).
        T = 'yes and no'.
        ?- answers_text([ans(bruno, 10)], T).
        T = bruno.

    It fails for an empty list.  Numbers count too: 7, 40 and 70.

    Hint: answer_words/2 gives the words; append/3 can split off the last.
*/

answers_text(_Answers, _Text) :- fail.                  % TODO


/*  Exercise 22.3 ★★  load_cards(+Spec)

    Teddy wrote the village quiz another way (quizzes/village-cards.txt):
    every card is one whole term, and there are no markers.

        quiz_title('How well do you know Acorn Village?').
        question('Who lives in the green house with Teddy?',
                 [ans(tom, 0), ans(lily, 0), ans(bruno, 10)]).
        feedback(0, 15, 'Come and visit Acorn Village more often!').

    load_cards/1 replaces the quiz in memory by the cards in the file and
    must store exactly the facts load_quiz/1 stores for village.txt --
    question/3 included, so you must work out the best points yourself.
    A card of any other kind throws quiz_error(unknown_card(Card)).

    Hint: absolute_file_name/3 turns quizzes(Name) into a real path, as
    load_quiz/1 does.  Read terms until end_of_file (lesson 18).
*/

load_cards(_Spec) :- fail.                              % TODO


/*  Exercise 22.4 ★★  play_numbered(+In, +Out, -Score)

    Like play_quiz/3, but every question gets its number and the answers
    are listed with answers_text/2:

        Question 1. Who lives in the green house with Teddy?
        Possible answers are tom, lily and bruno
        Your answer?

    Score is the total; finish/2 prints it with the feedback.

    Hint: numlist/3 and pairs_keys_values/3 attach the numbers; then
    foldl/4 as in play_quiz/3.  score_answer/5 does the reading.
*/

play_numbered(_In, _Out, _Score) :- fail.               % TODO


/*  Exercise 22.5 ★★  save_quiz(+File)

    The setup phase in reverse: write the quiz now in memory to File in
    the marker format (title, questions each ending with end,
    endquestions, the feedback ranges, endmarkscheme), so that
    load_quiz(File) gives back exactly the same facts.

    Hint: format/3 with ~q writes 'How old is Grandma Rosie?' with its
    quotes.  Every term needs a full stop and then a space or new line.
*/

save_quiz(_File) :- fail.                               % TODO


/*  Exercise 22.6 ★★★  guess(+In, +Out, -Animal)

    See README.md#exercise-illustration for the illustrated scene.
    Coco thinks of a villager; the shell asks yes/no questions until only
    one villager is left, then prints "It is Name!".  The questions are
    data: guess_question(Question, Trait) in lesson.pl, and
    trait_of(Trait, Animal) says who has the trait.

      - Start with every animal/4 name, in the table's order.
      - Go through the questions in order.  Skip a question when its
        answer is the same for everybody still left: it tells nothing.
      - Read the reply with ask_choice(In, Out, [yes, no], Reply).
      - With one animal left, print "It is Name!" and stop.  With no
        questions left and several animals, print "I give up!" and fail.

        Coco thinks of teddy; the player types yes, then no:
        Is it a bear?
        Your answer?
        Is it older than 10?
        Your answer?
        It is teddy!

    Hint: partition/4 splits a list by a goal: partition(trait_of(T),
    Animals, Yes, No).
*/

guess(_In, _Out, _Animal) :- fail.                      % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
