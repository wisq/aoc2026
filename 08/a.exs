defmodule Password do
  @enforce_keys [:seed, :range]
  defstruct(@enforce_keys)

  def load(file) do
    File.stream!(file)
    |> Enum.map(&String.trim/1)
    |> then(fn
      [
        "Seed: " <> seed,
        "Password start: " <> start,
        "Password length: " <> length
      ] ->
        start = String.to_integer(start) - 1
        length = String.to_integer(length)

        %Password{
          seed: seed,
          range: start..(start + length - 1)
        }
    end)
  end

  def solve(%Password{seed: seed, range: range}) do
    offset = String.length(seed)

    range
    |> Enum.map(&char_at(seed, offset, &1))
    |> Enum.join("")
  end

  def char_at(seed, offset, pos) when pos < offset, do: String.at(seed, pos)

  def char_at(seed, offset, pos) do
    step = triangular_root(pos - offset) |> floor()
    out_end = triangular(step + 1) + offset
    within_pos = out_end - pos - 1
    source_pos = step + within_pos

    IO.puts(
      "pos #{pos} in step #{step} (index #{within_pos}) wants character at pos #{source_pos}"
    )

    char_at(seed, offset, source_pos)
  end

  def triangular(n), do: div(n * (n + 1), 2)
  def triangular_root(n), do: (:math.sqrt(8 * n + 1) - 1) / 2
end

System.argv()
|> Enum.each(fn file ->
  Password.load(file)
  |> IO.inspect()
  |> Password.solve()
  |> IO.inspect()
end)
