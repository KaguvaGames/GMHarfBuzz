// Copies texels as they are, for HTML5: there the built-in shader leaves out those with an alpha of 0
attribute vec3 in_Position;
attribute vec2 in_TextureCoord;
varying vec2 v_uv;

void main()
{
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0);
    v_uv = in_TextureCoord;
}
