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


% (1) Find the last element of a list
last_element(H, [H]).
last_element(H, [_|T]) :- my_last(H, T).

%(2). Find the Nth element of a list.

% (3).

