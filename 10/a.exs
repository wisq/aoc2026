defmodule Maze do
  @enforce_keys [:paths, :start, :goal]
  defstruct(@enforce_keys)

  def load_many(file) do
    File.stream!(file)
    |> Enum.map(&String.trim/1)
    |> Enum.chunk_by(&String.length/1)
    |> Enum.reject(fn
      [""] -> true
      _ -> false
    end)
    |> Enum.map(&load/1)
  end

  defp load(lines) do
    lines
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, y} ->
      line
      |> String.trim()
      |> String.graphemes()
      |> Enum.with_index()
      |> Enum.map(fn {char, x} ->
        {parse_cell(char), {x, y}}
      end)
    end)
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> then(fn %{path: paths, start: starts, goal: goals} ->
      Enum.zip_with(
        Enum.sort(starts),
        Enum.sort(goals),
        fn {x1, _} = start, {x2, _} = goal ->
          %Maze{
            start: start,
            goal: goal,
            paths:
              paths
              |> Enum.filter(fn {x, _} -> x in x1..x2 end)
              |> MapSet.new()
          }
        end
      )
    end)
  end

  defp parse_cell("#"), do: :wall
  defp parse_cell("."), do: :path
  defp parse_cell("@"), do: :start
  defp parse_cell("S"), do: :goal
end

defmodule Walk do
  @enforce_keys [:seen, :queue, :steps]
  defstruct(@enforce_keys)

  def steps(%Maze{start: start} = maze) do
    set = MapSet.new([start])

    try do
      %Walk{
        seen: set,
        queue: set,
        steps: 1
      }
      |> walk(maze)
    catch
      {:goal, steps} -> steps
    end
  end

  defp walk(%Walk{queue: queue, seen: seen, steps: steps}, %Maze{paths: paths, goal: goal} = maze) do
    queue
    |> Enum.flat_map(fn {x, y} ->
      [
        {x + 1, y},
        {x - 1, y},
        {x, y + 1},
        {x, y - 1}
      ]
      |> Enum.filter(fn
        ^goal -> throw({:goal, steps})
        c -> c not in seen && c in paths
      end)
    end)
    |> MapSet.new()
    |> then(fn found ->
      %Walk{
        queue: found,
        seen: MapSet.union(seen, found),
        steps: steps + 1
      }
      |> walk(maze)
    end)
  end
end

[file] = System.argv()

Maze.load_many(file)
|> Enum.map(fn chunk ->
  chunk
  |> Enum.map(&Walk.steps/1)
  |> IO.inspect(charlists: :as_lists)
  |> Enum.sum()
end)
|> IO.inspect()
|> Enum.product()
|> IO.inspect()
