defmodule Lights.PNG do
  alias Lights.Scene

  @w Scene.width()
  @h Scene.height()
  @n Scene.frame_count()

  # PNG preview, encoded directly so that no image library is needed.
  @doc """
  Writes all frames side by side to a PNG at `path`.

  Every pixel of the drawing becomes a `scale` x `scale` block, and the frames
  are separated by a grey gap of a quarter of that size (at least one pixel).
  The image is only meant for checking the drawing; the blog uses the SVG.
  """
  def preview(path, scale) do
    gap = max(div(scale, 4), 1)
    frames = for k <- 0..(@n - 1), do: Scene.flat(k)
    grey = :binary.copy(<<0x88, 0x88, 0x88>>, gap)

    rows =
      Enum.flat_map(0..(@h - 1), fn y ->
        row =
          frames
          |> Enum.map(fn image ->
            for x <- 0..(@w - 1), into: <<>>, do: :binary.copy(rgb(image[{x, y}]), scale)
          end)
          |> Enum.intersperse(grey)
          |> IO.iodata_to_binary()

        List.duplicate(row, scale)
      end)

    File.write!(path, png((@w * scale + gap) * @n - gap, @h * scale, rows))
  end

  # A pixel that no layer paints is drawn in magenta, which makes holes in the
  # scene obvious. For "#rgb", each hex digit d becomes the byte d * 17, so f
  # gives 255.
  defp rgb(nil), do: rgb("#f0f")
  defp rgb("#" <> hex) do
    for <<digit <- hex>>, into: <<>>, do: <<String.to_integer(<<digit>>, 16) * 17>>
  end

  # Smallest valid PNG for this purpose: 8-bit RGB without interlacing, every
  # scanline prefixed with filter type 0, all pixel data in one IDAT chunk.
  defp png(width, height, rows) do
    pixels = for row <- rows, into: <<>>, do: <<0, row::binary>>

    [
      <<0x89, "PNG\r\n", 0x1A, "\n">>,
      chunk("IHDR", <<width::32, height::32, 8, 2, 0, 0, 0>>),
      chunk("IDAT", :zlib.compress(pixels)),
      chunk("IEND", <<>>)
    ]
  end

  # The CRC covers the chunk type and data, not the length field.
  defp chunk(type, data) do
    [<<byte_size(data)::32>>, type, data, <<:erlang.crc32([type, data])::32>>]
  end
end
