# windowlight

The day/night switch on [my website](https://canarikan.com) is a small pixel-art picture of a house on a hill. This script draws the picture at five times of day and writes the frames side by side into a single SVG. The stylesheet embeds that SVG as a data URI and moves it horizontally when the theme changes, so a click on the switch plays the frames in between as a four-step animation.

![The five frames, from noon to night](preview.png)

## Usage

```sh
elixir lights.exs                  # prints the --icon-lights line for style.css
elixir lights.exs preview.png      # writes the image above, each pixel as an 8x8 block
elixir lights.exs preview.png 4    # the same image at 4x
```

Elixir and the Erlang/OTP standard library are the only requirements. There is no Mix project and no Hex package; the PNG preview is encoded directly with `:zlib` and `:erlang.crc32`.

## The frames

The light theme shows frame 0 and the dark theme frame 4, while frames 1 to 3 are visible only during the switch.

| Frame | Time of day | What changes |
|---|---|---|
| 0 | noon | blue sky, the sun high on the left, a white cloud |
| 1 | late afternoon | warmer colours, the sun lower |
| 2 | sunset | the sun sinks behind the hill and the window is lit |
| 3 | dusk | a pale crescent moon and three faint stars |
| 4 | night | a bright moon, eight stars (one with a small cross) and no cloud |

## How the picture is stored

`Lights.Scene` keeps the whole picture as data. Every part of the scene has a list of five colours, one per frame, and the small shapes are written as character grids. The house, for example, looks like this in the source:

```
.......cc..
.....r.cc..
....rrrcc..
...rrrrrc..
..rrrrrrr..
.rrrrrrrrr.
eeeeeeeeeee
.sssssssss.
.wggwwwddw.
.wggwwwddw.
.wwwwwwddw.
```

Here `r` is the roof, `c` the chimney, `e` the eave, `s` the shadow under it, `w` the wall, `g` the window and `d` the door. `Scene.layers/1` builds eight layers of `{x, y, colour}` points for a frame, ordered from the sky to the house, and a later layer covers an earlier one where they overlap.

## SVG output

`Lights.SVG` is written to keep the data URI short. Within each layer it joins neighbouring points of one colour into horizontal runs, merges runs with the same start and width on consecutive rows into rectangles, and writes one `<path>` per colour with relative moves after the first rectangle. Since frame `k` is shifted by `32 * k` before this step, a single path can hold rectangles from several frames. Finally the SVG is URL-encoded; only `#`, `<` and `>` have to be escaped for it to work inside `url("data:image/svg+xml,...")`.

`Lights.PNG` exists only to check the drawing. Any pixel that no layer paints appears in magenta, so a gap between two shapes is easy to see.

## Files

```
lights.exs            entry point and argument handling
lib/lights/scene.ex   palette, shapes and layer order
lib/lights/svg.ex     SVG strip for the stylesheet
lib/lights/png.ex     PNG preview
```

The [blog](https://github.com/rengirengine/blog) repository has the same program as a single file, `lights.exs`, next to the stylesheet it writes into, together with an older Python version, `lights.py`.
