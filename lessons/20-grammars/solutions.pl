/*  Lesson 20 solutions -- Grammar rules: reading sentences (DCG).

    Check them:  swipl -g run_tests -t halt lessons/20-grammars/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 20.1 -- a sentence first, then zero or one adverb.  The empty
%   clause of maybe_adverb//0 is what makes the adverb optional.

adverb_sentence --> sentence, maybe_adverb.

maybe_adverb --> [].
maybe_adverb --> adverb.

adverb --> [well].
adverb --> [slowly].
adverb --> [quickly].
adverb --> [happily].


%   Exercise 20.2 -- phrase/2 is the WHERE clause: keep each word list
%   that the grammar accepts.  include/3 is SELECT ... WHERE for lists.

sentences_only(WordLists, Sentences) :-
    include(is_sentence, WordLists, Sentences).

is_sentence(Words) :-
    phrase(sentence, Words).


%   Exercise 20.3 -- the number word and the noun share Number, so "one"
%   only fits a singular noun and "two" only a plural one.  noun//2 from
%   lesson.pl already knows that "apples" is the plural of apple.

amount(Count, Food) -->
    number_word(Number, Count),
    adjective_list(_),
    noun(Number, Food),
    { food(Food, _) }.             % rabbits and bears are not for the basket

number_word(singular, 1) --> [one].
number_word(plural,   2) --> [two].
number_word(plural,   3) --> [three].
number_word(plural,   4) --> [four].
number_word(plural,   5) --> [five].


%   Exercise 20.4 -- each word is caught in a variable first, then the
%   Part 1 rule is asked whether it really is that kind of word.  That
%   reuses Part 1's word lists instead of typing them again.

np_tree(np(det(Determiner), Adjectives, n(Noun))) -->
    [Determiner], { phrase(determiner, [Determiner]) },
    adjective_trees(Adjectives),
    [Noun], { phrase(noun, [Noun]) }.

adjective_trees([]) --> [].
adjective_trees([adj(Word)|Trees]) -->
    [Word], { phrase(adjective, [Word]) },
    adjective_trees(Trees).


%   Exercise 20.5 -- the same read-until-end_of_file loop as
%   check_homework/2, but it counts instead of printing.  The counts are
%   carried as two accumulators (lesson 09) and handed back at the end.

homework_score(In, Right, Wrong) :-
    score_lines(In, 0, 0, Right, Wrong).

score_lines(In, Right0, Wrong0, Right, Wrong) :-
    read_line_to_string(In, Line),
    (   Line == end_of_file
    ->  Right = Right0,
        Wrong = Wrong0
    ;   words(Line, Words),
        score_line(Words, Right0, Wrong0, Right1, Wrong1),
        score_lines(In, Right1, Wrong1, Right, Wrong)
    ).

score_line([], Right, Wrong, Right, Wrong) :- !.          % empty lines do not count
score_line(Words, Right0, Wrong, Right, Wrong) :-
    phrase(statement(_), Words), !,
    Right is Right0 + 1.
score_line(_, Right, Wrong0, Right, Wrong) :-
    Wrong is Wrong0 + 1.


%   Exercise 20.6 -- two new kinds of question, written as more clauses
%   of a new non-terminal that falls back on question//1 for the old
%   kinds.  The answers come from reply/2 unchanged: one/2 and all/2
%   already say "one answer" and "every answer".

answer_plus(Text, Reply) :-
    words(Text, Words),
    once(phrase(question_plus(Query), Words)),
    reply(Query, Reply).

question_plus(one(House, animal(Name, _, _, House))) -->
    [where, does], animal_name(Name), [live], optional_question_mark.
question_plus(all(Food, likes(Name, Food))) -->
    [what, does], animal_name(Name), [like], optional_question_mark.
question_plus(Query) -->
    question(Query).


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
