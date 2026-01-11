defmodule Mix.Tasks.Pdf.FillDev do
  @moduledoc "Takes the given PDF and creates a copy with every text form field filled in with it's name

  This is helpful when writing code to fill this form in"
  @shortdoc "Fill PDF with dev values"

  use Mix.Task

  @impl Mix.Task
  def run([from_path, to]), do: run([from_path, to, []])

  def run([from_glob, to | flags]) do
    # Create FDF from PDF
    paths =
      Path.wildcard(IO.inspect(Path.join(File.cwd!(), from_glob)))
      |> IO.inspect()

    if Enum.count(paths) == 1 do
      gen(List.first(paths), to, flags)
    else
      if not File.dir?(to), do: raise("if from is a glob, to must be a directory")

      for path <- paths do
        gen(path, to, flags)
      end
    end
  end

  defp gen(pdf_from, pdf_to, flags) do
    pdf_name = Path.basename(pdf_from, ".pdf")

    pdf_to =
      if File.dir?(pdf_to) do
        Path.join(pdf_to, pdf_name <> "_dev.pdf")
      else
        pdf_to
      end

    fdf =
      Pdftk.generate_fdf(pdf_from)
      |> FDF.Helpers.add_unique_values()

    if Enum.member?(flags, "--write-fdf") do
      fdf_to = Path.join(Path.dirname(pdf_to), "#{pdf_name}.fdf")

      File.open(fdf_to, [:write], fn f ->
        IO.binwrite(f, fdf)
      end)
    end

    Pdftk.fill_form(pdf_from, fdf, pdf_to)
  end
end
