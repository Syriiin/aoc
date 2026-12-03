defmodule Day3 do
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
    map = parse_map(input)

    %{
      part1: count_squares(map, false),
      part2: count_squares(map, true)
    }
  end

  defp parse_map(input) do
    input
    |> to_lines()
    |> Enum.map(fn line ->
      line
      |> to_chars()
      |> Enum.map(&if &1 == "#", do: :tree, else: :ground)
      |> List.to_tuple()
    end)
    |> List.to_tuple()
  end

  defp to_lines(string) do
    String.split(string, "\n", trim: true)
  end

  defp to_chars(string) do
    string
    |> String.trim()
    |> String.graphemes()
  end

  defp count_squares(map, allow_rotation) do
    max_index = tuple_size(map) - 1

    all_coords = for y <- 0..max_index, x <- 0..max_index, do: {x, y}

    all_coords
    |> Enum.map(fn {x, y} -> count_squares_starting_from(map, x, y, allow_rotation) end)
    |> Enum.sum()
  end

  defp count_squares_starting_from(map, x_start, y_start, allow_rotation) do
    max_index = tuple_size(map) - 1

    max_possible_size = min(max_index - x_start, max_index - y_start)

    if max_possible_size > 0 do
      1..max_possible_size
      |> Enum.map(fn size ->
        max_possible_rotation =
          if allow_rotation do
            size - 1
          else
            0
          end

        Enum.count(0..max_possible_rotation, fn rotation ->
          is_square(map, x_start, y_start, size, rotation)
        end)
      end)
      |> Enum.sum()
    else
      0
    end
  end

  defp is_square(map, x_start, y_start, size, rotation) do
    is_tree(map, x_start + rotation, y_start) and
      is_tree(map, x_start + size, y_start + rotation) and
      is_tree(map, x_start, y_start + size - rotation) and
      is_tree(map, x_start + size - rotation, y_start + size)
  end

  defp is_tree(map, x, y) do
    tile =
      map
      |> elem(y)
      |> elem(x)

    tile == :tree
  end
end

Day3.main("input.txt")
# Day3.main("input.example.txt")
