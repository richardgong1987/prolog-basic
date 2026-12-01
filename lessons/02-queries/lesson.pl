/*  Lesson 02 -- extra data for asking questions.

    Load it with:  swipl lessons/02-queries/lesson.pl
    (It loads the whole village too.)
*/

:- ensure_loaded('../../village/village').

%!  photo(?Taker, ?Subject)
%
%   On picnic day everybody borrowed Grandma Rosie's camera.
%   Coco and Teddy each took a picture of themselves -- a selfie.
%   CREATE TABLE photos (taker, subject).

photo(benny, teddy).
photo(coco,  coco).
photo(bella, benny).
photo(teddy, teddy).
photo(lily,  coco).
