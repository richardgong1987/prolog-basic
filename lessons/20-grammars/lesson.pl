/*  lesson.pl -- the grammars built in Lesson 20, Grammar rules.

    Load it with:   swipl lessons/20-grammars/lesson.pl

    Part 1  Mr. Owl's first rule book: is a list of words a sentence?
    Part 2  sentences that agree (one rabbit likes, two rabbits like) and
            the tree each sentence is built from; words looked up in the
            village knowledge base.
    Part 3  from text to words: a grammar over single characters.
    Part 4  the question machine: text -> words -> goal -> answer.
*/

:- ensure_loaded('../../village/village').


/* ---------------------------------------------------------------------
   Part 1: Mr. Owl's first rule book
   --------------------------------------------------------------------- */

%!  sentence//0
%
%   A sentence is made of a naming part, a doing word and another naming
%   part.  Read  -->  as "is made of" and the commas as "then".
%   Check a word list with:   ?- phrase(sentence, [the, rabbit, likes, the, apple]).

sentence --> noun_phrase, verb, noun_phrase.

noun_phrase --> determiner, adjectives, noun.

%   Zero or more adjectives.  The rule calls itself at the END
%   (right recursion), after it has eaten one word, so it always gets
%   closer to the end of the list.

adjectives --> [].
adjectives --> adjective, adjectives.

determiner --> [the].
determiner --> [a].

adjective --> [little].
adjective --> [big].
adjective --> [red].
adjective --> [sweet].

noun --> [rabbit].
noun --> [bear].
noun --> [owl].
noun --> [apple].
noun --> [carrot].

verb --> [likes].
verb --> [sees].
verb --> [eats].
verb --> [will_like].           % one word: the underscore glues it together

%!  adjectives_left//0
%
%   The same zero-or-more adjectives written LEFT-recursively: the rule
%   calls itself before it has eaten a word.  Prolog then calls it again
%   on the same words, forever (lesson 08).  Kept only to show what goes
%   wrong -- see the README before calling it.

adjectives_left --> [].
adjectives_left --> adjectives_left, adjective.


/* ---------------------------------------------------------------------
   Part 2: sentences that agree, and their trees
   --------------------------------------------------------------------- */

%!  sentence(?Tree)//
%
%   Like sentence//0, but the subject and the verb must agree in number
%   (singular or plural), and Tree tells how the sentence was built:
%
%     s(Subject, vp(Verb, Object))
%     np(Determiner, Adjectives, Noun)    a naming part such as "the red apple"
%     name(Name)                          a villager's name such as "coco"
%     and(First, Rest)                    "rosie and lily"
%
%   The tree holds dictionary words: "likes" and "like" are both  like,
%   "apples" is  apple  -- the atoms the knowledge base uses.

sentence(s(Subject, VerbPhrase)) -->
    noun_phrase(Number, Subject),
    verb_phrase(Number, VerbPhrase).

verb_phrase(Number, vp(Verb, Object)) -->
    verb(Number, Verb),
    noun_phrase(_AnyNumber, Object).

noun_phrase(Number, np(Determiner, Adjectives, Noun)) -->
    determiner(Number, Determiner),
    adjective_list(Adjectives),
    noun(Number, Noun).
noun_phrase(singular, name(Name)) -->
    animal_name(Name).
noun_phrase(plural, and(name(Name), Rest)) --> % "rosie and lily": two make many
    animal_name(Name),
    [and],
    noun_phrase(_, Rest).

%   "the" fits one rabbit or many, so its number is left open.  "a" fits
%   only one.  No determiner at all is fine too: "bears like honey".

determiner(_,        the)  --> [the].
determiner(singular, a)    --> [a].
determiner(_,        none) --> [].

adjective_list([])                       --> [].
adjective_list([Adjective|Adjectives])   --> adjective(Adjective), adjective_list(Adjectives).

%   An adjective is a size or feeling word from a short list, or the
%   colour of some food in the village.

adjective(Word)   --> [Word], { member(Word, [little, big, sweet, happy]) }.
adjective(Colour) --> [Colour], { colour(Colour) }.

%!  colour(?Colour)
%
%   The colours of the village food, each once.  food(_, red) is true
%   twice (apple and strawberry), so it would give every red word two
%   parses; distinct/2 is SELECT DISTINCT colour FROM foods.

colour(Colour) :-
    distinct(Colour, food(_, Colour)).

%   The animal kinds, written out word by word.

noun(singular, rabbit) --> [rabbit].
noun(plural,   rabbit) --> [rabbits].
noun(singular, bear)   --> [bear].
noun(plural,   bear)   --> [bears].
%   Every food in the village, looked up in food/2 instead of typed again.
noun(singular, Food)   --> [Food], { food(Food, _) }.
noun(plural,   Food)   --> [Word], { plural(Food, Word), food(Food, _) }.

%!  plural(?Singular, ?Plural)
%
%   Honey and broccoli have no plural: nobody says "two honeys".

plural(apple,      apples).
plural(carrot,     carrots).
plural(strawberry, strawberries).

%   A verb agrees with its subject.  will_like is the same for one or for
%   many, so its number is left open: a variable means "any".

