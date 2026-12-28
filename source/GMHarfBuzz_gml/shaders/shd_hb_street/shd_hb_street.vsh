attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec2 in_TextureCoord;
varying vec3 v_world;
varying vec3 v_normal;
varying vec2 v_uv;
varying vec4 v_clip;
void main()
{
    v_world = in_Position;
    v_normal = in_Normal;
    v_uv = in_TextureCoord;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0);
    v_clip = gl_Position;
}
