defmodule TreeSquares do
  def run(file) do
    trees = load(file)
    by_column = index_by_column(trees)

    trees
    |> Enum.group_by(fn {row, _} -> row end)
    |> Enum.sum_by(fn {_row, trees} ->
      trees
      |> Enum.sort()
      |> count_row(by_column)
    end)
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
    |> MapSet.new()
  end

  defp index_by_column(trees) do
    trees
    |> Enum.group_by(fn {_, col} -> col end)
    |> Map.new(fn {col, trees} ->
      {col, MapSet.new(trees, fn {row, ^col} -> row end)}
    end)
  end

  defp count_row([], _), do: 0

  defp count_row([{row, col} | rest], by_column) do
    my_row_set = Map.fetch!(by_column, col)

    rest
    |> Enum.map(fn {_row, col} -> col end)
    |> then(&Map.take(by_column, &1))
    |> Enum.sum_by(fn {other_col, other_row_set} ->
      MapSet.intersection(my_row_set, other_row_set)
      |> Enum.count(fn other_row ->
        # We've found a rectangle.
        # To be counted as a square, we need two things:
        # 1: The row size must equal the column size.
        # 2: It needs to be lower than us (so we don't double-count).
        other_row > row && other_row - row == other_col - col
      end)
    end)
    |> Kernel.+(count_row(rest, by_column))
  end
end

[file] = System.argv()
TreeSquares.run(file)
