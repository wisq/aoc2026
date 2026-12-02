IO.read(:stdio, :eof)
|> String.trim()
|> String.graphemes()
|> Enum.sort_by(fn
  "r" -> 1
  "o" -> 6
  "y" -> 5
  "g" -> 4
  "b" -> 3
  "v" -> 2
end)
|> Enum.join("")
|> IO.puts()
