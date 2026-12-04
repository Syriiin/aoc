defmodule Day4 do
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
    damaged_barcodes =
      input
      |> to_lines()
      |> Enum.map(&String.graphemes/1)

    printing_instructions = Enum.map(damaged_barcodes, &find_optimal_instructions/1)

    total_instruction_count =
      printing_instructions
      |> Enum.map(&Enum.count/1)
      |> Enum.sum()

    total_giant_printing_instructions =
      damaged_barcodes
      |> List.flatten()
      |> find_optimal_instructions()
      |> Enum.count()

    %{
      part1: total_instruction_count,
      part2: total_giant_printing_instructions
    }
  end

  defp to_lines(string) do
    String.split(string, "\n", trim: true)
  end

  defp find_optimal_instructions(damaged_barcode) do
    Enum.reduce_while(1..Enum.count(damaged_barcode), nil, fn n, _acc ->
      chunks = Enum.chunk_every(damaged_barcode, n, n, Stream.cycle(["?"]))

      unique_colours_per_slot =
        transpose(chunks)
        |> Enum.map(fn l -> l |> Enum.sort() |> Enum.dedup() end)
        |> Enum.map(fn l -> if l == ["?"], do: l, else: Enum.reject(l, &(&1 == "?")) end)

      is_valid_instruction_set =
        unique_colours_per_slot
        |> Enum.all?(fn l -> Enum.count(l) <= 1 end)

      if is_valid_instruction_set do
        {:halt, List.flatten(unique_colours_per_slot)}
      else
        {:cont, nil}
      end
    end)
  end

  defp transpose(list_of_lists) do
    Enum.zip_with(list_of_lists, & &1)
  end
end

Day4.main("input.txt")
# Day4.main("input.example.txt")
