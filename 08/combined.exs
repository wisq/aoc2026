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

  def solve(%Password{seed: seed, range: range}, extra_start) do
    offset = String.length(seed)

    range
    |> Enum.map(&Kernel.+(&1, extra_start))
    |> Enum.map(&char_at(seed, offset, &1))
    |> Enum.join("")
  end

  def char_at(seed, offset, pos) when pos < offset, do: String.at(seed, pos)

  def char_at(seed, offset, pos) do
    step = triangular_root(pos - offset) |> floor()
    out_end = triangular(step + 1) + offset
    within_pos = out_end - pos - 1
    source_pos = step + within_pos
    char_at(seed, offset, source_pos)
  end

  def triangular(n), do: div(n * (n + 1), 2)
  def triangular_root(n), do: (:math.sqrt(8 * n + 1) - 1) / 2
end

defmodule Timed do
  def run(desc, fun) do
    {ms, rval} = :timer.tc(fun, :millisecond)
    IO.puts("#{desc}: #{ms} ms")
    rval
  end
end

System.argv()
|> Enum.each(fn file ->
  password = Password.load(file) |> IO.inspect()

  [{1, 0}, {2, 100_000_000_000_000}]
  |> Enum.each(fn {part, extra} ->
    {ms, answer} = :timer.tc(Password, :solve, [password, extra], :microsecond)
    IO.puts("Solved part #{part} in #{ms} µs: #{inspect(answer)}")
  end)
end)
