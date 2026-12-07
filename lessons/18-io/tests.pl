/*  Lesson 18 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)

    Nothing here touches the keyboard or the screen.  Input comes from
    open_string/2, output is caught with with_output_to/2, and files are
    temporary files that are deleted again.
*/

% The data files live next to this file, wherever Prolog was started.
:- prolog_load_context(directory, Dir),
   asserta(user:file_search_path(lesson18_data, Dir/data)).

lesson18_data_file(Name, Path) :-
    absolute_file_name(lesson18_data(Name), Path, [access(read)]).

%   Runs Goal with Out bound to a stream whose text ends up in Text.
lesson18_output(Out, Goal, Text) :-
    with_output_to(string(Text), (current_output(Out), call(Goal))).

%   A fresh temporary file name; the file itself is deleted afterwards
%   by lesson18_cleanup/1.
lesson18_temp_file(File) :-
    tmp_file_stream(text, File, Stream),
    close(Stream).

lesson18_cleanup(File) :-
    (   exists_file(File) -> delete_file(File) ; true ).


% The examples shown in README.md.
:- begin_tests(lesson18_examples).

test(write_drops_quotes_writeq_keeps_them, Text == "Mr. Owl 'Mr. Owl'\n") :-
    lesson18_output(Out, (write(Out, 'Mr. Owl'), write(Out, ' '),
                          writeq(Out, 'Mr. Owl'), nl(Out)), Text).

test(print_quotes_like_writeq, Text == "'Mr. Owl'") :-
    lesson18_output(Out, print(Out, 'Mr. Owl'), Text).

test(write_canonical_shows_the_plain_term, Text == "+(1,*(2,3))") :-
    lesson18_output(Out, write_canonical(Out, 1+2*3), Text).

test(tab_writes_spaces, Text == "a   b") :-
    lesson18_output(Out, (write(Out, a), tab(Out, 3), write(Out, b)), Text).

test(read_gives_one_term, T == letter(coco, rosie, 'Hi Granny')) :-
    open_string("letter(coco, rosie, 'Hi Granny').", In),
    read(In, T).

test(read_with_a_bound_argument_only_compares, fail) :-
    open_string("bella.", In),
    read(In, coco).

test(read_says_end_of_file_when_empty, T == end_of_file) :-
    open_string("", In),
    read(In, T).

test(read_needs_the_full_stop, throws(error(syntax_error(_), _))) :-
    open_string("letter(a, b, c)", In),
    read(In, _).

test(read_term_keeps_variable_names, Names == ['Who', 'Food']) :-
    open_string("likes(Who, Food).", In),
    read_term(In, _, [variable_names(Bindings)]),
    findall(Name, member(Name = _, Bindings), Names).

test(read_does_not_run_the_term, Food == apple) :-
    open_string("likes(coco, Food).", In),
    read(In, Term),
    Term = likes(coco, Food),
    var(Food),
    once(call(Term)).

test(get_char_and_peek_char, [C1, C2, C3, C4] == [c, o, o, c]) :-
    open_string("coco", In),
    get_char(In, C1), peek_char(In, C2), get_char(In, C3), get_char(In, C4).

test(get_char_says_end_of_file, C == end_of_file) :-
    open_string("", In),
    get_char(In, C).

test(char_code_both_ways, X-Y == 97-'A') :-
    char_code(a, X),
    char_code(Y, 65).

test(count_vowels_in_a_line, N == 6) :-
    open_string("Coco and Rosie\nzzz", In),
    count_vowels(In, N).

test(count_vowels_stops_at_the_newline, Line == "zzz") :-
    open_string("Coco and Rosie\nzzz", In),
    count_vowels(In, _),
    read_line(In, Line).

test(next_visible_char_skips_blanks, C == x) :-
    open_string("  \n\tx", In),
    next_visible_char(In, C).

test(read_line_built_from_characters, [L1, L2, L3] == ["line one", "line two", end_of_file]) :-
    open_string("line one\nline two\n", In),
    read_line(In, L1), read_line(In, L2), read_line(In, L3).

test(read_line_to_string_on_the_news, Line == "Acorn Village News") :-
    lesson18_data_file('news.txt', File),
    setup_call_cleanup(open(File, read, In),
                       read_line_to_string(In, Line),
                       close(In)).

test(read_terms_reads_the_whole_sack, N == 6) :-
    lesson18_data_file('letters.txt', File),
    setup_call_cleanup(open(File, read, In), read_terms(In, Letters), close(In)),
    length(Letters, N).

test(load_letters_fills_the_table, [cleanup(retractall(user:letter(_, _, _)))]) :-
    lesson18_data_file('letters.txt', File),
    load_letters(File),
    findall(From, letter(From, coco, _), Senders),
    assertion(Senders == [bella, rosie]).

test(loading_twice_adds_nothing, [cleanup(retractall(user:letter(_, _, _))), N == 6]) :-
    lesson18_data_file('letters.txt', File),
    load_letters(File),
    load_letters(File),
    aggregate_all(count, letter(_, _, _), N).

test(save_letters_then_load_them_back,
     [ setup(lesson18_temp_file(Saved)),
       cleanup((lesson18_cleanup(Saved), retractall(user:letter(_, _, _)))) ]) :-
    lesson18_data_file('letters.txt', File),
    load_letters(File),
    findall(L, (L = letter(_, _, _), call(L)), Before),
    save_letters(Saved),
    load_letters(Saved),
    findall(L, (L = letter(_, _, _), call(L)), After),
    assertion(After == Before).

test(print_news_to_a_stream, Text == "News\n----\n* apples\n* honey\n") :-
    lesson18_output(Out, print_news(Out, 'News', [apples, honey]), Text).

