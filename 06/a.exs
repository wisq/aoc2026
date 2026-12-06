defmodule Graph do
  def new, do: %{}

  def parse(file) do
    File.stream!(file)
    |> Enum.reduce(new(), fn line, g ->
      [from_str, rest] =
        line
        |> String.trim()
        |> String.split("-", parts: 2)

      from = String.to_integer(from_str)

      rest
      |> String.split(",")
      |> Enum.reduce(g, fn to_str, g ->
        to = String.to_integer(to_str)
        put(g, from, to)
      end)
    end)
  end

  def put(graph, from, to) do
    graph
    |> Map.update(from, MapSet.new([to]), &MapSet.put(&1, to))
    |> Map.update(to, MapSet.new([from]), &MapSet.put(&1, from))
  end

  def corners(graph) do
    graph
    |> Enum.filter(fn {_node, conns} -> MapSet.size(conns) == 2 end)
    |> Enum.map(fn {node, _conns} -> node end)
  end

  def connections(graph, node), do: Map.fetch!(graph, node)
end

defmodule Walk do
  @enforce_keys [:graph, :queue, :seen]
  defstruct(@enforce_keys)

  alias __MODULE__

  def new(graph, node) do
    %Walk{
      graph: graph,
      queue: MapSet.new([node]),
      seen: MapSet.new([node])
    }
  end

  def step(%Walk{} = walk) do
    found =
      walk.queue
      |> Enum.flat_map(&Graph.connections(walk.graph, &1))
      |> MapSet.new()
      |> MapSet.difference(walk.seen)

    %Walk{walk | queue: found, seen: MapSet.union(walk.seen, found)}
  end
end

[file] = System.argv()
graph = Graph.parse(file)
walks = Graph.corners(graph) |> Enum.map(&Walk.new(graph, &1))

1..1000
|> Enum.reduce_while(walks, fn _, old ->
  new = old |> Enum.map(&Walk.step/1)
  common = new |> Enum.map(& &1.queue) |> Enum.reduce(&MapSet.intersection/2)

  case MapSet.size(common) do
    1 -> {:halt, common}
    0 -> {:cont, new}
  end
end)
|> IO.inspect()
