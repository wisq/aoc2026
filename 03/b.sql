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

CREATE UNIQUE INDEX ON aoc03_trees (x, y);
ANALYZE aoc03_trees;


--   12345 ← x
-- 1 .A...
-- 2 ....B
-- 3 .....
-- 4 C....
-- 5 ...D.
-- ↑ 
-- y
--
-- A = top left
-- B = top right
-- C = bottom left
-- D = bottom right

SELECT count(*)
-- DISTINCT
--	top_left.x || ',' || top_left.y as tl,
--	top_right.x || ',' || top_right.y as tr,
--	bottom_left.x || ',' || bottom_left.y as bl,
--	bottom_right.x || ',' || bottom_right.y as br
FROM aoc03_trees top_left
INNER JOIN aoc03_trees top_right ON (
	-- can be lower than top_left
	top_right.y >= top_left.y AND
	-- must be rightwards
	top_right.x > top_left.x
)
INNER JOIN aoc03_trees bottom_left ON (
	-- should be exactly as left of top_left 
	-- as top_right is lower than top_left
	bottom_left.x = top_left.x - (top_right.y - top_left.y) AND
	-- should be exactly as far below top_left
	-- as top_right is to the right of top_left
	bottom_left.y = top_left.y + (top_right.x - top_left.x)
)
INNER JOIN aoc03_trees bottom_right ON (
	-- same deal as bottom_left, except we reference top_right instead
	bottom_right.x = top_right.x - (top_right.y - top_left.y) AND
	bottom_right.y = top_right.y + (top_right.x - top_left.x)
)
;
