-- Lesson 18 -- Input and output, in SQL.
--
-- Load ../../village/village.sql first.  Reading and writing files is the
-- job of the SQL *client*, not of SQL itself, so this file is for SQLite's
-- sqlite3 shell: quote() and the .mode dot-command are SQLite's.  The MySQL
-- twins (LOAD DATA INFILE, SELECT ... INTO OUTFILE) need the server's FILE
-- privilege, so README.md shows them as text only.

-- The post office's table, like the letter/3 facts that load_letters/1
-- reads from data/letters.txt.  No foreign key on the names: 'Mr. Owl'
-- gets letters but is not an animal.
CREATE TABLE letters (
    letter_id INTEGER PRIMARY KEY,
    sender    VARCHAR(20)  NOT NULL,
    addressee VARCHAR(20)  NOT NULL,
    message   VARCHAR(100) NOT NULL
);

INSERT INTO letters (sender, addressee, message) VALUES
    ('coco',  'rosie',   'Dear Granny, I can type my name now!'),
    ('benny', 'teddy',   'Race you to the old oak tomorrow?'),
    ('teddy', 'benny',   'Yes! Bring apples.'),
    ('bella', 'coco',    'Will you come to my tea party?'),
    ('bruno', 'Mr. Owl', 'Please keep a pot of honey for me.'),
    ('rosie', 'coco',    'Well done, little one. Love, Granny');

-- ?- write('Mr. Owl'), nl, writeq('Mr. Owl'), nl.
--    write/1 is for people; writeq/1 quotes, so the text can be read back.
SELECT addressee AS written, quote(addressee) AS quoted
FROM letters
WHERE sender = 'bruno';

-- ?- letter(From, coco, Message).
SELECT sender, message FROM letters WHERE addressee = 'coco';

-- ?- save_letters(File).   Write the rows so they can be read back in:
--    .mode insert prints every row as an INSERT statement, the way
--    write_terms/2 prints every letter as a quoted term with a full stop.
.mode insert letters
SELECT * FROM letters WHERE addressee = 'coco';
.mode list

-- ?- copy_letters_for_house(In, Out, blue_house).          (exercise 18.6)
--    INSERT INTO out SELECT ... : only letters to animals of one house.
SELECT l.sender, l.addressee, l.message
FROM letters AS l
JOIN animals AS a ON a.name = l.addressee
WHERE a.house = 'blue_house'
ORDER BY l.letter_id;
