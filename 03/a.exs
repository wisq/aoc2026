defmodule TreeSquares do
  def run(file) do
    trees = load(file)
    max_row = trees |> Enum.map(fn {row, _} -> row end) |> Enum.max()
    max_col = trees |> Enum.map(fn {_, col} -> col end) |> Enum.max()

    trees
    |> Enum.sum_by(fn {row, col} ->
      count_diagonal({row, col}, {row + 1, col + 1}, trees, max_row, max_col)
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

  defp count_diagonal(_, {try_row, try_col}, _, max_row, max_col)
       when try_row > max_row or try_col > max_col, do: 0

  defp count_diagonal({my_row, my_col}, {try_row, try_col}, trees, max_row, max_col) do
    [
      {my_row, try_col},
      {try_row, my_col},
      {try_row, try_col}
    ]
    |> Enum.all?(&MapSet.member?(trees, &1))
    |> then(fn
      true -> 1
      false -> 0
    end)
    |> Kernel.+(
      count_diagonal(
        {my_row, my_col},
        {try_row + 1, try_col + 1},
        trees,
        max_row,
        max_col
      )
    )
  end
end

[file] = System.argv()
TreeSquares.run(file)
