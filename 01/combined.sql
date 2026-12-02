CREATE OR REPLACE AGGREGATE product(numeric) (
    sfunc = numeric_mul,
    stype = numeric
);

CREATE TEMPORARY TABLE aoc01 (
	id serial PRIMARY KEY,
	item integer
);

\copy aoc01 (item) FROM './input.txt'

SELECT 
	type, 
	product(item)
FROM (
	(
		SELECT 
			'Most common' AS type,
			item,
			count(id) AS count
		FROM aoc01
		GROUP BY type, item
		ORDER BY count DESC
		LIMIT 3
	) UNION (
		SELECT 
			'Least common' AS type,
			item,
			count(id) AS count
		FROM aoc01
		GROUP BY type, item
		ORDER BY count
		LIMIT 3
	)
) x
GROUP BY type;
