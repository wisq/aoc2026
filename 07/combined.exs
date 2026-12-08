Nx.default_backend({EXLA.Backend, client: :host})

defmodule Row do
  defmodule Parser do
    import NimbleParsec

    @node_name utf8_string([?A..?Z], min: 1)
    @coord_part integer(min: 1, max: 5)
    @signed_coord_part utf8_char([?+, ?-])
                       |> concat(@coord_part)
                       |> reduce({__MODULE__, :to_signed_int, []})

    @coords @coord_part
            |> ignore(string(","))
            |> concat(@coord_part)
            |> reduce({List, :to_tuple, []})

    @offset @signed_coord_part
            |> ignore(string(","))
            |> concat(@signed_coord_part)
            |> reduce({List, :to_tuple, []})

    @is_at ignore(string(" is at "))
           |> concat(@coords)
           |> tag(:at)
    @is_offset ignore(string(" is "))
               |> concat(@offset)
               |> ignore(string(" from "))
               |> concat(@node_name)
               |> tag(:offset)
    @is_between ignore(string(" is between "))
                |> concat(@node_name)
                |> ignore(string(" and "))
                |> concat(@node_name)
                |> tag(:between)

    defparsec(
      :parse,
      @node_name
      |> choice([@is_at, @is_between, @is_offset])
      |> eos()
    )

    def to_signed_int([?+, int]), do: int
    def to_signed_int([?-, int]), do: -int
  end

  @enforce_keys [:node, :coefficients, :constants]
  defstruct(@enforce_keys)

  def parse(line) do
    line
    |> String.trim()
    |> Parser.parse()
    |> then(fn {:ok, [name, data], "", _, _, _} ->
      new(name, data)
    end)
  end

  defp new(name, {:at, [{x, y}]}) do
    %Row{
      node: name,
      coefficients: %{name => 1},
      constants: {x, y}
    }
  end

  defp new(to, {:offset, [{x, y}, from]}) do
    %Row{
      node: to,
      coefficients: %{from => -1, to => 1},
      constants: {x, y}
    }
  end

  defp new(middle, {:between, [left, right]}) do
    %Row{
      node: middle,
      coefficients: %{left => -1, right => -1, middle => 2},
      constants: {0, 0}
    }
  end
end

defmodule Graph do
  def load(file) do
    File.stream!(file)
    |> Enum.reject(&String.starts_with?(&1, "#"))
    |> Enum.map(&Row.parse/1)
  end

  def solve(rows, to_solve) do
    rows = rows |> reject_unused_rows(to_solve)

    columns =
      rows
      |> Enum.flat_map(&Map.keys(&1.coefficients))
      |> Enum.uniq()

    coefs_tensor =
      rows
      |> Enum.map(fn %Row{coefficients: coefs} ->
        columns
        |> Enum.map(&Map.get(coefs, &1, 0))
      end)
      |> Nx.tensor(type: :f64)

    x_tensor =
      rows
      |> Enum.map(fn %Row{constants: {x, _y}} -> x end)
      |> Nx.tensor(type: :f64)

    y_tensor =
      rows
      |> Enum.map(fn %Row{constants: {_x, y}} -> y end)
      |> Nx.tensor(type: :f64)

    x_solved = Timed.run("Solve X", fn -> Nx.LinAlg.least_squares(coefs_tensor, x_tensor) end)
    y_solved = Timed.run("Solve Y", fn -> Nx.LinAlg.least_squares(coefs_tensor, y_tensor) end)

    [
      columns,
      Nx.to_list(x_solved),
      Nx.to_list(y_solved)
    ]
    |> Enum.zip_with(fn [node, x, y] ->
      {node, {round(x), round(y)}}
    end)
    |> Map.new()
  end

  defmodule Walk do
    @enforce_keys [:seen]
    defstruct(
      seen: nil,
      retry: false
    )

    def reachable_nodes(initial, rows) do
      row_nodes =
        rows
        |> Enum.map(fn %Row{coefficients: coefs} ->
          coefs
          |> Map.keys()
          |> MapSet.new()
        end)

      initial
      |> MapSet.new()
      |> walk_reachable(row_nodes)
    end

    defp walk_reachable(seen, row_nodes) do
      row_nodes
      |> Enum.reduce(
        %Walk{seen: seen},
        fn nodes, walk ->
          {seen, unseen} = Enum.split_with(nodes, &(&1 in walk.seen))

          cond do
            Enum.empty?(seen) ->
              # don't care about this row (yet)
              walk

            Enum.empty?(unseen) ->
              # we've already fully dealt with this row
              walk

            true ->
              # now we care about this row
              %Walk{seen: MapSet.union(walk.seen, nodes), retry: true}
          end
        end
      )
      |> then(fn
        %Walk{seen: seen, retry: true} -> walk_reachable(seen, row_nodes)
        %Walk{seen: seen, retry: false} -> seen
      end)
    end
  end

  defp reject_unused_rows(rows, to_solve) do
    used_nodes = Walk.reachable_nodes(to_solve, rows)

    rows
    |> Enum.filter(fn %Row{coefficients: coefs} ->
      coefs
      |> Map.keys()
      |> Enum.any?(&(&1 in used_nodes))
    end)
  end
end

defmodule Timed do
  def run(desc, fun) do
    {ms, rval} = :timer.tc(fun, :millisecond)
    IO.puts("#{desc}: #{ms} ms")
    rval
  end
end

[file | to_solve] = System.argv()
graph = Timed.run("Load", fn -> Graph.load(file) end)
solution = Timed.run("Solve", fn -> Graph.solve(graph, to_solve) end)

solution
|> Map.take(to_solve)
|> Enum.each(fn {k, v} -> IO.inspect(v, label: k) end)
