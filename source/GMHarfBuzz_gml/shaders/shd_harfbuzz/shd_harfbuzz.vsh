// GMHarfBuzz: places letters. docs/DRAWING.md describes the vertices
attribute vec3 in_Position;      // x, y, and the number of the character, for texts that write themselves
attribute vec2 in_TextureCoord;
attribute vec4 in_Colour;
attribute vec4 in_TextureCoord1; // kind, how far distances reach, growth, blur (pixels of the text)

uniform vec4 u_hb_tint;          // the draw colour and alpha
uniform float u_hb_letters;      // characters from this one on are hidden

varying vec2 v_uv;
varying vec4 v_color;
varying vec4 v_layer;            // which of the four channels has the letter
varying vec4 v_edge;             // reach, growth, blur, and 0 = letter, 1 = solid, 2 = picture, 3 = a picture's shadow

void main()
{
    float kind = in_TextureCoord1.x, tinted = step(7.5, kind);
    kind -= tinted * 8.0;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position.xy, 0.0, 1.0);
    if (in_Position.z >= u_hb_letters) gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
    v_uv = in_TextureCoord;
    v_color = in_Colour * vec4(mix(vec3(1.0), u_hb_tint.rgb, tinted), u_hb_tint.a);
    v_layer = vec4(step(abs(kind), 0.5), step(abs(kind - 1.0), 0.5), step(abs(kind - 2.0), 0.5), step(abs(kind - 3.0), 0.5));
    v_edge = vec4(in_TextureCoord1.yzw, max(0.0, kind - 3.0));
}
