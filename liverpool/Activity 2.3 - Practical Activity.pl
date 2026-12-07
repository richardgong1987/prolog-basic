female(julia).
female(mary).
female(titti).
female(maria).
male(andrew).
male(conrad).
male(enric).
male(arnold).
parent(julia, mary).
parent(julia, titti).
parent(julia, andrew).
parent(julia, conrad).
parent(enric, mary).
parent(enric, titti).
parent(enric, andrew).
parent(enric, conrad).
parent(maria, julia).
parent(arnold, julia).


% (1) Find the last element of a list.
% last_element(?Last, ?List)
last_element(Last, [Last]).
last_element(Last, [_|Tail]) :- last_element(Last, Tail).

% (2) Find the Nth element of a list, counting from 1.
% nth_element(?Element, ?List, +N)
nth_element(Element, [Element|_], 1).
nth_element(Element, [_|Tail], N) :-
    N > 1,
    N1 is N - 1,
    nth_element(Element, Tail, N1).

% (3) Family relations, built on parent/2, male/1 and female/1.
% parent(P, C) reads "P is a parent of C".
father(Father, Child) :- parent(Father, Child), male(Father).
mother(Mother, Child) :- parent(Mother, Child), female(Mother).

% Full siblings share both a mother and a father. Requiring both parents
% (rather than any one shared parent) also means each pair is found once,
% not once per shared parent.
sibling(X, Y) :-
    mother(M, X), mother(M, Y),
    father(F, X), father(F, Y),
    X \== Y.

brother(Brother, Person) :- sibling(Brother, Person), male(Brother).
sister(Sister, Person) :- sibling(Sister, Person), female(Sister).

grandfather(Grandfather, Grandchild) :-
    father(Grandfather, Parent),
    parent(Parent, Grandchild).
grandmother(Grandmother, Grandchild) :-
    mother(Grandmother, Parent),
    parent(Parent, Grandchild).

