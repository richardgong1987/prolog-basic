/*  Lesson 18 solutions -- Input and output: keyboard, screen and files.

    Check them:  swipl -g run_tests -t halt lessons/18-io/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 18.1 -- ~q is writeq (quotes when needed, so it reads back);
%   ~w is write (no quotes, for animals to read).

postcard(Out, To, Message) :-
    format(Out, "To: ~q~n~w~n", [To, Message]).


%   Exercise 18.2 -- the count_vowels/2 loop from lesson.pl with a
%   different test.  An accumulator carries the count so far; the loop
%   ends at the newline or at end_of_file (end_of_line/1 knows both).

count_char(In, Char, Count) :-
    get_char(In, Next),
    count_char(Next, In, Char, 0, Count).

count_char(Next, _In, _Char, Count, Count) :-
    end_of_line(Next),
    !.
count_char(Next, In, Char, Count0, Count) :-
    (   Next == Char
    ->  Count1 is Count0 + 1
    ;   Count1 = Count0
    ),
    get_char(In, After),
    count_char(After, In, Char, Count1, Count).


%   Exercise 18.3 -- two stop conditions instead of one.  The test uses
%   == so that a term which is just a variable does not *unify* with the
%   marker: with = the term X would become end and stop the loop early.

read_until_end(In, Terms) :-
    read(In, Term),
    read_until_end(Term, In, Terms).

read_until_end(Term, _In, []) :-
    (   Term == end_of_file
    ;   Term == end
    ),
    !.
read_until_end(Term, In, [Term|Terms]) :-
    read(In, Next),
    read_until_end(Next, In, Terms).


%   Exercise 18.4 -- read first, then replace: if the file cannot be read,
%   the old parcels are still there.  retractall/1 is TRUNCATE, so loading
%   twice gives each parcel once.

:- dynamic parcel/3.

load_parcels(File) :-
    setup_call_cleanup(open(File, read, In),
                       read_terms(In, Parcels),
                       close(In)),
    retractall(parcel(_, _, _)),
    forall(member(Parcel, Parcels),
           assertz(Parcel)).


%   Exercise 18.5 -- append mode creates a missing file and never erases
%   one.  setup_call_cleanup/3 closes the log even if format/3 throws,
%   like Python's  with open(file, "a") as log:

log_delivery(File, letter(From, To, _Message)) :-
    setup_call_cleanup(open(File, append, Log),
                       format(Log, "~w -> ~w~n", [From, To]),
                       close(Log)).


%   Exercise 18.6 -- a cursor loop that reads one letter, maybe writes it,
%   and goes on: like  INSERT INTO out SELECT ... FROM letters WHERE ...
%   It keeps only one letter in memory at a time, so a huge sack is fine.
%   ~q plus a full stop makes every letter readable by read/1 again.

copy_letters_for_house(In, Out, House) :-
    read(In, Letter),
    copy_letters(Letter, In, Out, House).

copy_letters(Letter, _In, _Out, _House) :-
    Letter == end_of_file,
    !.
copy_letters(Letter, In, Out, House) :-
    (   addressed_to_house(Letter, House)
    ->  format(Out, "~q.~n", [Letter])
    ;   true
    ),
    read(In, Next),
    copy_letters(Next, In, Out, House).

addressed_to_house(letter(_From, To, _Message), House) :-
    animal(To, _, _, House).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
