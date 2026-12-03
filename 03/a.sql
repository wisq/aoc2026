CREATE TEMPORARY TABLE aoc03_in (row_number serial, row_data text);

\copy aoc03_in (row_data) FROM './input.txt'

CREATE TEMPORARY TABLE aoc03_trees AS
	SELECT
		split.col_number AS x,
		i.row_number AS y
	FROM aoc03_in i
	CROSS JOIN LATERAL string_to_table(i.row_data, NULL) 
		WITH ORDINALITY 
		AS split(grid_char, col_number)
	WHERE
		split.grid_char = '#'
;

SELECT count(*)
FROM aoc03_trees top_left
INNER JOIN aoc03_trees top_right ON (
	top_right.y = top_left.y AND
	top_right.x > top_left.x
)
INNER JOIN aoc03_trees bottom_left ON (
	bottom_left.x = top_left.x
	AND bottom_left.y > top_left.y
)
INNER JOIN aoc03_trees bottom_right ON (
	bottom_right.x = top_right.x AND
	bottom_right.y = bottom_left.y AND
	(bottom_right.x - top_left.x) = (bottom_right.y - top_left.y)
)
;
