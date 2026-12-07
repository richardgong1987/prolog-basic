/*  Lesson 20 exercises -- Grammar rules: reading sentences (DCG).

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/20-grammars/exercises.pl

    lesson.pl is loaded too: sentence//0, sentence//1, noun//2,
    adjective_list//1, animal_name//1, words/2, statement//1, question//1,
    optional_question_mark//0 and reply/2 are ready to use.
    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
    Exercise illustration: [README.md#exercise-illustration](README.md#exercise-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 20.1 ★  adverb_sentence//0

    Mr. Owl allows one "how" word at the very end of a sentence:
    well, slowly, quickly or happily.  The word is optional.

        ?- phrase(adverb_sentence, [the, bear, eats, the, apple, slowly]).
        true ;
        false.
        ?- phrase(adverb_sentence, [the, bear, slowly, eats, the, apple]).
        false.

    Use sentence//0 from lesson.pl.
*/

adverb_sentence --> { fail }.                    % TODO


/*  Exercise 20.2 ★  sentences_only(+WordLists, -Sentences)

    Keep the word lists that sentence//0 accepts, in their order.

        ?- sentences_only([[the, owl, sees, a, carrot], [owl, the, sees]], S).
        S = [[the, owl, sees, a, carrot]].
*/

sentences_only(_WordLists, _Sentences) :- fail.  % TODO


/*  Exercise 20.3 ★★  amount(?Count, ?Food)//

    Benny writes the shopping list.  An amount is a number word (one ...
    five), any adjectives, then a food.  "one" needs a singular food and
    "two" ... "five" a plural one.

        ?- phrase(amount(Count, Food), [three, red, apples]).
        Count = 3, Food = apple ...
        ?- phrase(amount(Count, Food), [one, apples]).
        false.

    noun//2 and adjective_list//1 from lesson.pl will help.  Only food
    goes in the basket: [two, bears] is not an amount.
*/

amount(_Count, _Food) --> { fail }.              % TODO


/*  Exercise 20.4 ★★  np_tree(?Tree)//

    Read a Part 1 noun phrase and return its parts:

        ?- phrase(np_tree(Tree), [the, big, red, apple]).
        Tree = np(det(the), [adj(big), adj(red)], n(apple)) ...

    It works backwards too: give the tree, get the words.
    Hint: catch a word in a variable, then ask a Part 1 rule about it:
        [Word], { phrase(noun, [Word]) }
*/

np_tree(_Tree) --> { fail }.                     % TODO


/*  Exercise 20.5 ★★  homework_score(+In, -Right, -Wrong)

    Read lines from the stream In until the end.  Count the lines that
    are statements (words/2, then statement//1) and the lines that are
    not.  Empty lines do not count.

        ?- open_string("The bears like honey.\nThe bears likes honey.\n", In),
           homework_score(In, Right, Wrong).
        Right = 1, Wrong = 1 ...
*/

homework_score(_In, _Right, _Wrong) :- fail.     % TODO


/*  Exercise 20.6 ★★★  answer_plus(+Text, -Reply)

    Teach the question machine two new questions, and keep the old ones:

        ?- answer_plus("Where does Teddy live?", Reply).
        Reply = green_house.
        ?- answer_plus("What does Lily like?", Reply).
        Reply = [carrot, strawberry].
        ?- answer_plus("Does Coco like apples?", Reply).
        Reply = yes.

    Look at question//1 and answer/2 in lesson.pl: reply/2 already knows
    one(X, Goal) and all(X, Goal).
*/

answer_plus(_Text, _Reply) :- fail.              % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
