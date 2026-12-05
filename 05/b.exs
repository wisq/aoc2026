Code.require_file("button.ex")

defmodule Microwave do
  def run(buttons) do
    ets = :ets.new(:seen, [:set])
    walk(0, buttons, ets)
  end

  defp walk(value, _, _) when value > 9999, do: []

  defp walk(value, buttons, ets) do
    if :ets.member(ets, value) do
      []
    else
      :ets.insert(ets, {value, true})

      buttons
      |> Enum.flat_map(fn btn ->
        Button.press(btn, value)
        |> walk(buttons, ets)
      end)
      |> then(fn list -> [value | list] end)
    end
  end
end

[file] = System.argv()

File.read!(file)
|> String.split()
|> Enum.map(&Button.parse/1)
|> IO.inspect()
|> Microwave.run()
|> Enum.uniq()
|> IO.inspect()
|> Enum.sum()
|> IO.inspect()
