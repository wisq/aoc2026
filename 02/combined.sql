CREATE OR REPLACE FUNCTION aoc02_distance_sfunc(distance integer, next integer)
RETURNS integer
LANGUAGE sql
IMMUTABLE
STRICT
AS $$
	SELECT 
		CASE 
			WHEN next > pos
			THEN distance + (next - pos)
			ELSE distance + 6 + (next - pos)
		END
	FROM
		(SELECT mod(distance, 6) AS pos) p
$$;

CREATE OR REPLACE AGGREGATE aoc02_distance(integer) (
        sfunc = aoc02_distance_sfunc,
        stype = integer,
	initcond = '0'
);

CREATE TEMPORARY TABLE aoc02_waypoints (
	id integer primary key,
	letter char(1),
	sort_key integer
);

INSERT INTO aoc02_waypoints (id, letter, sort_key) VALUES
	(0, 'r', 0),
	(1, 'o', 5),
	(2, 'y', 4),
	(3, 'g', 3),
	(4, 'b', 2),
	(5, 'v', 1)
;

CREATE TEMPORARY TABLE aoc02_in (input text);

\copy aoc02_in (input) FROM './input.txt'

CREATE TEMPORARY TABLE aoc02_route (
	id serial primary key,
	letter char(1)
);

INSERT INTO aoc02_route (letter) SELECT string_to_table(input, NULL) FROM aoc02_in;

SELECT 
	aoc02_distance(wp.id ORDER BY r.id) AS part1,
	aoc02_distance(wp.id ORDER BY wp.sort_key) AS part2
FROM 
	aoc02_route r
	INNER JOIN aoc02_waypoints wp ON r.letter = wp.letter
;
