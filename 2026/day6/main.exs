defmodule Day6 do
  def main(path) do
    case File.read(path) do
      {:ok, input} ->
        result = process_input(input)

        IO.puts("Part 1 Answer: #{inspect(result.part1)}")
        IO.puts("Part 2 Answer: #{inspect(result.part2)}")

      {:error, _} ->
        IO.puts("unable to read input.txt. exiting...")
        exit({:shutdown, 1})
    end
  end

  defp process_input(input) do
    instructions =
      input
      |> String.split("\n", trim: true)
      |> Enum.map(&parse_instruction_line/1)

    nodes =
      instructions
      |> Enum.reduce(%{}, fn {source, connections}, acc ->
        new_nodes =
          Map.from_keys(connections, [source])
          |> Map.put(source, connections)

        Map.merge(acc, new_nodes, fn _k, v1, v2 -> Enum.uniq(v1 ++ v2) end)
      end)

    center = find_center(nodes)

    %{
      part1: String.to_integer(center),
      part2: nil
    }
  end

  defp parse_instruction_line(line) do
    [source, connections_csv] = String.split(line, "-")
    connections = String.split(connections_csv, ",")
    {source, connections}
  end

  defp find_center(nodes) do
    if(map_size(nodes) == 1) do
      nodes
      |> Map.keys()
      |> hd()
    else
      outside_nodes =
        nodes
        |> Map.filter(fn {_k, v} -> length(v) < 4 end)
        |> Map.keys()

      middle_nodes =
        nodes
        |> Map.filter(fn {k, _v} -> k not in outside_nodes end)
        |> Map.new(fn {k, v} -> {k, Enum.filter(v, &(&1 not in outside_nodes))} end)

      find_center(middle_nodes)
    end
  end
end

Day6.main("input.txt")
# Day6.main("input.example.txt")
