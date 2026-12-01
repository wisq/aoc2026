[file] = System.argv()

frequencies =
  File.stream!(file)
  |> Enum.reduce(%{}, fn line, acc ->
    id = line |> String.trim() |> String.to_integer()
    Map.update(acc, id, 1, &Kernel.+(&1, 1))
  end)
  |> Enum.sort_by(fn {_id, count} -> count end, :desc)

[
  {"Most common", Enum.take(frequencies, 3)},
  {"Least common", Enum.take(frequencies, -3)}
]
|> Enum.each(fn {desc, elems} ->
  math = elems |> Enum.map(fn {id, _c} -> id end) |> Enum.join(" x ")
  product = elems |> Enum.product_by(fn {id, _count} -> id end)
  IO.puts("#{desc}: #{math} = #{product}")
end)
