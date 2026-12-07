/*  Lesson 22 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)

    The player is faked: open_string/2 turns a string into an input
    stream, and with_output_to/2 catches everything the shell prints.
    Every test loads the card box it needs, so tests do not depend on
    each other.
*/

%!  played(+Input, ?In, ?Out, :Goal, -Output)
%
%   Run Goal with In reading from the string Input and Out writing into
%   the string Output.

played(Input, In, Out, Goal, Output) :-
    setup_call_cleanup(open_string(Input, In),
                       with_output_to(string(Output),
                                      ( current_output(Out), Goal )),
                       close(In)).

contains(Text, Part) :-
    sub_string(Text, _, _, _, Part),
    !.

quiz_facts(Facts) :-
    findall(F, ( F = quiz_title(_), call(F)
               ; F = question(_, _, _), call(F)
               ; F = feedback(_, _, _), call(F) ),
            Facts).


% The examples shown in README.md, run against lesson.pl.
:- begin_tests(lesson22_examples).

test(setup_creates_the_facts, Title-Maxes-Ranges == 'How well do you know Acorn Village?'-[10, 10, 10, 10]-3) :-
    load_quiz(quizzes('village.txt')),
    quiz_title(Title),
    findall(Max, question(_, _, Max), Maxes),
    aggregate_all(count, feedback(_, _, _), Ranges).

test(answers_keep_their_order, Answers == [ans(7, 0), ans(40, 3), ans(70, 10)]) :-
    load_quiz(quizzes('village.txt')),
    question('How old is Grandma Rosie?', Answers, _).

test(total_points, Total == 40) :-
    load_quiz(quizzes('village.txt')),
    total_points(Total).

test(a_new_box_replaces_the_old_one, Questions == 4) :-
    load_quiz(quizzes('snacks.txt')),
    load_quiz(quizzes('village.txt')),
    aggregate_all(count, question(_, _, _), Questions).

test(running_max_starts_at_minus_infinity, X-Y-Z == 3-10-10) :-
    X is max(-inf, 3), Y is max(X, 10), Z is max(Y, 0).

test(missing_endquestions_is_an_error,
     throws(quiz_error(missing_marker(endquestions)))) :-
    setup_call_cleanup(open_string("'Lost quiz'. 'Q?'. a. 1. b. 0. end. ", In),
                       read_quiz(In),
                       close(In)).

test(missing_end_is_an_error, throws(quiz_error(missing_marker(end)))) :-
    setup_call_cleanup(open_string("'Lost quiz'. 'Q?'. a. 1. b. 0. ", In),
                       read_quiz(In),
                       close(In)).

test(village_quiz_is_valid) :-
    load_quiz(quizzes('village.txt')),
    valid_quiz,
    every_question_has_choices.

test(draft_breaks_two_rules,
     Problems == [too_few_answers('Who is Teddy''s papa?'), two_feedbacks_for(10)]) :-
    load_quiz(quizzes('draft.txt')),
    findall(P, quiz_problem(P), Problems),
    \+ every_question_has_choices.

test(draft_is_refused, throws(quiz_error(too_few_answers('Who is Teddy''s papa?')))) :-
    quiz(quizzes('draft.txt')).

