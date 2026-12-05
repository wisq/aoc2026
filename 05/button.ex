defmodule Button do
  @enforce_keys [:mode]
  defstruct(
    mode: nil,
    args: nil
  )

  def parse("[" <> rest), do: rest |> String.trim_trailing("]") |> parse()
  def parse("bksp"), do: %Button{mode: :backspace}
  def parse("oct"), do: %Button{mode: :to_octal}
  def parse("*" <> n), do: %Button{mode: :multiply, args: String.to_integer(n)}
  def parse("/" <> n), do: %Button{mode: :divide, args: String.to_integer(n)}

  def parse(other) do
    case String.split(other, "->") do
      [from, to] -> %Button{mode: :transpose, args: {from, to}}
      [n] -> %Button{mode: :type, args: String.to_integer(n)}
    end
  end

  def press(%Button{mode: :type, args: n}, value), do: value * 10 + n
  def press(%Button{mode: :multiply, args: n}, value), do: value * n
  def press(%Button{mode: :divide, args: n}, value), do: div(value, n)
  def press(%Button{mode: :backspace}, value), do: div(value, 10)

  def press(%Button{mode: :to_octal}, value) do
    value
    |> Integer.to_string(8)
    |> String.to_integer()
  end

  def press(%Button{mode: :transpose, args: {from, to}}, value) do
    value
    |> Integer.to_string()
    |> String.replace(from, to)
    |> String.to_integer()
  end
end
