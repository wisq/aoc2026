defmodule Coords do
  def parse(file) do
    File.stream!(file)
    |> Stream.map(&String.trim/1)
    |> Enum.reduce({[], %{}}, fn
      "find " <> node_str, {to_find, known_coords} ->
        node = String.to_integer(node_str)
        {[node | to_find], known_coords}

      line, {to_find, known_coords} ->
        [node_str, coords_str] = line |> String.split("=")
        [x_str, y_str] = coords_str |> String.split(",")

        node = String.to_integer(node_str)
        x = String.to_integer(x_str)
        y = String.to_integer(y_str)

        {to_find, Map.put(known_coords, node, {x, y})}
    end)
  end
end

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

  def connections(graph, node), do: Map.fetch!(graph, node)

  def corners(graph) do
    graph
    |> Enum.filter(fn {_node, conns} -> MapSet.size(conns) == 2 end)
    |> Enum.map(fn {node, _conns} -> node end)
  end

  defp filter_outline(graph) do
    filtered =
      graph
      |> Enum.filter(fn {_node, conns} -> MapSet.size(conns) in 2..3 end)
      |> Map.new()

    remaining = filtered |> Map.keys() |> MapSet.new()

    filtered
    |> Map.new(fn {node, conns} ->
      {node, MapSet.intersection(conns, remaining)}
    end)
  end

  def edges(graph) do
    [start_corner | other_corners] = corners(graph)
    other_corners = MapSet.new(other_corners)

    outline = filter_outline(graph)

    [edge1, edge2] =
      Graph.connections(outline, start_corner)
      |> Enum.map(&follow_edge(outline, start_corner, &1, other_corners))

    seen =
      [edge1, edge2]
      |> Enum.map(&MapSet.new/1)
      |> Enum.reduce(&MapSet.union/2)

    [missing_corner] = other_corners |> Enum.reject(&(&1 in seen))

    [edge3, edge4] =
      Graph.connections(outline, missing_corner)
      |> Enum.map(&follow_edge(outline, missing_corner, &1, other_corners))

    [edge1, edge2, edge3, edge4]
  end

  defp follow_edge(graph, last, node, dest) do
    graph
    |> Graph.connections(node)
    |> MapSet.delete(last)
    |> MapSet.to_list()
    |> then(fn [next] ->
      if next in dest do
        [last, node, next]
      else
        [last | follow_edge(graph, node, next, dest)]
      end
    end)
  end
end

defmodule Walk do
  @enforce_keys [:graph, :queue, :seen]
  defstruct(@enforce_keys)

  alias __MODULE__

  def new(graph, node) when is_integer(node), do: new(graph, [node])
  def new(graph, nodes) when is_list(nodes), do: new(graph, MapSet.new(nodes))

  def new(graph, %MapSet{} = nodes) do
    %Walk{
      graph: graph,
      queue: nodes,
      seen: nodes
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

  def distances_to(walk, targets, depth \\ 0)

  def distances_to(%Walk{} = walk, targets, 0) when is_list(targets) do
    target_map = targets |> Map.new(fn t -> {t, nil} end)
    distances_to(walk, target_map, 0)
  end

  def distances_to(%Walk{} = walk, %{} = targets, depth) do
    targets =
      targets
      |> Map.new(fn
        {t, nil} ->
          dist = if t in walk.queue, do: depth, else: nil
          {t, dist}

        {t, dist} when is_integer(dist) ->
          {t, dist}
      end)

    if targets |> Enum.all?(fn {_, dist} -> !is_nil(dist) end) do
      targets
    else
      Walk.step(walk)
      |> distances_to(targets, depth + 1)
    end
  end
end

defmodule Edge do
  @enforce_keys [:nodes]
  defstruct(
    side: nil,
    coord: nil,
    nodes: nil
  )

  def new(nodes), do: %Edge{nodes: nodes}

  def distances_to(%Edge{} = edge, graph, targets) when is_list(targets) do
    Walk.new(graph, edge.nodes)
    |> Walk.distances_to(targets)
  end

  def classify(%Edge{} = edge, known_coords, graph) do
    distances = distances_to(edge, graph, Map.keys(known_coords))

    known_coords
    |> Enum.map(fn {node, {x, y}} ->
      dist = Map.fetch!(distances, node)

      [
        {:left, x - dist},
        {:right, x + dist},
        {:top, y - dist},
        {:bottom, y + dist}
      ]
      |> MapSet.new()
    end)
    |> Enum.reduce(&MapSet.intersection/2)
    |> MapSet.to_list()
    |> then(fn [{side, coord}] ->
      %Edge{edge | side: side, coord: coord}
    end)
  end
end

defmodule Locator do
  def run(graph_file, coords_file) do
    graph = Graph.parse(graph_file)
    {find_coords, known_coords} = Coords.parse(coords_file)

    found =
      graph
      |> Graph.edges()
      |> Enum.map(&Edge.new/1)
      |> Enum.map(&Edge.classify(&1, known_coords, graph))
      |> Enum.flat_map(fn %Edge{side: side, coord: coord} = edge ->
        edge
        |> Edge.distances_to(graph, find_coords)
        |> Enum.map(fn {f, dist} ->
          case side do
            :left -> {f, :x, coord + dist}
            :right -> {f, :x, coord - dist}
            :top -> {f, :y, coord + dist}
            :bottom -> {f, :y, coord - dist}
          end
        end)
      end)
      |> Enum.group_by(fn {f, xy, _} -> {f, xy} end)
      |> Map.new(fn {k, v} -> {k, Enum.uniq(v)} end)

    find_coords
    |> Map.new(fn f ->
      [{^f, :x, x}] = Map.fetch!(found, {f, :x})
      [{^f, :y, y}] = Map.fetch!(found, {f, :y})
      {f, {x, y}}
    end)
  end
end

apply(Locator, :run, System.argv())
|> IO.inspect()
