defmodule Day1 do
  def main(path) do
    case File.read(path) do
      {:ok, input} ->
        result = process_input(input)

        result.part1
        |> inspect(pretty: true)
        |> (&("Part 1 Answer: " <> &1)).()
        |> IO.puts()

        result.part2
        |> inspect(pretty: true)
        |> (&("Part 2 Answer: " <> &1)).()
        |> IO.puts()

      {:error, _} ->
        {
          IO.puts("unable to read input.txt. exiting..."),
          exit({:shutdown, 1})
        }
    end
  end

  defp process_input(input) do
    ids =
      input
      |> to_lines()
      |> Enum.map(&String.to_integer/1)

    ids_sorted_by_count = get_ids_sorted_by_count(ids)

    most_common_ids =
      ids_sorted_by_count
      |> Enum.take(3)

    least_common_ids =
      ids_sorted_by_count
      |> Enum.reverse()
      |> Enum.take(3)

    %{
      part1: Enum.product(most_common_ids),
      part2: Enum.product(least_common_ids)
    }
  end

  defp to_lines(string) do
    String.split(string, "\n", trim: true)
  end

  defp get_ids_sorted_by_count(ids) do
    id_counts =
      ids
      |> Enum.group_by(& &1)
      |> Map.new(fn {id, id_list} -> {id, Enum.count(id_list)} end)

    ids
      |> Enum.uniq()
      |> Enum.sort_by(&id_counts[&1], :desc)
  end
end

Day1.main("input.txt")
# Day1.main("input.example.txt")
