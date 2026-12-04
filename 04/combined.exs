defmodule Barcode do
  @enforce_keys [:bounds, :chars, :by_index]
  defstruct(@enforce_keys)
  alias __MODULE__

  def load(partial) do
    partial = String.trim(partial)
    # This also doubles as the list of possible instruction sizes,
    # so it needs to be one-based.
    bounds = 1..String.length(partial)

    chars =
      partial
      |> String.graphemes()
      |> Enum.with_index(1)
      |> Enum.map(fn
        {"?", _} -> nil
        {c, i} -> {c, i}
      end)
      |> Enum.reject(&is_nil/1)

    by_index =
      chars
      |> Map.new(fn {c, i} -> {i, c} end)

    %Barcode{
      bounds: bounds,
      chars: chars,
      by_index: by_index
    }
  end

  def least_instructions(%Barcode{} = barcode) do
    barcode.bounds
    |> Enum.find(fn size ->
      barcode.chars
      |> Enum.all?(&can_repeat?(&1, size, barcode))
    end)
  end

  defp can_repeat?({char, index}, size, %Barcode{} = barcode) do
    barcode.bounds
    |> Enum.filter(fn
      ^index -> false
      # select only indices `i` that are some multiple of `size` away from `index`
      i -> rem(index - i, size) == 0
    end)
    |> then(&Map.take(barcode.by_index, &1))
    |> Enum.all?(fn {_, c} -> c == char end)
  end
end

[file] = System.argv()

lines =
  File.stream!(file)
  |> Enum.map(&String.trim/1)

lines
|> Enum.map(fn partial ->
  trimmed = String.trim(partial)

  trimmed
  |> Barcode.load()
  |> Barcode.least_instructions()
  |> then(fn c -> {c, trimmed} end)
end)
|> IO.inspect()
|> Enum.sum_by(fn {c, _} -> c end)
|> IO.inspect(label: "part 1")

lines
|> Enum.join("")
|> Barcode.load()
|> Barcode.least_instructions()
|> IO.inspect(label: "part 2")
