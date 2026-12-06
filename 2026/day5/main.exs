defmodule Day5 do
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
    buttons =
      input
      |> String.trim()
      |> String.split(" ")

    operations = Enum.map(buttons, &parse_button/1)

    three_press_operation_permutations = generate_permutations(operations, 3)
    three_press_possible_results = calculate_possibilities(three_press_operation_permutations)

    %{
      part1: Enum.sum_by(three_press_possible_results, &String.to_integer/1),
      part2: nil
    }
  end

  defp parse_button(button) do
    case button do
      <<"[", a::binary-size(1), "]">> ->
        {:write, {a}}

      <<"[*", a::binary-size(1), "]">> ->
        {:multiple, {String.to_integer(a)}}

      <<"[/", a::binary-size(1), "]">> ->
        {:divide, {String.to_integer(a)}}

      <<"[", a::binary-size(1), "->", b::binary-size(1), "]">> ->
        {:replace, {a, b}}

      "[oct]" ->
        {:octal, {}}

      "[bksp]" ->
        {:backspace, {}}

      _ ->
        nil
    end
  end

  defp generate_permutations(_, 0), do: [[]]

  defp generate_permutations(buttons, max_size) do
    Enum.flat_map(buttons, fn button ->
      for tail <- generate_permutations(buttons, max_size - 1),
          do: [button | tail]
    end)
  end

  defp calculate_possibilities(operation_permutations) do
    operation_permutations
    |> Enum.map(fn buttons ->
      Enum.reduce(buttons, "0", fn button, acc -> apply_operation(acc, button) end)
    end)
    |> Enum.uniq()
  end

  defp apply_operation(x, operation) do
    case operation do
      {:write, {a}} ->
        if x == "0" do
          a
        else
          x <> a
        end

      {:multiple, {a}} ->
        x
        |> String.to_integer()
        |> (&(&1 * a)).()
        |> Integer.to_string()

      {:divide, {a}} ->
        x
        |> String.to_integer()
        |> Integer.floor_div(a)
        |> Integer.to_string()

      {:replace, {a, b}} ->
        String.replace(x, a, b)

      {:octal, _} ->
        x
        |> String.to_integer(10)
        |> Integer.to_string(8)

      {:backspace, _} ->
        if String.length(x) == 1 do
          "0"
        else
          String.slice(x, 0..-2//1)
        end

      _ ->
        x
    end
  end
end

Day5.main("input.txt")
# Day5.main("input.example.txt")