test(append_mode_keeps_the_old_text,
     [setup(lesson18_temp_file(F)), cleanup(lesson18_cleanup(F)), Text == "hello\nagain\n"]) :-
    setup_call_cleanup(open(F, write, Out1), format(Out1, "hello~n", []), close(Out1)),
    setup_call_cleanup(open(F, append, Out2), format(Out2, "again~n", []), close(Out2)),
    read_file_to_string(F, Text, []).

test(edinburgh_see_and_seen, T == letter(coco, rosie, 'Dear Granny, I can type my name now!')) :-
    lesson18_data_file('letters.txt', File),
    seeing(Old),
    see(File), read(T), seen,
    see(Old).

test(split_a_line_into_fields, Fields == ["coco", "rosie", "Hi Granny"]) :-
    split_string("coco,rosie,Hi Granny", ",", " ", Fields).

test(term_string_parses_text, T == letter(coco, rosie, 'Hi')) :-
    term_string(T, "letter(coco, rosie, 'Hi')").

:- end_tests(lesson18_examples).


:- begin_tests(lesson18_exercises).

test(ex18_1_postcard_quotes_the_name, Text == "To: 'Mr. Owl'\nPlease keep a pot of honey for me.\n") :-
    lesson18_output(Out, postcard(Out, 'Mr. Owl', 'Please keep a pot of honey for me.'), Text).

test(ex18_1_plain_names_need_no_quotes, Text == "To: coco\nHello!\n") :-
    lesson18_output(Out, postcard(Out, coco, 'Hello!'), Text).

test(ex18_2_count_one_letter, N == 3) :-
    open_string("coco and rosie\nlots of o here", In),
    count_char(In, o, N).

test(ex18_2_missing_letter_is_zero, N == 0) :-
    open_string("coco and rosie\n", In),
    count_char(In, z, N).

test(ex18_2_empty_stream_is_zero, N == 0) :-
    open_string("", In),
    count_char(In, o, N).

test(ex18_2_only_one_line_is_read, Rest == "next line") :-
    open_string("coco\nnext line", In),
    count_char(In, o, _),
    read_line_to_string(In, Rest).

test(ex18_3_stops_at_end, Terms == [a, b]) :-
    open_string("a. b. end. c.", In),
    read_until_end(In, Terms).

test(ex18_3_stops_at_end_of_file, Terms == [a, letter(x, y, z)]) :-
    open_string("a. letter(x, y, z).", In),
    read_until_end(In, Terms).

test(ex18_3_nothing_before_end, Terms == []) :-
    open_string("end. a.", In),
    read_until_end(In, Terms).

test(ex18_3_a_variable_is_not_the_end_marker, N == 2) :-
    open_string("X. b. end.", In),
    read_until_end(In, Terms),
    length(Terms, N).

test(ex18_4_parcels_for_coco,
     [cleanup(retractall(user:parcel(_, _, _))), Parcels == [lily-1, tom-4]]) :-
    lesson18_data_file('parcels.txt', File),
    load_parcels(File),
    findall(From-Kilos, parcel(From, coco, Kilos), Parcels).

test(ex18_4_loading_replaces_the_old_parcels,
     [cleanup(retractall(user:parcel(_, _, _))), N == 4]) :-
    assertz(user:parcel(nobody, nowhere, 99)),
    lesson18_data_file('parcels.txt', File),
    load_parcels(File),
    load_parcels(File),
    aggregate_all(count, parcel(_, _, _), N).

test(ex18_5_log_two_deliveries,
     [setup(lesson18_temp_file(F)), cleanup(lesson18_cleanup(F)),
      Text == "coco -> rosie\nbruno -> Mr. Owl\n"]) :-
    delete_file(F),                                  % start without a log
    log_delivery(F, letter(coco, rosie, 'Dear Granny')),
    log_delivery(F, letter(bruno, 'Mr. Owl', 'Honey, please')),
    read_file_to_string(F, Text, []).

test(ex18_5_log_keeps_older_lines,
     [setup(lesson18_temp_file(F)), cleanup(lesson18_cleanup(F)),
      Text == "old line\nteddy -> benny\n"]) :-
    setup_call_cleanup(open(F, write, Out), format(Out, "old line~n", []), close(Out)),
    log_delivery(F, letter(teddy, benny, 'Yes!')),
    read_file_to_string(F, Text, []).

test(ex18_6_letters_for_the_blue_house, Senders == [coco, bella, rosie]) :-
    lesson18_data_file('letters.txt', File),
    read_file_to_string(File, Sack, []),
    open_string(Sack, In),
    lesson18_output(Out, copy_letters_for_house(In, Out, blue_house), Copied),
    open_string(Copied, Back),
    read_terms(Back, Letters),
    findall(From, member(letter(From, _, _), Letters), Senders).

test(ex18_6_output_reads_back_exactly,
     Letters == [letter(teddy, benny, 'Yes! Bring apples.')]) :-
    lesson18_data_file('letters.txt', File),
    read_file_to_string(File, Sack, []),
    open_string(Sack, In),
    lesson18_output(Out, copy_letters_for_house(In, Out, red_house), Copied),
    open_string(Copied, Back),
    read_terms(Back, Letters).

test(ex18_6_empty_house_gets_nothing, Copied == "") :-
    lesson18_data_file('letters.txt', File),
    read_file_to_string(File, Sack, []),
    open_string(Sack, In),
    lesson18_output(Out, copy_letters_for_house(In, Out, yellow_house), Copied).

:- end_tests(lesson18_exercises).
