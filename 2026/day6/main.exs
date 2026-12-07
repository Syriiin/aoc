defmodule Day6 do
  @desired_id1 {47, 30}
  @desired_id2 {29, 59}
  @desired_id3 {56, 35}
  @target_id "2026"
  # @desired_id1 {11, 20}
  # @desired_id2 {10, 22}
  # @desired_id3 {12, 20}
  # @target_id "7"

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

    {grid, coord_offset} = build_grid(nodes)

    center = find_center(grid)

    {x, y} = find_coords_for_id(grid, @target_id, coord_offset)

    %{
      part1: String.to_integer(center),
      part2: "#{x},#{y}"
    }
  end

  defp parse_instruction_line(line) do
    [source, connections_csv] = String.split(line, "-")
    connections = String.split(connections_csv, ",")
    {source, connections}
  end

  defp build_grid(nodes) do
    grid_size = floor(:math.sqrt(map_size(nodes)))

    empty_grid = List.duplicate(List.duplicate(nil, grid_size), grid_size)

    first_corner =
      Enum.find(nodes, fn {_id, connections} -> length(connections) == 2 end)

    first_corner_grid = put_node(empty_grid, first_corner, 0, 0)
    nodes_minus_first_corner = Map.delete(nodes, elem(first_corner, 0))

    {first_row_grid, nodes_minus_first_row} =
      add_first_row_nodes(first_corner_grid, nodes_minus_first_corner, 1)

    filled_grid = add_next_nodes(first_row_grid, nodes_minus_first_row, 0, 1)

    possible_orientations =
      Enum.flat_map(0..3, fn rotation ->
        [
          %{rotations: rotation, flipped: false},
          %{rotations: rotation, flipped: true}
        ]
      end)

    Enum.find_value(possible_orientations, fn orientation ->
      grid = apply_orientation(filled_grid, orientation[:rotations], orientation[:flipped])
      {x1, y1} = find_coords_for_id(grid, "1")

      {desired_x1, desired_y1} = @desired_id1

      offset = {desired_x1 - x1, desired_y1 - y1}

      id2 = find_coords_for_id(grid, "2", offset)
      id3 = find_coords_for_id(grid, "3", offset)

      if id2 == @desired_id2 and id3 == @desired_id3 do
        {grid, offset}
      end
    end)
  end

  defp put_node(grid, new_node, x, y) do
    old_row = Enum.at(grid, y)

    List.replace_at(grid, y, List.replace_at(old_row, x, new_node))
  end

  defp add_first_row_nodes(grid, nodes, x) do
    {_prev_id, candidates} = get_node_at(grid, x - 1, 0)

    node_id =
      Enum.find(candidates, fn candidate ->
        Map.has_key?(nodes, candidate) and length(nodes[candidate]) < 4
      end)

    node = {node_id, nodes[node_id]}

    new_grid = put_node(grid, node, x, 0)
    new_nodes = Map.delete(nodes, elem(node, 0))

    if x + 1 == length(grid) do
      {new_grid, new_nodes}
    else
      add_first_row_nodes(new_grid, new_nodes, x + 1)
    end
  end

  defp get_node_at(grid, x, y) do
    grid |> Enum.at(y) |> Enum.at(x)
  end

  defp add_next_nodes(grid, nodes, _x, _y) when nodes == %{}, do: grid

  defp add_next_nodes(grid, nodes, x, y) do
    {_upper_id, candidates} = get_node_at(grid, x, y - 1)

    node_id = Enum.find(candidates, fn candidate -> Map.has_key?(nodes, candidate) end)
    node = {node_id, nodes[node_id]}

    new_grid = put_node(grid, node, x, y)
    new_nodes = Map.delete(nodes, elem(node, 0))

    if x + 1 == length(grid) do
      add_next_nodes(new_grid, new_nodes, 0, y + 1)
    else
      add_next_nodes(new_grid, new_nodes, x + 1, y)
    end
  end

  defp find_center(grid) do
    size = length(grid)

    middle_coord = floor(size / 2)

    {center_id, _connections} = get_node_at(grid, middle_coord, middle_coord)
    center_id
  end

  defp find_coords_for_id(grid, target_id, {x_offset, y_offset} \\ {0, 0}) do
    y =
      Enum.find_index(grid, fn row ->
        Enum.find(row, fn {id, _connections} -> id == target_id end)
      end)

    x = Enum.find_index(Enum.at(grid, y), fn {id, _connections} -> id == target_id end)

    {x_offset + x, y_offset + y}
  end

  defp flip(grid) do
    Enum.map(grid, &Enum.reverse/1)
  end

  defp apply_orientation(grid, rotations, flipped) do
    rotated = rotate(grid, rotations)

    if flipped do
      flip(rotated)
    else
      rotated
    end
  end

  defp rotate(grid, 0), do: grid

  defp rotate(grid, n) do
    size = length(grid)

    new_grid =
      Enum.map(0..(size - 1), fn y ->
        Enum.map(0..(size - 1), fn x ->
          get_node_at(grid, y, size - x - 1)
        end)
      end)

    rotate(new_grid, n - 1)
  end
end

Day6.main("input.txt")
# Day6.main("input.example.txt")
