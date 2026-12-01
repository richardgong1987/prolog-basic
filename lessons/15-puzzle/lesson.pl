/*  lesson.pl -- Lesson 15: the picnic puzzle.

    Benny, Bella, Coco and Teddy sat on a bench with four seats, numbered
    1 to 4 from left to right.  Each brought a different snack: a carrot,
    an apple, a strawberry or a pot of honey.

      Clue 1.  Everybody brought a snack they like (see likes/2).
      Clue 2.  Teddy sat at one end of the bench.
      Clue 3.  Benny and Bella, brother and sister, sat next to each other.
      Clue 4.  The apple sat immediately to the left of the carrot.
      Clue 5.  The honey sat somewhere to the right of the strawberry.

    Who sat where, and who brought what?

    A solution is a list of four picnic(Friend, Seat, Snack) terms -- one
    "row" per friend, like a small result table.

    Load it with:   swipl lessons/15-puzzle/lesson.pl
*/

:- ensure_loaded('../../village/village').
:- use_module(library(clpfd)).


/* ---------------------------------------------------------------------
   The clues: each one is a test on a (possibly partial) solution
   --------------------------------------------------------------------- */

clue1(Picnic) :-
    forall(member(picnic(Friend, _, Snack), Picnic),
           likes(Friend, Snack)).

clue2(Picnic) :-
    member(picnic(teddy, Seat, _), Picnic),
    memberchk(Seat, [1, 4]).

clue3(Picnic) :-
    member(picnic(benny, BennySeat, _), Picnic),
    member(picnic(bella, BellaSeat, _), Picnic),
    abs(BennySeat - BellaSeat) =:= 1.

clue4(Picnic) :-
    member(picnic(_, AppleSeat, apple), Picnic),
    member(picnic(_, CarrotSeat, carrot), Picnic),
    CarrotSeat =:= AppleSeat + 1.

clue5(Picnic) :-
    member(picnic(_, HoneySeat, honey), Picnic),
    member(picnic(_, StrawberrySeat, strawberry), Picnic),
    HoneySeat > StrawberrySeat.


/* ---------------------------------------------------------------------
   Generate and test
   --------------------------------------------------------------------- */

%!  my_permutation(?List, ?Permutation)
%
%   How permutation/2 from library(lists) works: select/3 picks one
%   element and hands back the rest; pick from the rest, and so on.

my_permutation([], []).
my_permutation(List, [X | Xs]) :-
    select(X, List, Rest),
    my_permutation(Rest, Xs).

%!  picnic_candidate(-Picnic)
%
%   Every way to seat the four friends and hand out the four snacks:
%   4! x 4! = 576 candidates.  The SQL twin is a CROSS JOIN of all seats
%   and all snacks, with "all different" in the WHERE clause.

picnic_candidate([ picnic(benny, BennySeat, BennySnack),
                   picnic(bella, BellaSeat, BellaSnack),
                   picnic(coco,  CocoSeat,  CocoSnack),
                   picnic(teddy, TeddySeat, TeddySnack) ]) :-
    permutation([1, 2, 3, 4], [BennySeat, BellaSeat, CocoSeat, TeddySeat]),
    permutation([carrot, apple, strawberry, honey],
                [BennySnack, BellaSnack, CocoSnack, TeddySnack]).

%!  solve_naive(-Picnic)
%
%   Build a whole candidate, then test all five clues.  Correct, but it
%   builds all 576 candidates.

solve_naive(Picnic) :-
    picnic_candidate(Picnic),
    clue1(Picnic),
    clue2(Picnic),
    clue3(Picnic),
    clue4(Picnic),
    clue5(Picnic).

%!  solve(-Picnic)
%
%   The same clues, but each test runs as soon as the values it reads are
%   known.  Clue 1 only reads the snacks, so it runs before any seat is
%   chosen -- "predicate pushdown", as a SQL optimizer would say.

solve(Picnic) :-
    Picnic = [ picnic(benny, BennySeat, BennySnack),
               picnic(bella, BellaSeat, BellaSnack),
               picnic(coco,  CocoSeat,  CocoSnack),
               picnic(teddy, TeddySeat, TeddySnack) ],
    permutation([carrot, apple, strawberry, honey],
                [BennySnack, BellaSnack, CocoSnack, TeddySnack]),
    clue1(Picnic),
    permutation([1, 2, 3, 4], [BennySeat, BellaSeat, CocoSeat, TeddySeat]),
    clue2(Picnic),
    clue3(Picnic),
    clue4(Picnic),
    clue5(Picnic).

%!  solve_stepwise(-Picnic)
%
%   Pushdown taken further: hand out snacks and seats one friend at a
%   time with select/3, and test each clue the moment every value it reads
%   is known.  A friend who is offered a snack she does not like is
%   rejected at once, and Teddy sits first so clue 2 can reject a bad
%   seat before anyone else sits down.

solve_stepwise(Picnic) :-
    Picnic = [ picnic(benny, BennySeat, _),
               picnic(bella, BellaSeat, _),
               picnic(coco,  CocoSeat,  _),
               picnic(teddy, TeddySeat, _) ],
    hand_out_snacks([carrot, apple, strawberry, honey], Picnic),
    select(TeddySeat, [1, 2, 3, 4], AfterTeddy),
    clue2(Picnic),
    select(BennySeat, AfterTeddy, AfterBenny),
    select(BellaSeat, AfterBenny, [CocoSeat]),
    clue3(Picnic),
    clue4(Picnic),
    clue5(Picnic).

%!  hand_out_snacks(+Snacks, ?Picnic)
%
%   Give each friend a different snack from Snacks, checking clue 1 for
%   each friend straight away.  select/3 picks one element and returns
%   the rest, so no snack can be handed out twice.

hand_out_snacks([], []).
hand_out_snacks(Snacks, [picnic(Friend, _, Snack) | Rest]) :-
    select(Snack, Snacks, Left),
    likes(Friend, Snack),
    hand_out_snacks(Left, Rest).

%!  print_picnic(+Picnic)
%
%   Print the bench from seat 1 to seat 4.  sort/4 on argument 2 orders
%   the rows by seat, like ORDER BY seat.

print_picnic(Picnic) :-
    sort(2, @<, Picnic, BySeat),
    forall(member(picnic(Friend, Seat, Snack), BySeat),
           format("seat ~d: ~w with the ~w~n", [Seat, Friend, Snack])).


/* ---------------------------------------------------------------------
   For comparison: the seating as constraints (library(clpfd))
   --------------------------------------------------------------------- */

%!  seating_clpfd(-Seats)
%
%   Once clue 1 has fixed the snacks (benny carrot, bella strawberry,
%   coco apple, teddy honey), clues 2-5 are arithmetic on four seat
%   numbers.  CLP(FD) prunes the domains *before* it guesses, instead of
%   guessing first and testing afterwards.

seating_clpfd([Benny, Bella, Coco, Teddy]) :-
    Seats = [Benny, Bella, Coco, Teddy],
    Seats ins 1..4,
    all_different(Seats),
    Teddy #= 1 #\/ Teddy #= 4,          % clue 2
    abs(Benny - Bella) #= 1,            % clue 3
    Benny #= Coco + 1,                  % clue 4: apple (coco) left of carrot (benny)
    Teddy #> Bella,                     % clue 5: honey (teddy) right of strawberry (bella)
    label(Seats).
