defmodule Pdftk do
  @moduledoc """
  Functions to interact with pdftk
  """

  def generate_fdf(pdf_path) do
    {fdf, 0} = System.cmd("pdftk", [pdf_path, "generate_fdf", "output", "-"])
    fdf
  end

  @doc """
  Fills a PDF with the given FDF data
  """
  def fill_form(pdf_path, fdf, to_path) do
    pdftk = System.find_executable("pdftk")

    port =
      Port.open({:spawn_executable, pdftk}, args: [pdf_path, "fill_form", "-", "output", to_path])

    Port.command(port, fdf)
    Port.close(port)
  end

  def fill_form(pdf_path, fdf) do
    %Porcelain.Result{status: 0, out: pdf} =
      Porcelain.exec("pdftk", [pdf_path, "fill_form", "-", "output", "-"], in: fdf, out: :iodata)

    pdf
  end
end
