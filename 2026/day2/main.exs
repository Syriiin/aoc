defmodule Day2 do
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
    instructions =
      input
      |> to_chars()

    waypoints = ["r", "o", "y", "g", "b", "v"]

    optimal_instructions = generate_optimal_instructions(instructions, waypoints)

    %{
      part1: calculate_distance(instructions, waypoints),
      part2: calculate_distance(optimal_instructions, waypoints)
    }
  end

  defp to_chars(string) do
    string
    |> String.trim()
    |> String.split("", trim: true)
  end

  defp calculate_distance(instructions, waypoints) do
    movements =
      [Enum.at(waypoints, 0) | instructions]
      |> Enum.chunk_every(2, 1, :discard)

    distances =
      movements
      |> Enum.map(fn [from, to] ->
        distance =
          waypoints
          |> Stream.cycle()
          |> Stream.drop_while(&(&1 != from))
          |> Stream.take_while(&(&1 != to))
          |> Enum.count()

        if distance == 0, do: Enum.count(waypoints), else: distance
      end)

    Enum.sum(distances)
  end

  defp generate_optimal_instructions(instructions, waypoints) do
    [head | tail] = waypoints
    ideal_order = [head | Enum.reverse(tail)]

    instructions
    |> Enum.sort_by(fn i -> Enum.find_index(ideal_order, &(&1 == i)) end)
  end
end

Day2.main("input.txt")
# Day2.main("input.example.txt")
# Day2.main("input.example2.txt")
