/*  Lesson 18 exercises -- Input and output: keyboard, screen and files.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/18-io/exercises.pl

    lesson.pl is loaded too: read_terms/2, write_terms/2, read_line/2,
    count_vowels/2 and load_letters/1 are ready to use.  Every predicate
    that reads or writes takes its stream as an argument, so the tests can
    feed it text without a keyboard.
    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
    Exercise illustration: [README.md#exercise-illustration](README.md#exercise-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 18.1 ★  postcard(+Out, +To, +Message)

    Mr. Owl stamps every postcard with two lines.  The name on the first
    line must be written so Prolog could read it back (quoted when it
    needs quotes); the message on the second line is for animals to read
    (no quotes):

        ?- postcard(user_output, 'Mr. Owl', 'Please keep a pot of honey for me.').
        To: 'Mr. Owl'
        Please keep a pot of honey for me.
        true.

        ?- postcard(user_output, coco, 'Hello!').
        To: coco
        Hello!
        true.
*/

postcard(_Out, _To, _Message) :- fail.             % TODO


/*  Exercise 18.2 ★  count_char(+In, +Char, -Count)

    Coco typed one line on the typewriter.  How many times did she press
    the key Char?  Read characters from In up to the end of the line (or
    the end of the stream), and leave the next line unread.

        ?- open_string("coco and rosie\nlots of o here", _In),
           count_char(_In, o, N).
        N = 3.

    SQL:  SELECT LENGTH(line) - LENGTH(REPLACE(line, 'o', ''));
*/

count_char(_In, _Char, _Count) :- fail.            % TODO


/*  Exercise 18.3 ★★  read_until_end(+In, -Terms)

    Old village files end with the word  end.  instead of simply stopping.
    Read terms from In until the term end or the end of the stream,
    whichever comes first.  The marker itself is not part of Terms.

        ?- open_string("a. b. end. c.", _In), read_until_end(_In, Terms).
        Terms = [a, b].

    Careful: a file may contain a term that is just a variable, X.  That
    is not the end marker.
*/

read_until_end(_In, _Terms) :- fail.               % TODO


/*  Exercise 18.4 ★★  load_parcels(+File)

    Parcels arrive in their own sack, data/parcels.txt, one term
    parcel(From, To, Kilos) per parcel.  Replace every parcel/3 fact with
    the parcels in File:

        TRUNCATE parcels;  LOAD DATA INFILE 'parcels.txt' INTO TABLE parcels;

        ?- load_parcels('lessons/18-io/data/parcels.txt'),
           parcel(From, coco, Kilos).
        From = lily,
        Kilos = 1 ;
        From = tom,
        Kilos = 4.
*/

:- dynamic parcel/3.

load_parcels(_File) :- fail.                       % TODO


/*  Exercise 18.5 ★★  log_delivery(+File, +Letter)

    Mr. Owl keeps a log book.  Every delivered letter(From, To, _) adds
    one line  From -> To  at the end of File, which is created if it does
    not exist yet.  Older lines must stay.  Close the file even if
    something goes wrong.

        ?- log_delivery('log.txt', letter(bruno, 'Mr. Owl', 'Honey!')).
        % log.txt now ends with the line:  bruno -> Mr. Owl
*/

log_delivery(_File, _Letter) :- fail.              % TODO


/*  Exercise 18.6 ★★★  copy_letters_for_house(+In, +Out, +House)

    The post carrier only goes to one house at a time.  Read the letters
    from In and write to Out only those whose addressee lives in House
    (animal/4 says who lives where), in the same order.  Write them so
    read/1 can read Out back: one term per line, quoted, with a full stop.

        ?- open('lessons/18-io/data/letters.txt', read, _In),
           copy_letters_for_house(_In, user_output, red_house),
           close(_In).
        letter(teddy,benny,'Yes! Bring apples.').
        true.
*/

copy_letters_for_house(_In, _Out, _House) :- fail. % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