verb(singular, like)      --> [likes].
verb(plural,   like)      --> [like].
verb(singular, see)       --> [sees].
verb(plural,   see)       --> [see].
verb(singular, eat)       --> [eats].
verb(plural,   eat)       --> [eat].
verb(_,        will_like) --> [will_like].

%!  animal_name(?Name)//
%
%   Any villager's name, straight from the knowledge base.  animal/4 has
%   one row per name, so each name is found once.

animal_name(Name) --> [Name], { animal(Name, _, _, _) }.


/* ---------------------------------------------------------------------
   Part 3: from text to words
   --------------------------------------------------------------------- */

%!  words(+Text, -Words)
%
%   Cuts a piece of text into lower-case word atoms:
%     "Rosie and Lily like carrots." -> [rosie, and, lily, like, carrots, '.']
%   Spaces, commas, colons and semicolons separate words and disappear.
%   . ! ? end a sentence and are kept as words of their own.
%   Everything else, apostrophes too, belongs to a word: teddy's.
%
%   The grammar below works on single characters.  A word could end
%   after any of its letters, so the grammar alone also allows "ro"+"sie";
%   once/1 keeps the first reading, which is the longest words.

words(Text, Words) :-
    string_lower(Text, Lower),
    string_chars(Lower, Chars),
    once(phrase(tokens(Words), Chars)).

tokens([])           --> [].
tokens(Words)        --> [Char], { separator(Char) }, tokens(Words).
tokens([Mark|Words]) --> [Mark], { end_mark(Mark) }, tokens(Words).
tokens([Word|Words]) --> word_chars(Chars), { atom_chars(Word, Chars) }, tokens(Words).

word_chars([Char|Chars]) --> [Char], { word_char(Char) }, word_chars(Chars).
word_chars([Char])       --> [Char], { word_char(Char) }.

separator(' ').
separator(',').
separator(':').
separator(';').
separator('\t').
separator('\n').

end_mark('.').
end_mark('!').
end_mark('?').

word_char(Char) :-
    \+ separator(Char),
    \+ end_mark(Char).

%!  statement(?Tree)//
%
%   A sentence, perhaps followed by a full stop or an exclamation mark.

statement(Tree) --> sentence(Tree), optional_end.

optional_end --> ['.'].
optional_end --> ['!'].
optional_end --> [].

%!  check_homework(+In, +Out)
%
%   Reads lines from the stream In until the end, and for every line that
%   is not empty writes to Out whether it is a sentence, and its tree.
%   The streams are arguments, so a test can pass a string stream
%   (lesson 18); check_homework_file/1 below is the keyboard-free wrapper.

check_homework(In, Out) :-
    read_line_to_string(In, Line),
    (   Line == end_of_file
    ->  true
    ;   check_line(Line, Out),
        check_homework(In, Out)
    ).

check_line(Line, Out) :-
    words(Line, Words),
    (   Words == []
    ->  true
    ;   phrase(statement(Tree), Words)
    ->  format(Out, "ok    ~s~n      ~q~n", [Line, Tree])
    ;   format(Out, "oops  ~s~n", [Line])
    ).

%!  check_homework_file(+File)
%
%   ?- check_homework_file('lessons/20-grammars/data/cocos-homework.txt').

check_homework_file(File) :-
    setup_call_cleanup(open(File, read, In),
                       check_homework(In, user_output),
                       close(In)).


/* ---------------------------------------------------------------------
   Part 4: the question machine
   --------------------------------------------------------------------- */

%!  question(?Query)//
%
%   Three kinds of question, each turned into a query term:
%     yes_no(Goal)    "does coco like apples ?"   -> is Goal true?
%     all(X, Goal)    "who likes honey ?"         -> every X that makes Goal true
%     one(X, Goal)    "how old is rosie ?"        -> the one X that makes Goal true

question(yes_no(likes(Name, Food))) -->
    [does], animal_name(Name), [like], food_word(Food), optional_question_mark.
question(all(Name, likes(Name, Food))) -->
    [who, likes], food_word(Food), optional_question_mark.
question(one(Age, animal(Name, _, Age, _))) -->
    [how, old, is], animal_name(Name), optional_question_mark.

%   "apples" and "apple" both mean the village atom  apple.

food_word(Food) --> noun(_, Food), { food(Food, _) }.

optional_question_mark --> ['?'].
optional_question_mark --> [].

%!  reply(+Query, -Reply)
%
%   Runs the query against the village, like a database runs a SELECT.

reply(yes_no(Goal), Reply) :-
    (   call(Goal)
    ->  Reply = yes
    ;   Reply = no
    ).
reply(all(X, Goal), Xs) :-
    findall(X, Goal, Xs).
reply(one(X, Goal), X) :-
    once(Goal).

%!  answer(+Text, -Reply)
%
%   text -> words -> query -> reply.  Fails if the machine does not
%   understand the question.  once/1: one reading of a question is enough.

answer(Text, Reply) :-
    words(Text, Words),
    once(phrase(question(Query), Words)),
    reply(Query, Reply).

%!  ask(+Text)
%
%   The machine's speaking end: prints the reply, or says it is puzzled.

ask(Text) :-
    (   answer(Text, Reply)
    ->  format("~w~n", [Reply])
    ;   format("Hmm, I do not understand that question.~n")
    ).
