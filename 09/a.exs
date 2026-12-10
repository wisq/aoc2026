defmodule Grid do
  defmodule Cell do
    def parse("."), do: :damaged
    def parse("#"), do: :blocked
    def parse("|"), do: :up_down
    def parse("-"), do: :left_right
    def parse("F"), do: :down_right
    def parse("L"), do: :up_right
    def parse("7"), do: :down_left
    def parse("J"), do: :up_left

    def to_string(:damaged), do: "."
    def to_string(:blocked), do: "#"
    def to_string(:up_down), do: "|"
    def to_string(:left_right), do: "-"
    def to_string(:down_right), do: "F"
    def to_string(:up_right), do: "L"
    def to_string(:down_left), do: "7"
    def to_string(:up_left), do: "J"

    def base_cost(:damaged), do: 0
    def base_cost(:blocked), do: 0
    def base_cost(:up_down), do: 2
    def base_cost(:left_right), do: 3
    def base_cost(:down_right), do: 5
    def base_cost(:up_right), do: 11
    def base_cost(:down_left), do: 7
    def base_cost(:up_left), do: 13

    def generate(:up, :down), do: :up_down
    def generate(:down, :up), do: :up_down
    def generate(:left, :right), do: :left_right
    def generate(:right, :left), do: :left_right
    def generate(:down, :right), do: :down_right
    def generate(:right, :down), do: :down_right
    def generate(:up, :right), do: :up_right
    def generate(:right, :up), do: :up_right
    def generate(:down, :left), do: :down_left
    def generate(:left, :down), do: :down_left
    def generate(:up, :left), do: :up_left
    def generate(:left, :up), do: :up_left

    def connects_to(nil, _), do: :cannot
    def connects_to(:blocked, _), do: :cannot
    def connects_to(:damaged, _), do: :can

    def connects_to(:up_down, {0, -1}), do: :must
    def connects_to(:up_down, {0, +1}), do: :must
    def connects_to(:up_down, {_, 0}), do: :cannot

    def connects_to(:left_right, {-1, 0}), do: :must
    def connects_to(:left_right, {+1, 0}), do: :must
    def connects_to(:left_right, {0, _}), do: :cannot

    def connects_to(:down_right, {0, +1}), do: :must
    def connects_to(:down_right, {+1, 0}), do: :must
    def connects_to(:down_right, {_, _}), do: :cannot

    def connects_to(:up_right, {0, -1}), do: :must
    def connects_to(:up_right, {+1, 0}), do: :must
    def connects_to(:up_right, {_, _}), do: :cannot

    def connects_to(:down_left, {0, +1}), do: :must
    def connects_to(:down_left, {-1, 0}), do: :must
    def connects_to(:down_left, {_, _}), do: :cannot

    def connects_to(:up_left, {0, -1}), do: :must
    def connects_to(:up_left, {-1, 0}), do: :must
    def connects_to(:up_left, {_, _}), do: :cannot
  end

  def load(file) do
    File.stream!(file)
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, y} ->
      line
      |> String.trim()
      |> String.graphemes()
      |> Enum.with_index()
      |> Enum.map(fn {char, x} ->
        {{x, y}, Cell.parse(char)}
      end)
    end)
    |> Map.new()
  end

  def deduce(grid, {x, y}) do
    [
      up: {0, -1},
      down: {0, +1},
      left: {-1, 0},
      right: {+1, 0}
    ]
    |> Enum.map(fn {direction, {xo, yo}} ->
      Map.get(grid, {x + xo, y + yo})
      |> Cell.connects_to({-xo, -yo})
      |> then(fn status -> {status, direction} end)
    end)
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> then(fn
      %{must: [d1, d2]} -> Cell.generate(d1, d2)
      %{must: [d1], can: [d2]} -> Cell.generate(d1, d2)
      %{must: _} -> nil
      %{can: [d1, d2]} -> Cell.generate(d1, d2)
      %{can: _} -> nil
    end)
  end

  def solve(old_grid) do
    old_grid
    |> Enum.reduce({old_grid, false}, fn
      {{x, y}, :damaged}, {grid, changed} ->
        case deduce(grid, {x, y}) do
          nil -> {grid, changed}
          cell when is_atom(cell) -> {Map.put(grid, {x, y}, cell), true}
        end

      _, acc ->
        acc
    end)
    |> then(fn
      {new_grid, true} -> solve(new_grid)
      {new_grid, false} -> new_grid
    end)
  end

  def print_cost(grid) do
    grid
    |> Enum.sum_by(fn {{x, y}, cell} ->
      Cell.base_cost(cell) * position_factor({x, y})
    end)
  end

  defp position_factor({x, y}), do: 1 + y + x * 1000

  def to_iodata(grid) do
    {mx, my} = grid |> Map.keys() |> Enum.max()

    0..my
    |> Enum.map(fn y ->
      0..mx
      |> Enum.map(fn x ->
        Map.fetch!(grid, {x, y})
        |> Cell.to_string()
      end)
    end)
    |> Enum.intersperse("\n")
  end
end

[file] = System.argv()

grid =
  Grid.load(file)
  |> Grid.solve()

Grid.to_iodata(grid)
|> IO.puts()

Grid.print_cost(grid)
|> IO.inspect(label: "print cost")
