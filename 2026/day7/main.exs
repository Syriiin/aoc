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
      |> collapse_aliases()

    {waypoints, incomplete_instructions} = map_waypoints(instructions)

    File.write("instructions", inspect(instructions, pretty: true, limit: :infinity))

    File.write(
      "incomplete_instructions",
      inspect(incomplete_instructions, pretty: true, limit: :infinity)
    )

    File.write("waypoints", inspect(waypoints, pretty: true, limit: :infinity))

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

  defp collapse_aliases(instructions) do
    # O(n^2) at worst but we can optimise later if needed (a reduce would be better)
    {waypoint, alias_waypoint} =
      Enum.find_value(instructions, {nil, nil}, fn instruction ->
        case instruction do
          {waypoint, :at, coords} ->
            find_at_alias(instructions, waypoint, coords)

          {waypoint, :relative, ref, offset} ->
            find_relative_alias(instructions, waypoint, ref, offset)

          {waypoint, :between, ref1, ref2} ->
            find_between_alias(instructions, waypoint, ref1, ref2)

          _ ->
            nil
        end
      end)

    if waypoint != nil do
      new_instructions = replace_aliases(instructions, alias_waypoint, waypoint)
      collapse_aliases(new_instructions)
    else
      instructions
    end
  end

  defp find_at_alias(instructions, waypoint, coords) do
    Enum.find_value(instructions, fn instruction ->
      case instruction do
        {^waypoint, :at, ^coords} -> nil
        {alias_waypoint, :at, ^coords} -> {waypoint, alias_waypoint}
        _ -> nil
      end
    end)
  end

  defp find_relative_alias(instructions, waypoint, ref, offset) do
    negative_offset = negate_vector(offset)

    Enum.find_value(instructions, fn instruction ->
      case instruction do
        {^waypoint, :relative, ^ref, ^offset} -> nil
        {^ref, :relative, ^waypoint, ^negative_offset} -> nil
        {alias_waypoint, :relative, ^ref, ^offset} -> {waypoint, alias_waypoint}
        {^waypoint, :relative, alias_ref, ^offset} -> {ref, alias_ref}
        {^ref, :relative, alias_waypoint, ^negative_offset} -> {waypoint, alias_waypoint}
        {alias_ref, :relative, ^waypoint, ^negative_offset} -> {ref, alias_ref}
        _ -> nil
      end
    end)
  end

  defp find_between_alias(instructions, waypoint, ref1, ref2) do
    Enum.find_value(instructions, fn instruction ->
      case instruction do
        {^waypoint, :between, ^ref1, ^ref2} -> nil
        {alias_waypoint, :between, ^ref1, ^ref2} -> {waypoint, alias_waypoint}
        {^waypoint, :between, alias_ref1, ^ref2} -> {ref1, alias_ref1}
        {^waypoint, :between, ^ref1, alias_ref2} -> {ref2, alias_ref2}
        {^waypoint, :between, ^ref2, ^ref1} -> nil
        {alias_waypoint, :between, ^ref2, ^ref1} -> {waypoint, alias_waypoint}
        {^waypoint, :between, ^ref2, alias_ref1} -> {ref1, alias_ref1}
        {^waypoint, :between, alias_ref2, ^ref1} -> {ref2, alias_ref2}
        _ -> nil
      end
    end)
  end

  defp replace_aliases(instructions, alias_waypoint, original_waypoint) do
    Enum.map(instructions, fn instruction ->
      case instruction do
        {^alias_waypoint, :at, coords} ->
          {original_waypoint, :at, coords}

        {^alias_waypoint, :relative, ref, coords} ->
          {original_waypoint, :relative, ref, coords}

        {rel, :relative, ^alias_waypoint, coords} ->
          {rel, :relative, original_waypoint, coords}

        {^alias_waypoint, :between, ref1, ref2} ->
          {original_waypoint, :between, ref1, ref2}

        {middle, :between, ^alias_waypoint, ref2} ->
          {middle, :between, original_waypoint, ref2}

        {middle, :between, ref1, ^alias_waypoint} ->
          {middle, :between, ref1, original_waypoint}

        _ ->
          instruction
      end
    end)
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
                     {reference2,
                      {waypoint_x - (reference1_x - waypoint_x),
                       waypoint_y - (reference1_y - waypoint_y)}}
                   ]}

                middle_known and reference2_known ->
                  {waypoint_x, waypoint_y} = waypoints[middle]
                  {reference2_x, reference2_y} = waypoints[reference2]

                  {[instruction],
                   [
                     {reference1,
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
                      m2m =
                        try_known_middle_to_unknown_middle(
                          instructions,
                          waypoints,
                          reference1,
                          reference2
                        )

                      case m2m do
                        {unknown_middle, {offset1_x, offset1_y}, {offset2_x, offset2_y}} ->
                          {middle_x, middle_y} = waypoints[middle]

                          {[],
                           [
                             {unknown_middle,
                              {middle_x + Integer.floor_div(offset1_x + offset2_x, 2),
                               middle_y + Integer.floor_div(offset1_y + offset2_y, 2)}}
                           ]}

                        _ ->
                          nil
                      end
                  end

                reference1_known ->
                  # check if ref2 is relative of middle or other way
                  relative_instruction =
                    find_relative_instruction(instructions, reference2, middle)

                  case relative_instruction do
                    {^reference2, :relative, ^middle, offset} ->
                      {middle_coords, ref2_coords} =
                        resolve_known_reference_relative(
                          waypoints[reference1],
                          offset
                        )

                      {[instruction, relative_instruction],
                       [{reference2, ref2_coords}, {middle, middle_coords}]}

                    {^middle, :relative, ^reference2, offset} ->
                      {ref2_coords, middle_coords} =
                        resolve_known_reference_relative(
                          waypoints[reference1],
                          negate_vector(offset)
                        )

                      {[instruction, relative_instruction],
                       [{reference2, ref2_coords}, {middle, middle_coords}]}

                    _ ->
                      nil
                  end

                reference2_known ->
                  # check if ref1 is relative of middle or other way
                  relative_instruction =
                    find_relative_instruction(instructions, reference1, middle)

                  case relative_instruction do
                    {^reference1, :relative, ^middle, offset} ->
                      {middle_coords, ref1_coords} =
                        resolve_known_reference_relative(
                          waypoints[reference2],
                          offset
                        )

                      {[instruction, relative_instruction],
                       [{reference1, ref1_coords}, {middle, middle_coords}]}

                    {^middle, :relative, ^reference1, offset} ->
                      {ref1_coords, middle_coords} =
                        resolve_known_reference_relative(
                          waypoints[reference2],
                          negate_vector(offset)
                        )

                      {[instruction, relative_instruction],
                       [{reference1, ref1_coords}, {middle, middle_coords}]}

                    _ ->
                      nil
                  end

                true ->
                  nil
              end
          end
        end
      )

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

  defp try_known_middle_to_unknown_middle(instructions, waypoints, ref1, ref2) do
    {unknown_middle, offset1, offset2} =
      Enum.find_value(instructions, {nil, nil, nil}, fn instruction ->
        case instruction do
          {middle, :between, rel1, rel2} ->
            middle_unknown = not Map.has_key?(waypoints, middle)
            ref1_rel1_instruction = find_relative_instruction(instructions, ref1, rel1)
            ref2_rel2_instruction = find_relative_instruction(instructions, ref2, rel2)
            ref1_rel2_instruction = find_relative_instruction(instructions, ref1, rel2)
            ref2_rel1_instruction = find_relative_instruction(instructions, ref2, rel1)

            cond do
              middle_unknown and ref1_rel1_instruction != nil and ref2_rel2_instruction != nil ->
                offset1 =
                  case ref1_rel1_instruction do
                    {^rel1, :relative, ^ref1, offset} ->
                      offset

                    {^ref1, :relative, ^rel1, offset} ->
                      negate_vector(offset)
                  end

                offset2 =
                  case ref2_rel2_instruction do
                    {^rel2, :relative, ^ref2, offset} ->
                      offset

                    {^ref2, :relative, ^rel2, offset} ->
                      negate_vector(offset)
                  end

                {middle, offset1, offset2}

              middle_unknown and ref1_rel2_instruction != nil and ref2_rel1_instruction != nil ->
                offset1 =
                  case ref1_rel2_instruction do
                    {^rel2, :relative, ^ref1, offset} ->
                      offset

                    {^ref1, :relative, ^rel2, offset} ->
                      negate_vector(offset)
                  end

                offset2 =
                  case ref2_rel1_instruction do
                    {^rel1, :relative, ^ref2, offset} ->
                      offset

                    {^ref2, :relative, ^rel1, offset} ->
                      negate_vector(offset)
                  end

                {middle, offset1, offset2}

              true ->
                nil
            end

          _ ->
            nil
        end
      end)

    if unknown_middle == nil do
      nil
    else
      {unknown_middle, offset1, offset2}
    end
  end

  defp negate_vector({x, y}) do
    {-x, -y}
  end

  defp resolve_known_middle_relative({middle_x, middle_y}, {offset_x, offset_y}) do
    offset_from_middle_x = Integer.floor_div(offset_x, 2)
    offset_from_middle_y = Integer.floor_div(offset_y, 2)
    relative_coords = {middle_x + offset_from_middle_x, middle_y + offset_from_middle_y}
    reference_coords = {middle_x - offset_from_middle_x, middle_y - offset_from_middle_y}
    {relative_coords, reference_coords}
  end

  # ref1 is known, apply offset to get to middle, then again for ref2
  defp resolve_known_reference_relative(
         {reference_x, reference_y},
         {offset_x, offset_y}
       ) do
    middle_coords = {reference_x + offset_x, reference_y + offset_y}
    relative_coords = {reference_x + offset_x * 2, reference_y + offset_y * 2}
    {middle_coords, relative_coords}
  end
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

# okay there's one more insight we need to implement. some points are equal to eachother, so we can dedupe some.
# after deduping, there may be new simplifications possible

# possible aliases:
# - two points :at same coords
# - two :relative with same waypoint or ref and same offset
# - two :relative with waypoint=ref or ref=waypoint and negative offset
# - two :between with two common points
