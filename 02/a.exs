[file] = System.argv()

waypoints =
  "roygbv"
  |> String.graphemes()
  |> Enum.with_index()
  |> Map.new()

File.read!(file)
|> String.trim()
|> String.graphemes()
|> Enum.reduce({0, 0}, fn step, {old_pos, dist} ->
  new_pos = Map.fetch!(waypoints, step)

  add_dist =
    case new_pos - old_pos do
      n when n > 0 -> n
      n when n <= 0 -> 6 + n
    end

  {new_pos, dist + add_dist}
end)
|> IO.inspect()
