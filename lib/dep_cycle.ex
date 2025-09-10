defmodule DepCycle do
  require Graph
  @file_path "lib/data/deps.json"

  defp read_from_file() do
    case File.read(@file_path) do
      {:ok, content} -> Jason.decode!(content)
      {:error, reason} -> raise "Failed to read file: #{inspect(reason)}"
    end
  end

  defp generate_graph_from_file() do
    content = read_from_file()
    graph = %Graph{}

    graph =
      Enum.reduce(content, graph, fn item, graph ->
        [{from, tos}] = Map.to_list(item)
        graph = Graph.add_vertex(graph, from)

        graph =
          Enum.reduce(tos, graph, fn to, graph ->
            graph = Graph.add_vertex(graph, to)
            Graph.add_edge(graph, from, to)
          end)

        graph
      end)

    graph
  end

  # check circular dependency
  defp check_for_circular_dep(graph) do
    Graph.detect_cycle_with_path(graph)
  end

  def run() do
    graph = generate_graph_from_file()
    check_for_circular_dep(graph)
  end
end
