/*  Lesson 20 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% data/cocos-homework.txt is found from any working directory.
:- prolog_load_context(directory, Dir),
   asserta(user:file_search_path(lesson20_data, Dir/data)).

homework_file(File) :-
    absolute_file_name(lesson20_data('cocos-homework.txt'), File, [access(read)]).

% The examples shown in README.md, run against village.pl and lesson.pl.
:- begin_tests(lesson20_examples).
:- use_module(library(dcg/basics)).     % blanks//0 and integer//1, for one example

test(a_list_pattern_has_a_fixed_length, fail) :-
    Words = [the, little, rabbit, likes, the, red, apple],
    Words = [the, _, likes, the, _].

test(the_rule_book_accepts_cocos_sentence, nondet) :-
    phrase(sentence, [the, little, rabbit, likes, the, red, apple]).

test(silly_but_grammatical, nondet) :-
    phrase(sentence, [the, apple, likes, the, bear]).

test(word_order_matters, fail) :-
    phrase(sentence, [little, the, rabbit, likes, apple]).

test(will_like_is_one_word, nondet) :-
    phrase(sentence, [the, bear, will_like, a, sweet, carrot]).

test(fill_in_the_blank, all(X == [rabbit, bear, owl, apple, carrot])) :-
    phrase(sentence, [the, little, rabbit, likes, the, X]).

test(four_hundred_five_word_sentences, N == 400) :-
    aggregate_all(count, (length(Words, 5), phrase(sentence, Words)), N).

test(phrase3_leaves_the_rest, all(Rest == [[is, sweet]])) :-
    phrase(noun_phrase, [the, red, apple, is, sweet], Rest).

test(a_dcg_rule_is_an_ordinary_predicate, nondet) :-
    sentence([the, bear, eats, a, carrot], []).

test(a_dcg_rule_called_with_two_lists, all(Rest == [[is, orange]])) :-
    noun_phrase([the, sweet, carrot, is, orange], Rest).

test(right_recursion_reads_adjectives, nondet) :-
    phrase(adjectives, [big, red]).

test(left_recursion_never_says_no, Result == inference_limit_exceeded) :-
    call_with_inference_limit(phrase(adjectives_left, [big, rabbit]), 100000, Result).

test(plural_subject_plural_verb,
     all(Tree == [s(np(the, [], bear), vp(like, np(none, [], honey)))])) :-
    phrase(sentence(Tree), [the, bears, like, honey]).

test(plural_subject_singular_verb, fail) :-
    phrase(sentence(_), [the, bears, likes, honey]).

test(a_needs_a_singular_noun, fail) :-
    phrase(sentence(_), [a, bears, like, honey]).

test(tree_of_cocos_sentence,
     all(Tree == [s(np(the, [little], rabbit), vp(like, np(the, [red], apple)))])) :-
    phrase(sentence(Tree), [the, little, rabbit, likes, the, red, apple]).

test(two_names_make_a_plural,
     all(Tree == [s(and(name(rosie), name(lily)), vp(like, np(none, [], carrot)))])) :-
    phrase(sentence(Tree), [rosie, and, lily, like, carrots]).

test(two_names_with_a_singular_verb, fail) :-
    phrase(sentence(_), [rosie, and, lily, likes, carrots]).

test(will_like_fits_any_number,
     all(Tree == [s(name(teddy), vp(will_like, np(the, [sweet, red], strawberry)))])) :-
    phrase(sentence(Tree), [teddy, will_like, the, sweet, red, strawberries]).

test(purple_is_not_a_village_colour, fail) :-
    phrase(sentence(_), [coco, likes, the, purple, apple]).

test(daisy_is_not_in_the_village, fail) :-
    phrase(sentence(_), [daisy, likes, honey]).

test(names_come_from_the_village, Names == [rosie, tom, lily, benny, bella, coco, bruno, teddy]) :-
    findall(Who, phrase(sentence(s(name(Who), _)), [Who, likes, honey]), Names).

test(adjectives_from_a_list_and_the_food_colours,
     Adjectives == [little, big, sweet, happy, orange, red, yellow, green]) :-
    findall(A, phrase(adjective(A), [A]), Adjectives).

test(three_names,
     all(T == [s(and(name(rosie), and(name(lily), name(coco))), vp(like, np(none, [], carrot)))])) :-
    phrase(sentence(T), [rosie, and, lily, and, coco, like, carrots]).

test(a_note_in_braces_survives_a_failed_parse,
     [ setup(retractall(user:heard(_))),
       cleanup(retractall(user:heard(_))),
       Who == rosie ]) :-
    \+ phrase(([Word], {assertz(user:heard(Word))}, [likes]), [rosie, sees]),
    user:heard(Who).

test(words_lowercase_and_keep_the_full_stop,
     Words == [the, little, rabbit, likes, the, red, apple, '.']) :-
    words("The little rabbit likes the red apple.", Words).

test(words_keep_apostrophes_and_drop_commas,
     Words == ['teddy\'s', honey, sweet, golden, !]) :-
    words("Teddy's honey: sweet, golden!", Words).

test(words_split_an_abbreviation, Words == [hello, mr, '.', owl, !]) :-
    words("  Hello,   Mr. Owl!  ", Words).

test(text_to_tree,
     Tree == s(and(name(rosie), name(lily)), vp(like, np(none, [], carrot)))) :-
    words("Rosie and Lily like carrots.", Words),
    once(phrase(statement(Tree), Words)).

test(dcg_basics_reads_a_number, Age == 70) :-
    phrase((blanks, integer(Age), blanks), `  70 `).

test(check_homework_marks_each_line, Output == Expected) :-
    open_string("The bears like honey.\n\nThe bears likes honey.\n", In),
    with_output_to(string(Output), check_homework(In, current_output)),
    Expected = "ok    The bears like honey.\n      s(np(the,[],bear),vp(like,np(none,[],honey)))\noops  The bears likes honey.\n".

test(check_homework_reads_cocos_homework, Oops == 2) :-
    homework_file(File),
    setup_call_cleanup(open(File, read, In),
                       with_output_to(string(Output), check_homework(In, current_output)),
                       close(In)),
    split_string(Output, "\n", "", Lines),
    aggregate_all(count, (member(Line, Lines), sub_string(Line, 0, _, _, "oops")), Oops).

test(question_becomes_a_query, Query == yes_no(likes(coco, apple))) :-
    once(phrase(question(Query), [does, coco, like, apples, '?'])).

test(who_question_becomes_a_query, nondet) :-
    phrase(question(Query), [who, likes, honey]),
    Query = all(X, likes(Y, honey)),
    X == Y.

test(does_coco_like_apples, Reply == yes) :-
    answer("Does Coco like apples?", Reply).

test(does_bruno_like_carrots, Reply == no) :-
    answer("does bruno like carrots ?", Reply).

test(who_likes_honey, Reply == [bruno, teddy]) :-
    answer("Who likes honey?", Reply).

test(who_likes_strawberries, Reply == [lily, bella, coco]) :-
    answer("Who likes strawberries?", Reply).

test(how_old_is_rosie, Reply == 70) :-
    answer("How old is Rosie?", Reply).

test(an_unknown_question_fails, fail) :-
    answer("What is the time?", _).

test(ask_prints_the_reply, Output == "[rosie,lily,benny]\n") :-
    with_output_to(string(Output), ask("who likes carrots?")).

test(ask_admits_it_is_puzzled, Output == "Hmm, I do not understand that question.\n") :-
    with_output_to(string(Output), ask("Where does Teddy live?")).

:- end_tests(lesson20_examples).


% One or more tests per exercise.
:- begin_tests(lesson20_exercises).

test(ex20_1_adverb_at_the_end, nondet) :-
    phrase(adverb_sentence, [the, bear, eats, the, apple, slowly]).

test(ex20_1_every_adverb, all(A == [well, slowly, quickly, happily])) :-
    member(A, [well, slowly, quickly, happily, loudly]),
    once(phrase(adverb_sentence, [the, rabbit, sees, a, carrot, A])).

test(ex20_1_adverb_is_optional, nondet) :-
    phrase(adverb_sentence, [the, bear, eats, the, apple]).

test(ex20_1_only_one_adverb, fail) :-
    phrase(adverb_sentence, [the, bear, eats, the, apple, slowly, well]).

test(ex20_1_adverb_not_in_the_middle, fail) :-
    phrase(adverb_sentence, [the, bear, slowly, eats, the, apple]).

test(ex20_2_keeps_the_sentences,
     Sentences == [[the, rabbit, likes, the, carrot], [a, big, bear, sees, the, owl]]) :-
    sentences_only([ [the, rabbit, likes, the, carrot],
                     [rabbit, the, likes, carrot],
                     [a, big, bear, sees, the, owl],
                     [the, owl, sees] ],
                   Sentences).

test(ex20_2_no_sentences, Sentences == []) :-
    sentences_only([[hello], [the, the, the]], Sentences).

test(ex20_3_one_carrot, Count-Food == 1-carrot) :-
    once(phrase(amount(Count, Food), [one, carrot])).

test(ex20_3_three_red_apples, Count-Food == 3-apple) :-
    once(phrase(amount(Count, Food), [three, red, apples])).

test(ex20_3_adjectives_and_a_long_plural, Count-Food == 5-strawberry) :-
    once(phrase(amount(Count, Food), [five, sweet, red, strawberries])).

test(ex20_3_one_needs_a_singular, fail) :-
    phrase(amount(_, _), [one, apples]).

test(ex20_3_two_needs_a_plural, fail) :-
    phrase(amount(_, _), [two, apple]).

test(ex20_3_only_food_goes_in_the_basket, fail) :-
    phrase(amount(_, _), [two, bears]).

test(ex20_4_tree_of_a_noun_phrase,
     Tree == np(det(the), [adj(big), adj(red)], n(apple))) :-
    once(phrase(np_tree(Tree), [the, big, red, apple])).

test(ex20_4_no_adjectives, Tree == np(det(a), [], n(owl))) :-
    once(phrase(np_tree(Tree), [a, owl])).

test(ex20_4_word_order_matters, fail) :-
    phrase(np_tree(_), [the, apple, red]).

test(ex20_4_tree_back_to_words, Words == [the, little, rabbit]) :-
    once(phrase(np_tree(np(det(the), [adj(little)], n(rabbit))), Words)).

test(ex20_5_counts_right_and_wrong, Right-Wrong == 2-1) :-
    open_string("The bears like honey.\nThe bears likes honey.\n\nCoco eats a carrot!\n", In),
    homework_score(In, Right, Wrong).

test(ex20_5_empty_homework, Right-Wrong == 0-0) :-
    open_string("", In),
    homework_score(In, Right, Wrong).

test(ex20_5_cocos_homework_file, Right-Wrong == 4-2) :-
    homework_file(File),
    setup_call_cleanup(open(File, read, In),
                       homework_score(In, Right, Wrong),
                       close(In)).

test(ex20_6_where_does_teddy_live, Reply == green_house) :-
    answer_plus("Where does Teddy live?", Reply).

test(ex20_6_what_does_lily_like, Reply == [carrot, strawberry]) :-
    answer_plus("what does lily like ?", Reply).

test(ex20_6_old_questions_still_work, Replies == [yes, [bruno, teddy], 70]) :-
    maplist(answer_plus, ["Does Coco like apples?", "Who likes honey?", "How old is Rosie?"],
            Replies).

test(ex20_6_nonsense_is_not_understood, fail) :-
    answer_plus("Where does the time go?", _).

:- end_tests(lesson20_exercises).
