-- Lesson 21 -- a robot that obeys commands, in SQL.
--
-- A programme is a table of numbered commands.  Robo's position after
-- each command is a running total: SUM(...) OVER (ORDER BY step).
-- That is what foldl/4 and scanl/4 compute in lesson.pl.
-- Portable: MySQL 8+ and SQLite 3.25+ (window functions).

DROP TABLE IF EXISTS robot_commands;
DROP TABLE IF EXISTS directions;

-- direction(Index, Facing) and heading(Facing, DeltaNorth, DeltaEast)
CREATE TABLE directions (
    idx     INT         PRIMARY KEY,
    name    VARCHAR(10) NOT NULL UNIQUE,
    d_north INT         NOT NULL,
    d_east  INT         NOT NULL
);

-- One row per command.  command is 'forward' (amount = steps) or 'turn'
-- (amount = quarter turns clockwise: right 1, round 2, left -1).
CREATE TABLE robot_commands (
    step    INT         PRIMARY KEY,
    command VARCHAR(10) NOT NULL CHECK (command IN ('forward', 'turn')),
    amount  INT         NOT NULL
);

INSERT INTO directions (idx, name, d_north, d_east) VALUES
    (0, 'north',  1,  0),
    (1, 'east',   0,  1),
    (2, 'south', -1,  0),
    (3, 'west',   0, -1);

-- forward 3, turn left, forward 2, turn round, forward 1
INSERT INTO robot_commands (step, command, amount) VALUES
    (1, 'forward',  3),
    (2, 'turn',    -1),
    (3, 'forward',  2),
    (4, 'turn',     2),
    (5, 'forward',  1);

-- 1. SQL's % keeps the sign of the left side: -1 % 4 is -1, not 3.
--    Prolog's mod gives 3; rem behaves like SQL's %.
SELECT -1 % 4 AS sql_remainder, ((-1 % 4) + 4) % 4 AS like_prolog_mod;

-- 2. Which way does Robo face after each command?  A running total of
--    quarter turns, kept in 0..3.
-- 3. Where is Robo after each command?  A running total of moves.
WITH facings AS (
    SELECT step, command, amount,
           ((SUM(CASE WHEN command = 'turn' THEN amount ELSE 0 END)
                 OVER (ORDER BY step)) % 4 + 4) % 4 AS facing_idx
    FROM robot_commands
)
SELECT f.step, f.command, f.amount, d.name AS facing,
       SUM(CASE WHEN f.command = 'forward' THEN f.amount * d.d_north ELSE 0 END)
           OVER (ORDER BY f.step) AS north,
       SUM(CASE WHEN f.command = 'forward' THEN f.amount * d.d_east ELSE 0 END)
           OVER (ORDER BY f.step) AS east
FROM facings f
JOIN directions d ON d.idx = f.facing_idx
ORDER BY f.step;
