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
      |> Enum.map(&parse_instruction/1)

    {waypoints, _incomplete_instructions} = map_waypoints(instructions)

    {shovel_x, shovel_y} = Map.get(waypoints, "SHOVEL", {nil, nil})

    %{
      part1: "#{shovel_x},#{shovel_y}",
      part2: nil
    }
  end

  defp parse_instruction(line) do
    [waypoint, description] = String.split(line, " is ", parts: 2)

    cond do
      String.contains?(description, "at") ->
        "at " <> coords = description
        [x, y] = String.split(coords, ",", parts: 2)
        {waypoint, :at, {String.to_integer(x), String.to_integer(y)}}

      String.contains?(description, "from") ->
        [offset, reference] = String.split(description, " from ", parts: 2)
        [x, y] = String.split(offset, ",", parts: 2)
        {waypoint, :relative, reference, {String.to_integer(x), String.to_integer(y)}}

      String.contains?(description, "between") ->
        "between " <> references = description
        [reference1, reference2] = String.split(references, " and ", parts: 2)
        {waypoint, :between, reference1, reference2}
    end
  end

  defp map_waypoints(instructions) do
    map_next_waypoint(instructions, %{})
  end

  defp map_next_waypoint(instructions, waypoints) do
    {instruction, found_waypoint, coords} =
      Enum.find_value(
        instructions,
        {nil, nil, nil},
        fn instruction ->
          case instruction do
            {waypoint, :at, {x, y}} ->
              {instruction, waypoint, {x, y}}

            {waypoint, :relative, reference, {x, y}} ->
              if Map.has_key?(waypoints, reference) do
                {reference_x, reference_y} = waypoints[reference]
                {instruction, waypoint, {reference_x + x, reference_y + y}}
              end

            {waypoint, :between, reference1, reference2} ->
              if Map.has_key?(waypoints, reference1) and Map.has_key?(waypoints, reference2) do
                {reference1_x, reference1_y} = waypoints[reference1]
                {reference2_x, reference2_y} = waypoints[reference2]

                {instruction, waypoint,
                 {Integer.floor_div(reference1_x + reference2_x, 2),
                  Integer.floor_div(reference1_y + reference2_y, 2)}}
              end
          end
        end
      )

    if found_waypoint do
      map_next_waypoint(
        List.delete(instructions, instruction),
        Map.put(waypoints, found_waypoint, coords)
      )
    else
      {waypoints, instructions}
    end
  end
end

Day6.main("input.txt")
# Day6.main("input.example.txt")

