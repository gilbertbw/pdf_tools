defmodule FDF.Document do
  @header <<"%FDF-1.2\n">>

  # I have not figured out what this means. Just copied working header additional
  @header_additional <<0x25, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF,
                       0xBD, 0x0A, "1 0 obj \n">>
  @field_start "<<\n"
  @field_end ">>\n"

  defp trailer_dictionary(c) do
    # The last line of the file contains only
    # the end-of-file marker, %%EOF . This marker is preceded by the FDF trailer dictio-
    # nary, consisting of the keyword trailer followed by a series of one or more key-
    # value pairs enclosed in double angle brackets (<<…>>). The only required key is
    # Root, whose value is an indirect reference to the file’s catalog dictionary (see Table
    # 8.87). The trailer may optionally contain additional entries for objects that are
    # referenced from within the catalog.

    # `c` is the object number of the file’s catalog dictionary.
    "trailer\n" <>
      @field_start <>
      " /Root #{c} 0 R\n" <>
      @field_end <>
      <<"%%EOF\n">>
  end

  # F - File specification, not implemented
  # ID - array, not implemented

  # Fields array - implemented.
  # Status - string, not implemented

  # Pages - array, not implemented
  # Encoding - name, not implemented
  # Annots - array, not implemented
  # Differences - stream, not implemented
  # Target - string, not implemented
  # EmdeddedFDFs - array, not implemented
  # Javascript - dictionary, not implemented

  def output(data) do
    catalog =
      data
      |> FDF.Encoder.encode()
      |> print_fields()
      |> IO.inspect()
      |> print_fdf()
      |> print_catalog()

    @header <>
      @header_additional <>
      catalog <>
      trailer_dictionary(1)
  end

  defp print_catalog(fdf) do
    @field_start <>
      "/FDF\n" <>
      fdf <>
      @field_end
  end

  defp print_fdf(fields) do
    @field_start <>
      "/Fields [\n" <>
      fields <>
      "]" <> @field_end
  end

  defp print_fields(entries) do
    for {k, v} <- IO.inspect(entries) do
      IO.inspect(print_field(k, v))
    end
    |> Enum.join()
  end

  defp print_field(k, nil) do
    print_field(k, "")
  end

  defp print_field(k, v) when is_binary(v) do
    @field_start <>
      "/V (#{v})\n" <>
      "/T (#{k})\n" <>
      @field_end
  end

  defp print_field(k, :unset) do
    @field_start <>
      "/V /\n" <>
      "/T (#{k})\n" <>
      @field_end
  end

  defp print_field(k, true) do
    @field_start <>
      "/V /Yes\n" <>
      "/T (#{k})\n" <>
      @field_end
  end

  defp print_field(k, false) do
    @field_start <>
      "/V /No\n" <>
      "/T (#{k})\n" <>
      @field_end
  end

  defp print_field(k, v) when is_list(v) do
    @field_start <>
      "/Kids [\n" <>
      print_fields(v) <>
      "]\n" <>
      "/T (#{k})\n" <>
      @field_end
  end

  defp strip_comment_line("%" <> data) do
    strip_rest_of_comment_line(data)
  end

  defp strip_rest_of_comment_line("\n" <> data), do: data
  defp strip_rest_of_comment_line(<<_>> <> data), do: strip_rest_of_comment_line(data)

  defp strip_header(data) do
    # "<<\n" <>
    # "/FDF \n" <>
    # "<<\n" <>
    # "/Fields [\n" <>
    @header <> rest = data
    rest = strip_comment_line(rest)
    "1 0 obj \n" <> rest = rest
    IO.inspect(rest)
  end


  def parse(binary) do
    data =
      binary
      |> strip_header()
      |> to_charlist()

    case data |> :fdf_lexer.string() do
      {:error, error_info, line_number} ->
        # TODO: add correction for line number
        {:error, error_info, line_number + 3}

      {:ok, tokens, _} ->
        IO.inspect(tokens)
        {:ok, list} = :fdf_parser.parse(tokens)
        IO.inspect(list)
        list
    end
  end
end
