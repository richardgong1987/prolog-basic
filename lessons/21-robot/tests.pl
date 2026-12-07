/*  Lesson 21 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% data/slate.txt is found from any working directory.
:- prolog_load_context(directory, Dir),
   asserta(user:file_search_path(lesson21_data, Dir/data)).

slate_file(File) :-
    absolute_file_name(lesson21_data('slate.txt'), File, [access(read)]).

% The examples shown in README.md, run against lesson.pl.
:- begin_tests(lesson21_examples).

test(robo_starts_at_the_oak_facing_north, State == robot(0, 0, north)) :-
    start(State).

test(left_from_north_is_west, State == robot(0, 0, west)) :-
    step(turn(left), robot(0, 0, north), State).

test(mod_wraps_round_but_rem_does_not, [Mod, Rem] == [3, -1]) :-
    Mod is (0 - 1) mod 4,
    Rem is (0 - 1) rem 4.

test(rotate_wraps_round, [F1, F4] == [north, west]) :-
    rotate(west, 1, F1),
    rotate(west, 4, F4).

test(forward_moves_the_way_robo_faces, State == robot(3, 0, north)) :-
    step(forward(3), robot(0, 0, north), State).

test(back_keeps_the_facing, State == robot(3, 2, west)) :-
    step(back(2), robot(3, 0, west), State).

test(goto_and_face, State == robot(2, 3, south)) :-
    step(goto(2, 3), robot(3, 0, west), State1),
    step(face(south), State1, State).

test(a_programme_is_a_fold, State == robot(3, -1, east)) :-
    run_programme([forward(3), turn(left), forward(2), turn(round), forward(1)],
                  robot(0, 0, north), State).

test(states_are_a_running_total,
     States == [robot(0, 0, north), robot(3, 0, north), robot(3, 0, west), robot(3, -2, west)]) :-
    states([forward(3), turn(left), forward(2)], robot(0, 0, north), States).

test(words_are_lower_case_atoms_and_numbers, Words == [forward, 3, steps]) :-
    line_words("Forward  3 Steps", Words).

test(a_blank_line_has_no_words, Words == []) :-
    line_words("   ", Words).

test(parse_with_and_without_unit, [C1, C2] == [forward(3), forward(3)]) :-
    parse_command([forward, 3, steps], C1),
    parse_command([forward, 3], C2).

test(parse_goto, Command == goto(2, 3)) :-
    line_words("Goto 2 North 3 East", Words),
    parse_command(Words, Command).

test(unknown_turn_is_not_a_command, fail) :-
    parse_command([turn, sideways], _).

test(unknown_word_is_not_a_command, fail) :-
    parse_command([jump, 3], _).

test(respond_to_a_command, State-Reply == robot(3, 0, west)-moved(robot(3, 0, west))) :-
    respond([turn, left], robot(3, 0, north), State, Reply).

test(respond_to_nonsense, State-Reply == robot(3, 0, north)-puzzled([fly, away])) :-
    respond([fly, away], robot(3, 0, north), State, Reply).

test(robo_obeys_the_database_way, [N, E, F] == [3, 0, west]) :-
    initialise,
    obey_words([forward, 3, steps]),
    obey_words([turn, left]),
    user:position(N, E),
    user:facing(F).

test(goal_from_words, Goal == delete_file('notes.txt')) :-
    line_words("delete_file notes.txt", Words),
    Goal =.. Words.

test(allow_list_refuses_halt, error(domain_error(robot_command, [halt]))) :-
    obey_words([halt]).

test(allow_list_refuses_delete_file,
     error(domain_error(robot_command, [delete_file, 'notes.txt']))) :-
    obey_words([delete_file, 'notes.txt']).

test(a_bad_argument_loses_the_position, fail) :-
    initialise,
    catch(obey_words([forward, lots, steps]), _, true),
    user:position(_, _).

test(benny_slate_transcript, Output == Expected) :-
    slate_file(File),
    read_file_to_string(File, Slate, []),
    open_string(Slate, In),
    with_output_to(string(Output), run_robot(In, current_output)),
    Expected = "** I am 0 steps north and 0 east, facing north\n\c
                ** whirr! now 3 north, 0 east, facing north\n\c
                ** whirr! now 3 north, 0 east, facing west\n\c
                ** I am 3 steps north and 0 east, facing west\n\c
                ** Robo does not understand: dance a jig\n\c
                ** whirr! now 3 north, 0 east, facing east\n\c
                ** whirr! now 3 north, -2 east, facing east\n\c
                ** whirr! now 2 north, 3 east, facing east\n\c
                ** whirr! now 2 north, 3 east, facing south\n\c
                ** I am 2 steps north and 3 east, facing south\n\c
                ** Goodbye, Benny!\n".

test(string_input_for_tests, Text == Expected) :-
    open_string("turn right\n\nREPORT\n", In),
    with_output_to(string(Text), run_robot(In, current_output)),
    Expected = "** I am 0 steps north and 0 east, facing north\n\c
                ** whirr! now 0 north, 0 east, facing east\n\c
                ** I am 0 steps north and 0 east, facing east\n\c
                ** I am 0 steps north and 0 east, facing east\n\c
                ** Goodbye, Benny!\n".

test(end_of_input_says_goodbye, Output == Expected) :-
    open_string("forward 1\n", In),
    with_output_to(string(Output), run_robot(In, current_output)),
    Expected = "** I am 0 steps north and 0 east, facing north\n\c
                ** whirr! now 1 north, 0 east, facing north\n\c
                ** I am 1 steps north and 0 east, facing north\n\c
                ** Goodbye, Benny!\n".

test(degrees_command_from_text, Command == turn(30, clockwise)) :-
    line_words("Turn 30 degrees CLOCKWISE", Words),
    phrase(degrees_command(Command), Words).

test(degrees_sixty_clockwise_then_ten, State == at(5, 8.66, 30)) :-
    degrees_run([turn(60, clockwise), forward(10)], State).

test(degrees_there_and_back_again, State == at(0, 0, 210)) :-
    degrees_run([turn(60, clockwise), forward(10), turn(180, clockwise), forward(10)], State).

test(degrees_north_west, State == at(1.41, -1.41, 135)) :-
    degrees_run([turn(45, anticlockwise), forward(2)], State).

:- end_tests(lesson21_examples).


:- begin_tests(lesson21_exercises).

test(ex21_1_three_north_two_west, Steps == 5) :-
    distance_home(robot(3, -2, east), Steps).

test(ex21_1_at_the_oak, Steps == 0) :-
    distance_home(robot(0, 0, south), Steps).

test(ex21_2_slide_right_facing_north, State == robot(0, 1, north)) :-
    slide(right, robot(0, 0, north), State).

test(ex21_2_slide_left_facing_east, State == robot(1, 0, east)) :-
    slide(left, robot(0, 0, east), State).

test(ex21_2_slide_left_facing_south, State == robot(2, 4, south)) :-
    slide(left, robot(2, 3, south), State).

test(ex21_2_cannot_slide_round, fail) :-
    slide(round, robot(0, 0, north), _).

test(ex21_3_teddys_card, State == robot(2, 1, east)) :-
    run_card(["Forward 2 steps", "", "TURN right", "forward 1"], State).

test(ex21_3_empty_card_stays_at_the_oak, State == robot(0, 0, north)) :-
    run_card([], State).

test(ex21_3_bad_line_refuses_the_card, fail) :-
    run_card(["forward 2", "dance a jig"], _).

test(ex21_4_three_commands, Commands == [forward(2), turn(left), forward(1)]) :-
    parse_line("forward 2 then turn left then forward 1", Commands).

test(ex21_4_one_command, Commands == [report]) :-
    parse_line("Report", Commands).

test(ex21_4_units_and_capitals, Commands == [back(2), face(east)]) :-
    parse_line("BACK 2 steps THEN face East", Commands).

test(ex21_4_dangling_then, fail) :-
    parse_line("turn left then", _).

test(ex21_4_unknown_command, fail) :-
    parse_line("forward 2 then fly", _).

test(ex21_5_trail_with_a_turn,
     Squares == [square(0, 0), square(1, 0), square(2, 0), square(2, 1)]) :-
    trail([forward(2), turn(right), forward(1)], robot(0, 0, north), Squares).

test(ex21_5_teddys_card_trail,
     Squares == [square(0, 0), square(1, 0), square(2, 0), square(3, 0),
                 square(3, -1), square(3, -2)]) :-
    trail([forward(3), turn(left), forward(2)], robot(0, 0, north), Squares).

test(ex21_5_back_leaves_a_trail_too,
     Squares == [square(0, 0), square(-1, 0), square(-2, 0)]) :-
    trail([back(2)], robot(0, 0, north), Squares).

test(ex21_5_turning_adds_no_stone, Squares == [square(0, 0)]) :-
    trail([turn(left), turn(left)], robot(0, 0, north), Squares).

test(ex21_5_teddys_card_gets_wet, fail) :-
    stays_dry([forward(3), turn(left), forward(2)]).

test(ex21_5_bennys_card_stays_dry) :-
    stays_dry([forward(4), turn(left), forward(2)]).

test(ex21_5_walking_through_counts, fail) :-
    stays_dry([forward(2), turn(left), forward(3)]).

test(ex21_6_a_square_comes_home, State == robot(0, 0, north)) :-
    run_loops([repeat(4, [forward(2), turn(right)])], robot(0, 0, north), State).

test(ex21_6_staircase, State == robot(3, -3, north)) :-
    run_loops([repeat(3, [forward(1), turn(left), forward(1), turn(right)])],
              robot(0, 0, north), State).

test(ex21_6_nested_repeat, State == robot(3, 3, south)) :-
    run_loops([repeat(2, [repeat(3, [forward(1)]), turn(right)])],
              robot(0, 0, north), State).

test(ex21_6_repeat_zero_times, State == robot(0, 0, north)) :-
    run_loops([repeat(0, [forward(5)])], robot(0, 0, north), State).

test(ex21_6_plain_commands_still_work, State == robot(2, 0, east)) :-
    run_loops([forward(2), turn(right)], robot(0, 0, north), State).

:- end_tests(lesson21_exercises).
