# How text gets to the screen

`GMHarfBuzz_Tools` does all this. It is here for games that draw with a renderer of their own.

## Pictures of letters

Each letter is drawn once as a **signed distance field**: each texel says how far the letter's edge is. The shader finds the edge again at
any size and angle, and can also move it outwards (outlines) or make it soft (shadows).

- 48 texels per em for text up to 64 pixels, 96 up to 128, 192 for all larger text. So a title doesn't cost a page full of huge letters.
- The field reaches a sixth of the size: the most that outlines and blur can have.
- 128 is the edge, 255 a sixth of the size inside, 0 a sixth outside.
- One field uses one colour channel, so four letters share a place on the page.
- Colour emoji are ordinary pictures (colours times alpha) of 40, 80 or 160 texels.

Pages are 1024 pixels wide, 4 MB each, and at most 4: `harfbuzz_atlas_configure`. There is a gap of one texel around each letter, so none
shows at its neighbour's edge. When all are full, the page that was not used for the longest time is emptied, and the texts that need its
letters get them again when they are drawn. If one single text needs more than all pages, some of its letters are missing
(`harfbuzz_preload` gives `HarfbuzzError.AtlasFull`): configure more pages.

## Triangles

`__harfbuzz_mesh_prepare(layout, scale)` returns a version. The same number as before: nothing changed. Then `__harfbuzz_mesh_get(layout)`
returns a number of bytes, and `__harfbuzz_result_read(buffer, offset)` copies them:

| | Type | |
|---|---|---|
| batches | `buffer_s32` | how many |
| each batch | 3 × `buffer_s32` | page (-1 = no texture is needed), first vertex, vertices |
| vertices | 40 bytes each | below |

| Vertex | Type | Format |
|---|---|---|
| x, y | 2 × `buffer_f32` | `vertex_format_add_position_3d`: pixels from the layout's top left |
| letter | `buffer_f32` | (its z) the number of the character, to show a text letter by letter |
| u, v | 2 × `buffer_f32` | `vertex_format_add_texcoord` |
| colour | 4 × `buffer_u8` | `vertex_format_add_color`: red, green, blue, alpha |
| kind | `buffer_f32` | `vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord)`, with the next three. 0 to 3 = a field in red, green, blue or alpha; 4 = filled; 5 = a colour picture; 6 = the shadow of one. Plus 8: times the draw colour |
| range | `buffer_f32` | pixels of the layout from the edge to 255 |
| grow | `buffer_f32` | pixels by which the edge moves outwards |
| blur | `buffer_f32` | pixels |

They are sorted: shadows, outlines, letters. So a shadow never lies on the letter before it. `shd_harfbuzz` is the shader.

## Pages

`__harfbuzz_atlas_next()` returns the bytes of the next change, 0 when there is none: page, x, y, width, height (`buffer_s32` each), then
the texels, red, green, blue, alpha. `__harfbuzz_atlas_lost(page)` makes it send the whole page again.

## What it costs

- A text that stays the same is worked out once and its triangles stay on the graphics card.
- Each text is one draw call, or two to three when its letters lie on several pages, and it breaks GameMaker's batch. Hundreds of separate
  words in one frame: put them into one layout, or draw them on a surface once.
- `harfbuzz_draw_text` keeps texts that were drawn in the last three seconds. A number that changes every frame leaves up to 180 of them.
