Code.require_file("button.ex")

defmodule Microwave do
  def walk(value, _, 0), do: [value]

  def walk(value, buttons, depth) do
    buttons
    |> Enum.flat_map(fn btn ->
      Button.press(btn, value)
      |> walk(buttons, depth - 1)
    end)
  end
end

[file] = System.argv()

buttons =
  File.read!(file)
  |> String.split()
  |> Enum.map(&Button.parse/1)
  |> IO.inspect()

Microwave.walk(0, buttons, 3)
|> Enum.uniq()
|> IO.inspect()
|> Enum.sum()
|> IO.inspect()
