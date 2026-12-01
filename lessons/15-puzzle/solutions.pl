/*  Lesson 15 solutions -- Capstone: a logic puzzle.

    Check them:  swipl -g run_tests -t halt lessons/15-puzzle/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 15.1 -- solve once, then look the friend's row up with a
%   pattern, as SELECT seat FROM solution WHERE friend = ? would.

seat_of(Friend, Seat) :-
    solve(Picnic),
    member(picnic(Friend, Seat, _), Picnic).


%   Exercise 15.2 -- plain generate-and-test is fine here: 576 candidates
%   is tiny.  Leaving clue 5 out is the only change.

solve_without_clue5(Picnic) :-
    picnic_candidate(Picnic),
    clue1(Picnic),
    clue2(Picnic),
    clue3(Picnic),
    clue4(Picnic).


%   Exercise 15.3 -- snacks first (clue 1 checked per friend), then seats
%   one at a time.  Teddy and Bella are seated first because clues 2 and
%   5' each read only one seat, so they can reject a bad choice before
%   anyone else sits down.

second_picnic(Picnic) :-
    Picnic = [ picnic(benny, BennySeat, _),
               picnic(bella, BellaSeat, _),
               picnic(coco,  CocoSeat,  _),
               picnic(teddy, TeddySeat, _) ],
    hand_out_snacks([carrot, apple, strawberry, honey], Picnic),
    select(TeddySeat, [1, 2, 3, 4], AfterTeddy),
    clue2(Picnic),
    select(BellaSeat, AfterTeddy, AfterBella),
    bella_at_an_end(Picnic),
    select(BennySeat, AfterBella, [CocoSeat]),
    clue3(Picnic),
    clue4(Picnic).

bella_at_an_end(Picnic) :-
    member(picnic(bella, Seat, _), Picnic),
    memberchk(Seat, [1, 4]).


%   Exercise 15.4 -- count every solution and demand exactly one.
%   (It runs Goal to the end, so Goal must have finitely many answers.)

has_unique_solution(Goal) :-
    aggregate_all(count, Goal, 1).


%   Exercise 15.5 -- generate the 3! = 6 orders, then one goal per clue.
%   nextto(X, Y, List) is true when Y comes straight after X in List;
%   append(_, [coco, teddy | _], Order) would say the same.

race(Order) :-
    permutation([benny, coco, teddy], Order),
    Order = [Winner, _, Last],
    Winner \== teddy,                   % clue 1
    nextto(coco, teddy, Order),         % clue 2
    Last \== benny.                     % clue 3


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
