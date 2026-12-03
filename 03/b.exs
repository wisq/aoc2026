defmodule TreeSquares do
  def run(file) do
    trees = load(file)
    tree_set = MapSet.new(trees)

    get_rotated_idiot(trees, tree_set)
    |> Enum.uniq()
    |> Enum.count()
    |> IO.inspect()
  end

  defp load(file) do
    File.stream!(file)
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, row} ->
      line
      |> String.trim()
      |> String.graphemes()
      |> Enum.with_index()
      |> Enum.flat_map(fn
        {"#", col} -> [{row, col}]
        {".", _} -> []
      end)
    end)
  end

  defp get_rotated_idiot([], _), do: []

  defp get_rotated_idiot([a_tree | rest], tree_set) do
    rest
    |> Enum.flat_map(fn b_tree ->
      other_points(a_tree, b_tree)
      |> Enum.flat_map(fn [p1, p2] ->
        if MapSet.member?(tree_set, p1) && MapSet.member?(tree_set, p2) do
          [MapSet.new([a_tree, b_tree, p1, p2])]
        else
          []
        end
      end)
    end)
    |> Kernel.++(get_rotated_idiot(rest, tree_set))
  end

  # for example
  #
  # .#...
  # ....#
  # .....
  # #....
  # ...#.
  #
  # assuming the top two are a_tree and b_tree respectively
  # then lower is the lower two
  # and upper is a hypothetical rectangle up above
  #
  #   #
  #      #
  #
  # .#...
  # ....#
  # .....
  # #....
  # ...#.

  defp other_points({a_row, a_col}, {b_row, b_col}) do
    row_delta = b_row - a_row
    col_delta = b_col - a_col

    upper = [
      {a_row - col_delta, a_col + row_delta},
      {b_row - col_delta, b_col + row_delta}
    ]

    lower = [
      {a_row + col_delta, a_col - row_delta},
      {b_row + col_delta, b_col - row_delta}
    ]

    [upper, lower]
  end
end

[file] = System.argv()
TreeSquares.run(file)
