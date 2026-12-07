/*  lesson.pl -- Lesson 18: input and output at the Acorn Village post office.

    Every predicate that reads or writes takes the stream as an argument
    (In, Out).  The keyboard is the stream user_input and the screen is
    user_output, so the same code works for the keyboard, a file and a
    test that pretends to be the keyboard.

    Load it from the repository root:   swipl lessons/18-io/lesson.pl
    Then try:   ?- load_letters('lessons/18-io/data/letters.txt').
*/

:- ensure_loaded('../../village/village').

%!  letter(?From, ?To, ?Message)
%
%   The post office's table.  Empty until load_letters/1 fills it:
%   CREATE TABLE letters (sender, addressee, message);

:- dynamic letter/3.


/*  ---------------------------------------------------------------
    Characters
    --------------------------------------------------------------- */

%!  count_vowels(+In, -Count) is det.
%
%   Reads characters from In up to the end of the line (or the end of
%   the stream) and counts the vowels.  The newline is consumed too, so
%   the next read starts on the next line.

count_vowels(In, Count) :-
    get_char(In, Char),
    count_vowels(Char, In, 0, Count).

count_vowels(Char, _In, Count, Count) :-
    end_of_line(Char),
    !.
count_vowels(Char, In, Count0, Count) :-
    (   vowel(Char)
    ->  Count1 is Count0 + 1
    ;   Count1 = Count0
    ),
    get_char(In, Next),
    count_vowels(Next, In, Count1, Count).

end_of_line('\n').
end_of_line(end_of_file).

vowel(Char) :-
    downcase_atom(Char, Lower),
    memberchk(Lower, [a, e, i, o, u]).

%!  next_visible_char(+In, -Char) is det.
%
%   The next character that is not a space, tab or newline: what old
%   books call get/1.  Char is end_of_file when only blanks are left.

next_visible_char(In, Char) :-
    get_char(In, Char0),
    (   Char0 \== end_of_file,
        char_type(Char0, space)
    ->  next_visible_char(In, Char)
    ;   Char = Char0
    ).

%!  read_line(+In, -Line) is det.
%
%   One line of text as a string, without its newline.  Line is the atom
%   end_of_file when nothing is left.  Built from get_char/2 to show how;
%   the library predicate read_line_to_string/2 does the same job.

read_line(In, Line) :-
    get_char(In, Char),
    (   Char == end_of_file
    ->  Line = end_of_file
    ;   line_chars(Char, In, Chars),
        string_chars(Line, Chars)
    ).

line_chars(Char, _In, []) :-
    end_of_line(Char),
    !.
line_chars(Char, In, [Char|Chars]) :-
    get_char(In, Next),
    line_chars(Next, In, Chars).


/*  ---------------------------------------------------------------
    Terms
    --------------------------------------------------------------- */

%!  read_terms(+In, -Terms) is det.
%
%   Every term left in In, in order: a cursor loop that FETCHes until
%   "no more rows".  read/2 says end_of_file when the stream is empty.
%   The test is ==, not unification: a file may hold the term  X.  and a
%   variable would unify with end_of_file and end the loop too early.

read_terms(In, Terms) :-
    read(In, Term),
    read_terms(Term, In, Terms).

read_terms(Term, _In, []) :-
    Term == end_of_file,
    !.
read_terms(Term, In, [Term|Terms]) :-
    read(In, Next),
    read_terms(Next, In, Terms).

%!  write_terms(+Out, +Terms) is det.
%
%   Writes each term quoted and followed by a full stop, one per line,
%   so read/1 can read the file back.

write_terms(Out, Terms) :-
    forall(member(Term, Terms),
           format(Out, "~q.~n", [Term])).


/*  ---------------------------------------------------------------
    Files: LOAD DATA INFILE and SELECT ... INTO OUTFILE
    --------------------------------------------------------------- */

%!  load_letters(+File) is det.
%
%   TRUNCATE letters; LOAD DATA INFILE File INTO TABLE letters;
%   The old letters are removed first, so loading twice adds nothing.

load_letters(File) :-
    setup_call_cleanup(open(File, read, In),
                       read_terms(In, Letters),
                       close(In)),
    retractall(letter(_, _, _)),
    forall(member(Letter, Letters),
           assertz(Letter)).

%!  save_letters(+File) is det.
%
%   SELECT * FROM letters INTO OUTFILE File;  in a format that
%   load_letters/1 can read back.

save_letters(File) :-
    findall(letter(From, To, Message), letter(From, To, Message), Letters),
    setup_call_cleanup(open(File, write, Out),
                       write_terms(Out, Letters),
                       close(Out)).

%!  print_news(+Out, +Headline, +Items) is det.
%
%   Rosie's newsletter: a title, a rule of dashes, then one item per line.

print_news(Out, Headline, Items) :-
    format(Out, "~w~n", [Headline]),
    string_length(Headline, Width),
    forall(between(1, Width, _), put_char(Out, '-')),
    nl(Out),
    forall(member(Item, Items),
           format(Out, "* ~w~n", [Item])).
