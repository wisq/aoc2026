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

CREATE TEMPORARY TABLE waypoints (
	id integer primary key,
	letter char(1)
);

INSERT INTO waypoints (id, letter) VALUES
	(0, 'r'),
	(1, 'o'),
	(2, 'y'),
	(3, 'g'),
	(4, 'b'),
	(5, 'v')
;

CREATE TEMPORARY TABLE aoc02_in (input text);

\copy aoc02_in (input) FROM './input.txt'

CREATE TEMPORARY TABLE aoc02_route (
	id serial primary key,
	letter char(1)
);

INSERT INTO aoc02_route (letter) SELECT string_to_table(input, NULL) FROM aoc02_in;

SELECT 
	aoc02_distance(wp.id ORDER BY r.id)
FROM 
	aoc02_route r
	INNER JOIN waypoints wp ON r.letter = wp.letter
;
