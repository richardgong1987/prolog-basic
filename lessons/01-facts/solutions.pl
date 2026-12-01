/*  Lesson 01 solutions -- Facts: the knowledge base.

    Check them:  swipl -g run_tests -t halt lessons/01-facts/solutions.pl
*/

:- ensure_loaded('../../village/village').


%   Exercise 1.1 -- one fact per toy.  Bella has two toys, so two rows,
%   exactly as a SQL table would hold them.

toy(benny, kite).
toy(bella, doll).
toy(bella, ball).
toy(teddy, drum).
toy(coco,  ball).


%   Exercise 1.2 -- each VALUES tuple becomes one fact; the string
%   constants become atoms.

tree(old_oak,      oak,   30).
tree(tall_pine,    pine,  25).
tree(little_apple, apple,  4).


%   Exercise 1.3 -- the four mistakes were:
%     Friend(...)        a capital letter makes Friend a variable, not a name
%     Teddy              a variable again: Prolog warns "Singleton variables"
%     friend (...)       a space before the bracket is a syntax error
%     Mr. Owl            needs quotes; and the full stop was missing

friend(coco, bella).
friend(coco, teddy).
friend(coco, benny).
friend(coco, 'Mr. Owl').


%   Exercise 1.4 -- same name, different arity: two unrelated predicates,
%   like two tables that happen to share a prefix.

weather(sunny).

weather(monday,  rainy).
weather(tuesday, windy).


%   Exercise 1.5 -- "unknown" is simply a missing fact.  Tom gets no row,
%   so  ?- favourite_colour(tom, C).  answers false.

favourite_colour(rosie, blue).
favourite_colour(lily,  pink).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
