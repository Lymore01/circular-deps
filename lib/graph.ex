defmodule Graph do
  defstruct vertices: %{}

  def add_vertex(%Graph{vertices: vertices} = graph, vertex) do
    %Graph{graph | vertices: Map.put_new(vertices, vertex, [])}
  end

  def add_edge(%Graph{vertices: vertices} = graph, from, to) do
    updated_vertices = Map.update(vertices, from, [to], fn edges -> [to | edges] end)
    %Graph{graph | vertices: updated_vertices}
  end

  def neighbors(%Graph{vertices: vertices}, vertex) do
    Map.get(vertices, vertex, [])
  end

  def dfs(graph, start) do
    dfs(graph, start, MapSet.new()) |> Enum.reverse()
  end

  defp dfs(%Graph{} = graph, vertex, visited) do
    if MapSet.member?(visited, vertex) do
      []
    else
      visited = MapSet.put(visited, vertex)
      neighbors = neighbors(graph, vertex)

      Enum.reduce(neighbors, [vertex], fn neighbor, acc ->
        acc ++ dfs(graph, neighbor, visited)
      end)
    end
  end

  def detect_cycle_with_path(%Graph{vertices: vertices} = graph) do
    vertices
    |> Map.keys()
    |> Enum.reduce_while(:ok, fn vertex, acc ->
      case dfs_cycle(graph, vertex, MapSet.new(), [], []) do
        {:error, cycle} -> {:halt, {:error, cycle}}
        :ok -> {:cont, acc}
      end
    end)
  end

  defp dfs_cycle(graph, vertex, visited, stack, path) do
    cond do
      MapSet.member?(visited, vertex) and vertex in stack ->
        cycle_start_index = Enum.find_index(Enum.reverse(path), fn v -> v == vertex end)
        cycle_path = Enum.reverse([vertex | path])

        {:error, Enum.take(cycle_path, cycle_start_index + 2)}

      MapSet.member?(visited, vertex) ->
        :ok

      true ->
        visited = MapSet.put(visited, vertex)
        stack = [vertex | stack]
        path = [vertex | path]

        Enum.reduce_while(neighbors(graph, vertex), :ok, fn neighbor, acc ->
          case dfs_cycle(graph, neighbor, visited, stack, path) do
            {:error, _} = error -> {:halt, error}
            :ok -> {:cont, :ok}
          end
        end)
    end
  end

  def view_graph(%Graph{vertices: vertices}) do
    vertices
  end
end
