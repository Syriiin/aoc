defmodule Day7 do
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

    {waypoints, incomplete_instructions} = map_waypoints(instructions)

    File.write("instructions", inspect(instructions, pretty: true, limit: :infinity))

    File.write(
      "incomplete_instructions",
      inspect(incomplete_instructions, pretty: true, limit: :infinity)
    )

    File.write("waypoints", inspect(waypoints, pretty: true, limit: :infinity))

    IO.inspect(length(instructions))
    IO.inspect(length(incomplete_instructions))

    # tree = build_dep_tree(instructions, "X")

    # IO.inspect(tree)

    {shovel_x, shovel_y} = Map.get(waypoints, "SHOVEL", {nil, nil})
    {barrel_x, barrel_y} = Map.get(waypoints, "X", {nil, nil})

    %{
      part1: "#{shovel_x},#{shovel_y}",
      part2: "#{barrel_x},#{barrel_y}"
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
    {resolved_instructions, found_waypoints} =
      Enum.find_value(
        instructions,
        {[], []},
        fn instruction ->
          case instruction do
            {waypoint, :at, {x, y}} ->
              {[instruction], [{waypoint, {x, y}}]}

            {waypoint, :relative, reference, {x, y}} ->
              cond do
                Map.has_key?(waypoints, reference) ->
                  {reference_x, reference_y} = waypoints[reference]
                  {[instruction], [{waypoint, {reference_x + x, reference_y + y}}]}

                Map.has_key?(waypoints, waypoint) ->
                  {waypoint_x, waypoint_y} = waypoints[waypoint]
                  {[instruction], [{reference, {waypoint_x - x, waypoint_y - y}}]}

                true ->
                  nil
              end

            {middle, :between, reference1, reference2} ->
              reference1_known = Map.has_key?(waypoints, reference1)
              reference2_known = Map.has_key?(waypoints, reference2)
              middle_known = Map.has_key?(waypoints, middle)

              cond do
                reference1_known and reference2_known ->
                  {reference1_x, reference1_y} = waypoints[reference1]
                  {reference2_x, reference2_y} = waypoints[reference2]

                  {[instruction],
                   [
                     {middle,
                      {Integer.floor_div(reference1_x + reference2_x, 2),
                       Integer.floor_div(reference1_y + reference2_y, 2)}}
                   ]}

                middle_known and reference1_known ->
                  {waypoint_x, waypoint_y} = waypoints[middle]
                  {reference1_x, reference1_y} = waypoints[reference1]

                  {[instruction],
                   [
                     {middle,
                      {waypoint_x - (reference1_x - waypoint_x),
                       waypoint_y - (reference1_y - waypoint_y)}}
                   ]}

                middle_known and reference2_known ->
                  {waypoint_x, waypoint_y} = waypoints[middle]
                  {reference2_x, reference2_y} = waypoints[reference2]

                  {[instruction],
                   [
                     {middle,
                      {waypoint_x - (reference2_x - waypoint_x),
                       waypoint_y - (reference2_y - waypoint_y)}}
                   ]}

                middle_known ->
                  # check if one ref is relative of other
                  relative_instruction =
                    find_relative_instruction(instructions, reference1, reference2)

                  case relative_instruction do
                    {^reference1, :relative, ^reference2, offset} ->
                      {ref1_coords, ref2_coords} =
                        resolve_known_middle_relative(waypoints[middle], offset)

                      {[instruction, relative_instruction],
                       [{reference1, ref1_coords}, {reference2, ref2_coords}]}

                    {^reference2, :relative, ^reference1, offset} ->
                      {ref2_coords, ref1_coords} =
                        resolve_known_middle_relative(waypoints[middle], offset)

                      {[instruction, relative_instruction],
                       [{reference1, ref1_coords}, {reference2, ref2_coords}]}

                    _ ->
                      nil
                  end

                reference1_known ->
                  # check if ref2 is relative of middle or other way
                  relative_instruction =
                    find_relative_instruction(instructions, reference2, middle)

                  case relative_instruction do
                    {^reference2, :relative, ^middle, offset} ->
                      {middle_coords, ref2_coords} =
                        resolve_known_reference_relative_from_middle(
                          waypoints[reference1],
                          offset
                        )

                      {[instruction, relative_instruction],
                       [{reference2, ref2_coords}, {middle, middle_coords}]}

                    {^middle, :relative, ^reference2, offset} ->
                      {ref2_coords, middle_coords} =
                        resolve_known_reference_relative_from_reference(
                          waypoints[reference1],
                          offset
                        )

                      {[instruction, relative_instruction],
                       [{reference2, ref2_coords}, {middle, middle_coords}]}

                    _ ->
                      nil
                  end

                reference2_known ->
                  # check if ref1 is relative of middle or other way
                  # ref1_is_rel_of_middle =
                  nil

                true ->
                  nil
              end
          end
        end
      )

    IO.inspect(found_waypoints)

    if length(found_waypoints) > 0 do
      map_next_waypoint(
        instructions -- resolved_instructions,
        Enum.reduce(found_waypoints, waypoints, fn {found_waypoint, found_coords}, acc ->
          Map.put(acc, found_waypoint, found_coords)
        end)
      )
    else
      {waypoints, instructions}
    end
  end

  defp find_relative_instruction(instructions, waypoint1, waypoint2) do
    Enum.find(instructions, fn instruction ->
      case instruction do
        {^waypoint1, :relative, ^waypoint2, _offset} -> true
        {^waypoint2, :relative, ^waypoint1, _offset} -> true
        _ -> false
      end
    end)
  end

  defp resolve_known_middle_relative({middle_x, middle_y}, {offset_x, offset_y}) do
    offset_from_middle_x = Integer.floor_div(offset_x, 2)
    offset_from_middle_y = Integer.floor_div(offset_y, 2)
    relative_coords = {middle_x + offset_from_middle_x, middle_y + offset_from_middle_y}
    reference_coords = {middle_x - offset_from_middle_x, middle_y - offset_from_middle_y}
    {relative_coords, reference_coords}
  end

  # ref1 is known, and ref2 is relative of middle
  defp resolve_known_reference_relative_from_middle(
         {reference_x, reference_y},
         {offset_x, offset_y}
       ) do
    middle_coords = {reference_x + offset_x, reference_y + offset_y}
    relative_coords = {reference_x + offset_x * 2, reference_y + offset_y * 2}
    {middle_coords, relative_coords}
  end

  # ref1 is known, and middle is relative of ref2
  defp resolve_known_reference_relative_from_reference(
         {reference1_x, reference2_y},
         {offset_x, offset_y}
       ) do
    middle_coords = {reference1_x + -offset_x, reference2_y + -offset_y}
    relative_coords = {reference1_x + -offset_x * 2, reference2_y + -offset_y * 2}
    {middle_coords, relative_coords}
  end

  # defp build_dep_tree(instructions, target, seen \\ []) do
  #   # find instructions referencing target, which havent been seen before
  #   dependencies =
  #     Enum.filter(instructions, fn instruction ->
  #       case instruction do
  #         {^target, :at, _coords} ->
  #           IO.inspect(instruction)
  #           true

  #         {^target, :relative, reference, _coords} ->
  #           IO.inspect(instruction)
  #           build_dep_tree(instructions -- [instruction], reference, levels + 1)
  #           true

  #         {waypoint, :relative, ^target, _coords} ->
  #           IO.inspect(instruction)
  #           build_dep_tree(instructions -- [instruction], waypoint, levels + 1)
  #           true

  #         {^target, :between, reference1, reference2} ->
  #           IO.inspect(instruction)
  #           build_dep_tree(instructions -- [instruction], reference1, levels + 1)
  #           build_dep_tree(instructions -- [instruction], reference2, levels + 1)
  #           true

  #         {waypoint, :between, ^target, reference2} ->
  #           IO.inspect(instruction)
  #           build_dep_tree(instructions -- [instruction], waypoint, levels + 1)
  #           build_dep_tree(instructions -- [instruction], reference2, levels + 1)
  #           true

  #         {waypoint, :between, reference1, ^target} ->
  #           IO.inspect(instruction)
  #           build_dep_tree(instructions -- [instruction], waypoint, levels + 1)
  #           build_dep_tree(instructions -- [instruction], reference1, levels + 1)
  #           true

  #         _ ->
  #           false
  #       end
  #     end)

  #   # if dependencies do
  #   #   now_seen = seen ++ dependencies

  #   #   {target, Enum.map(dependencies, fn dependency -> nil end)}
  #   # else

  #   # end
  # end

  # defp solve_for(instructions, target) do
  #   #
  #   Enum.find_value(instructions, fn instruction ->
  #     case instruction do
  #       {^target, :at, _coords} ->
  #         IO.inspect(instruction)
  #         true

  #       {^target, :relative, reference, _coords} ->
  #         IO.inspect(instruction)
  #         true

  #       {waypoint, :relative, ^target, _coords} ->
  #         IO.inspect(instruction)
  #         true

  #       {^target, :between, reference1, reference2} ->
  #         IO.inspect(instruction)
  #         true

  #       {waypoint, :between, ^target, reference2} ->
  #         IO.inspect(instruction)
  #         true

  #       {waypoint, :between, reference1, ^target} ->
  #         IO.inspect(instruction)
  #         true

  #       _ ->
  #         false
  #     end
  #   end)
  # end
end

Day7.main("input.txt")
# Day7.main("input.example.txt")
# Day7.main("input.example2.txt")

# for part 1, we could get away with not mapping out all the points of interest, but i get the feeling we're going to need it for part 2, so we might as well.

# 1. parse the instructions into tuples
# {waypoint, :at, {x, y}}
# {waypoint, :relative, reference, {x, y}}
# {waypoint, :between, reference1, reference2}
# 2. populate a map with known waypoints, removing them from the instruction set when added, ending up with either an empty list of a bunch of incomplete instructions
#     (start with :at, then recurse down rest by looking for known references)
# 3. SHOVEL should be an index in the map

# part 2 awaits...
# just get X now!
# ... ofc it's not found... GAH!

# some waypoints have multiple definitions, so for some we can work backwards
# in addition to looking for definitions that can be solved, we can look for between or relative definitions of waypoints we do know referencing a waypoint we dont

# okay we have an issue where the data structure isnt suitable now.
# there can be multiple instructions per waypoint, so a map doesnt naturally fit, we may be best off returning to a map+list

# if we're right that we can work backwards we should be able to use our previous approach, and add a condition that
#   ... if we see a :relative or :between for a waypoint we already know, it might inform the position of its reference

# we only want to remove an instruction if we know the location of all it's parts, which we must, if we have successfully used it to place a waypoint

# {"X",
#  [
#    {{"DPKR", :relative, "X", {323, -99}},
#     [
#       {{"DPKR", :at, {123, 456}, []}}
#     ]}
#  ]}

#  okay new insight
# we can also simplify two part instructions combining a :relative and a :between
# for any :between where we know one fixed point and know a relative between the other two points, we can apply the vector the other way

# few possible ways this can work:
#   1. middle is known, one ref is relative of other ref
#     - relative = middle + half of relative vector
#     - reference = middle - half of relative vector
#   2. one ref is known, other is relative of middle
#     - middle = ref + relative vector
#     - relative = ref + (relative vector * 2)

# we need two functions to solve these two cases, which we can call from a pattern matcher

# solve_middle_known(middle, middle_coords, reference, relative, offset) -> [{reference, reference_coords}, {relative, relative_coords}]
# solve_reference_known(reference, reference_coords, middle, relative, offset) -> [{middle, middle_coords}, {relative, relative_coords}]

# we have two options for pattern matching into these functions, pattern match all the possibilities, or do a first pass over the instructions to duplicate all instructions for the symmetric reference points and just match on a single case of each

# okay i just also realised theres another possibility that allows for unique solutions for 3, 4, 5 or any number of :betweens together if they form a rigid body with their inner segments, and each has a known outer point
# eg an equalateral triangle in the center with the final point of the three :betweens being known as spikes in one direction or the other
# but i have no idea yet how that would be programatically implemented, so i'll assume its not part of the puzzle for now... pls...

# alright i implemented it, and it was all a waste, turns out it's as i feared and didnt think aoc would actually do: it requires an equation solver like z3 (or manually implementing that in code, but yea no)
# a shame. i was expecting that all problems were going to be solvable with logic and general purpose code.
# oh well, i reckon my solution would have been much more satisfying. it would allow people to use z3 if they want but also just resolve this simple form of equation

# actually looking at other examples, it looks like it might actually be possible with one more pattern added.
# if we find a known middle with both references relative to the references of another between with an unknown middle,
#   we can find that unknown middle by applying the average of the relative offset vectors in the direction of known to unknown
# if i had correctly got the dep tree function working i probably would have seen that, but who knows