test(gaps_and_overlaps_are_found,
     Problems == [ too_few_answers('Who is Teddy''s papa?'),
                   no_feedback_for(6), no_feedback_for(7),
                   no_feedback_for(8), no_feedback_for(9),
                   two_feedbacks_for(5) ]) :-
    setup_call_cleanup(
        open_string("'Broken quiz'.
                     'Who is Teddy''s papa?'. bruno. 5. end.
                     'Is honey yellow?'. yes. 5. no. 0. end.
                     endquestions.
                     0. 5. 'Hmm.'.  5. 5. 'Five!'.  10. 10. 'Perfect!'.
                     endmarkscheme.", In),
        read_quiz(In),
        close(In)),
    findall(P, quiz_problem(P), Problems),
    \+ every_question_has_choices.

test(tidy_line, Word == bruno) :-
    tidy_line("   Bruno ", Word).

test(numbers_are_typed_as_words, Word == '70') :-
    answer_word(70, Word).

test(one_question_asked_again, Points-Output == 10-Expected) :-
    load_quiz(quizzes('village.txt')),
    Q = question('How old is Grandma Rosie?', _, _), call(Q),
    played("seventy\n  70 \n", In, Out, ask_question(In, Out, Q, Points), Output),
    Expected = "How old is Grandma Rosie?\n\c
Possible answers: 7, 40, 70\n\c
Your answer?\n\c
Hmm, \"seventy\" is not one of the answers. Try again!\n\c
Your answer?\n\c
You chose 70: 10 points out of 10.\n\n".

test(finish_finds_the_range, Output == "Your total is 23 points out of 40.\nYou know the village quite well.\n") :-
    load_quiz(quizzes('village.txt')),
    with_output_to(string(Output), ( current_output(Out), finish(Out, 23) )).

test(perfect_village_game, Output-Score == Expected-40) :-
    load_quiz(quizzes('village.txt')),
    played("bruno\n70\nbroccoli\nbear\n", In, Out, play_quiz(In, Out, Score), Output),
    Expected = "How well do you know Acorn Village?\n\n\c
Who lives in the green house with Teddy?\n\c
Possible answers: tom, lily, bruno\n\c
Your answer?\n\c
You chose bruno: 10 points out of 10.\n\n\c
How old is Grandma Rosie?\n\c
Possible answers: 7, 40, 70\n\c
Your answer?\n\c
You chose 70: 10 points out of 10.\n\n\c
Which snack does nobody like?\n\c
Possible answers: honey, carrot, broccoli\n\c
Your answer?\n\c
You chose broccoli: 10 points out of 10.\n\n\c
What kind of animal is Bruno?\n\c
Possible answers: rabbit, bear, owl\n\c
Your answer?\n\c
You chose bear: 10 points out of 10.\n\n\c
Your total is 40 points out of 40.\n\c
You are a true Acorn villager!\n".

test(a_wrong_word_is_asked_again, Score == 30) :-
    load_quiz(quizzes('village.txt')),
    played(" Bruno\nseventy\n70\nhoney\nbear\n", In, Out, play_quiz(In, Out, Score), Output),
    contains(Output, "Hmm, \"seventy\" is not one of the answers. Try again!"),
    contains(Output, "You know the village quite well.").

test(scoreboard_version_prints_the_same) :-
    load_quiz(quizzes('village.txt')),
    Answers = "tom\n40\nbroccoli\nbear\n",
    played(Answers, In1, Out1, play_quiz(In1, Out1, _), Pure),
    played(Answers, In2, Out2, play_quiz_scoreboard(In2, Out2), Board),
    Pure == Board,
    contains(Pure, "Your total is 23 points out of 40.").

test(second_box_needs_no_new_code, Score == 25) :-
    load_quiz(quizzes('snacks.txt')),
    valid_quiz,
    played("orange\nhoney\n2\n", In, Out, play_quiz(In, Out, Score), Output),
    contains(Output, "The snack quiz"),
    contains(Output, "Nicely done!").

test(running_out_of_answers_is_an_error, throws(quiz_error(no_more_input))) :-
    load_quiz(quizzes('village.txt')),
    played("bruno\n", In, Out, play_quiz(In, Out, _), _).

test(meadow_lane_is_the_rabbits, set(A == [bella, benny, coco, lily, rosie, tom])) :-
    trait_of(street(meadow_lane), A).

:- end_tests(lesson22_examples).


:- begin_tests(lesson22_exercises).

test(ex22_1_answer_key,
     set(Text-Answer == [ 'How old is Grandma Rosie?'-70,
                          'What kind of animal is Bruno?'-bear,
                          'Which snack does nobody like?'-broccoli,
                          'Who lives in the green house with Teddy?'-bruno ])) :-
    load_quiz(quizzes('village.txt')),
    best_answer(Text, Answer).

test(ex22_2_three_answers, Text == 'rabbit, bear and owl') :-
    answers_text([ans(rabbit, 5), ans(bear, 0), ans(owl, 1)], Text).

test(ex22_2_two_answers, Text == 'yes and no') :-
    answers_text([ans(yes, 5), ans(no, 0)], Text).

test(ex22_2_one_answer, Text == bruno) :-
    answers_text([ans(bruno, 10)], Text).

test(ex22_2_numbers, Text == '7, 40 and 70') :-
    answers_text([ans(7, 0), ans(40, 3), ans(70, 10)], Text).

test(ex22_2_no_answers, fail) :-
    answers_text([], _).

test(ex22_3_cards_give_the_same_quiz, CardFacts == MarkerFacts) :-
    load_quiz(quizzes('village.txt')),
    quiz_facts(MarkerFacts),
    load_cards(quizzes('village-cards.txt')),
    quiz_facts(CardFacts).

test(ex22_3_unknown_card_is_an_error,
     [ setup(tmp_file_stream(text, File, S)),
       cleanup(delete_file(File)),
       throws(quiz_error(unknown_card(joke('Why?')))) ]) :-
    format(S, "quiz_title('Odd box').~njoke('Why?').~n", []),
    close(S),
    load_cards(File).

test(ex22_4_numbered_questions, Score == 33) :-
    load_quiz(quizzes('village.txt')),
    played("bruno\n40\nbroccoli\nbear\n", In, Out, play_numbered(In, Out, Score), Output),
    contains(Output, "Question 1. Who lives in the green house with Teddy?\nPossible answers are tom, lily and bruno\n"),
    contains(Output, "Question 2. How old is Grandma Rosie?\nPossible answers are 7, 40 and 70\n"),
    contains(Output, "Question 4. What kind of animal is Bruno?"),
    contains(Output, "You are a true Acorn villager!").

test(ex22_5_save_then_load_round_trip,
     [ setup(tmp_file_stream(text, File, S)),
       cleanup(delete_file(File)),
       true(Again == Before) ]) :-
    close(S),
    load_quiz(quizzes('village.txt')),
    quiz_facts(Before),
    save_quiz(File),
    clear_quiz,
    load_quiz(File),
    quiz_facts(Again).

test(ex22_5_second_box_round_trip,
     [ setup(tmp_file_stream(text, File, S)),
       cleanup(delete_file(File)),
       true(Again == Before) ]) :-
    close(S),
    load_quiz(quizzes('snacks.txt')),
    quiz_facts(Before),
    save_quiz(File),
    load_quiz(File),
    quiz_facts(Again).

test(ex22_6_guess_everyone,
     all(Animal-Guessed == [ rosie-rosie, lily-lily, tom-tom, benny-benny,
                             bella-bella, coco-coco, bruno-bruno, teddy-teddy ])) :-
    member(Animal-Replies, [ rosie-"no\nyes\nyes\nyes\n", lily-"no\nyes\nyes\nno\n",
                             tom-"no\nyes\nno\nno\n",     benny-"no\nyes\nno\nyes\n",
                             bella-"no\nno\nno\n",        coco-"no\nno\nyes\n",
                             bruno-"yes\nyes\n",          teddy-"yes\nno\n" ]),
    played(Replies, In, Out, guess(In, Out, Guessed), _).

test(ex22_6_skips_questions_that_split_nobody) :-
    played("yes\nno\n", In, Out, guess(In, Out, teddy), Output),
    \+ contains(Output, "Meadow Lane"),
    contains(Output, "It is teddy!").

test(ex22_6_only_yes_or_no, Animal == bruno) :-
    played("maybe\nyes\nyes\n", In, Out, guess(In, Out, Animal), Output),
    contains(Output, "\"maybe\" is not one of the answers").

:- end_tests(lesson22_exercises).
