/*  Lesson 14 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md, run against village.pl and lesson.pl.
:- begin_tests(lesson14_examples).

test(atom_and_string_are_different, fail) :-
    rosie == "rosie".

test(atom_string_converts, S == "rosie") :-
    atom_string(rosie, S).

test(backquotes_make_code_lists, X == [114, 111, 115, 105, 101]) :-
    X = `rosie`.

test(atom_concat_runs_backwards, all(X-Y == [''-abc, a-bc, ab-c, abc-''])) :-
    atom_concat(X, Y, abc).

test(atom_concat_finds_a_prefix, X == red_) :-
    atom_concat(X, house, red_house).

test(atom_length_cannot_invent_atoms, throws(error(instantiation_error, _))) :-
    atom_length(_, 3).

test(sub_atom_finds_every_occurrence, all(B-A == [2-3, 3-2])) :-
    sub_atom(rabbit, B, 1, A, b).

test(sub_atom_like_ends_with, all(Name == [lily, benny, teddy])) :-
    animal(Name, _, _, _),
    sub_atom(Name, _, 1, 0, y).

test(sub_atom_is_case_sensitive, fail) :-
    sub_atom(benny, _, _, _, 'B').

test(name_contains_is_like_percent_b_percent, all(Name == [benny, bella, bruno])) :-
    name_contains(Name, b).

test(join_with_separator, A == 'rosie the rabbit') :-
    atomic_list_concat([rosie, the, rabbit], ' ', A).

test(split_with_separator, Parts == [blue, house]) :-
    atomic_list_concat(Parts, '_', blue_house).

test(pretty_place_capitalises_words, P == 'Blue House') :-
    pretty_place(blue_house, P).

test(split_string_on_commas, Parts == ["rosie", "rabbit", "70", "blue_house"]) :-
    split_string("rosie,rabbit,70,blue_house", ",", "", Parts).

test(split_string_strips_padding, Parts == ["hello"]) :-
    split_string("  hello  ", "", " ", Parts).

test(atom_number_parses, N == 70) :-
    atom_number('70', N).

test(atom_number_fails_on_words, fail) :-
    atom_number(seventy, _).

test(one_letter_string_counts_as_its_code, X == 56) :-
    X is "7" + 1.

test(term_to_atom_parses, T == animal(teddy, bear, 7, green_house)) :-
    term_to_atom(T, 'animal(teddy, bear, 7, green_house)').

test(format_into_an_atom, A == 'Rosie the rabbit (70)') :-
    format(atom(A), "~w the ~w (~d)", ['Rosie', rabbit, 70]).

test(format_quotes_with_q, A == 'Mr. Owl and \'Mr. Owl\'') :-
    format(atom(A), "~w and ~q", ['Mr. Owl', 'Mr. Owl']).

test(format_number_directives, A == '1,234,567 3.14 3.141590e+00') :-
    format(atom(A), "~D ~2f ~e", [1234567, 3.14159, 3.14159]).

test(format_d_rejects_floats, throws(error(format_argument_type(d, 7.5), _))) :-
    format(atom(_), "~d", [7.5]).

test(name_tag_for_rosie, T == 'Rosie the rabbit (70)') :-
    name_tag(rosie, T).

test(print_village_aligns_columns,
     S == "name    kind      age  house\n\c
           rosie   rabbit     70  blue_house\n\c
           tom     rabbit     40  red_house\n\c
           lily    rabbit     38  blue_house\n\c
           benny   rabbit     11  red_house\n\c
           bella   rabbit      9  red_house\n\c
           coco    rabbit      6  blue_house\n\c
           bruno   bear       45  green_house\n\c
           teddy   bear        7  green_house\n") :-
    with_output_to(string(S), print_village).

test(with_output_to_captures_output, S == "hello 42") :-
    with_output_to(string(S), (write(hello), write(' '), write(42))).

:- end_tests(lesson14_examples).


:- begin_tests(lesson14_exercises).

test(ex14_1_shout, Loud == 'ROSIE!') :-
    shout(rosie, Loud).

test(ex14_2_short_names_in_fact_order, all(Name == [tom, lily, coco])) :-
    short_name(Name).

test(ex14_3_names_starting_with_b, all(Name == [benny, bella, bruno])) :-
    starts_with(b, Name).

test(ex14_3_first_letter_of_a_name, all(Letter == [c])) :-
    starts_with(Letter, coco).

test(ex14_4_rosies_address, Address == 'Rosie, Blue House, Meadow Lane') :-
    address(rosie, Address).

test(ex14_4_every_animal_has_one_address, Count == 8) :-
    aggregate_all(count, address(_, _), Count).

test(ex14_4_teddys_address, Address == 'Teddy, Green House, River Road') :-
    address(teddy, Address).

test(ex14_5_parses_a_padded_line, A == animal(daisy, rabbit, 0, blue_house)) :-
    csv_animal("daisy, rabbit, 0, blue_house", A).

test(ex14_5_parsed_row_matches_the_village) :-
    csv_animal("teddy,bear,7,green_house", A),
    call(A).

test(ex14_5_age_is_a_number, true(integer(Age))) :-
    csv_animal("coco,rabbit,6,blue_house", animal(_, _, Age, _)).

test(ex14_6_one_line_per_house,
     all(Line == [ 'red_house: tom, benny, bella (3)',
                   'blue_house: rosie, lily, coco (3)',
                   'green_house: bruno, teddy (2)',
                   'yellow_house: nobody (0)' ])) :-
    house_report(_, Line).

:- end_tests(lesson14_exercises).
