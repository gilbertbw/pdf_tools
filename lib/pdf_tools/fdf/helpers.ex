defmodule FDF.Helpers do
  def add_unique_values(fdf) do
    lines = fdf
    |> String.split("\n")


    {_, out_lines} = Enum.reduce(lines, {1, []}, fn line,
      {x, out_lines} ->
        cond do
          t_line(line) ->
            # If next line is V we want to put this field name in it
            t = get_t(line)
            {x+1, [out_lines, line <> "\n"], :prev_line_t, t}
          line == "/V ()" ->
            # Next line should be /T
            {x+1, [out_lines], :skip_v}
          true ->
            {x+1, [out_lines, line <> "\n"]}
        end
      line, {x, out_lines, :skip_v} ->
        if t_line(line) do
          t = get_t(line)

          {x+1, [out_lines,
            "/V (#{t})\n"
            <> "/T (#{t})\n"]}
        else
          raise "unexpected /V without /T on line #{x}"

        end
      line, {x, out_lines, :prev_line_t, t} ->
        if line == "/V ()" do
          {x+1, [out_lines, "/V (#{t})\n"]}
        else
          {x+1, [out_lines, line <> "\n"]}
        end
    end)

    out_lines
  end

  defp t_line(line) do
    String.starts_with?(line, "/T (")
  end
  defp get_t(line) do
    # Gets the value in brackets from a line like
    #  "/T (my thing)"
    String.slice(line, 4..(String.length(line)-2))
  end
end
