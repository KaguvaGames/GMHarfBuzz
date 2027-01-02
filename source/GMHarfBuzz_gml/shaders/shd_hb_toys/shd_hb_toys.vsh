// Solid letters and small models, with a camera of their own (scr_hb_stage)
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;           // alpha 0: takes the colour of the one who wears it
attribute vec2 in_TextureCoord;
attribute vec4 in_TextureCoord1;    // the twig a leaf hangs on, and its turn in the wind; for a solid letter: how far this layer is from the middle, 0, 0, -1
uniform vec4 u_eye;                 // the camera; 1 = looks straight, without getting smaller (for the shadows)
uniform vec3 u_right;
uniform vec3 u_up;
uniform vec3 u_ahead;
uniform vec4 u_lens;                // across, up, near, far
uniform vec4 u_mirror;              // 1, or -1 for the picture in the floor; time; wind
uniform vec3 u_sun_at;
uniform vec3 u_sun_right;
uniform vec3 u_sun_up;
uniform vec3 u_sun_ahead;
uniform vec3 u_sun_lens;
varying vec3 v_pos;
varying vec3 v_ray;
varying vec3 v_normal;
varying vec3 v_across;              // of a solid letter: which way its lines go
varying vec3 v_along;
varying vec4 v_color;
varying vec2 v_uv;
varying float v_layer;
varying vec3 v_sun;
void main()
{
    vec3 p = in_Position;
    vec3 n = in_Normal;
    v_layer = 0.0;
    if (in_TextureCoord1.w > 0.0)
    {
        // a leaf: it turns about its twig
        float t = u_mirror.y;
        float a = in_TextureCoord1.w * 6.2832;
        float gust = sin(t * 1.3 - in_TextureCoord1.x * 0.45) * 0.5 + 0.5;
        float s = (sin(t * (2.1 + fract(a * 3.7)) + a) * 0.35 + 0.25) * u_mirror.z * (0.3 + gust);
        vec3 o = p - in_TextureCoord1.xyz;
        float c = cos(s);
        float d = sin(s);
        o = vec3(c * o.x - d * o.y, d * o.x + c * o.y, o.z + d * 0.4 * o.y);
        n = vec3(c * n.x - d * n.y, d * n.x + c * n.y, n.z);
        p = in_TextureCoord1.xyz + o + vec3(0.10, 0.02, 0.03) * u_mirror.z * sin(t * 1.3 - in_TextureCoord1.x * 0.45);
    }
    else if (in_TextureCoord1.w < -0.5 && in_TextureCoord1.w > -1.5) v_layer = in_TextureCoord1.x;
    vec3 w = (gm_Matrices[MATRIX_WORLD] * vec4(p, 1.0)).xyz;
    v_normal = (gm_Matrices[MATRIX_WORLD] * vec4(n, 0.0)).xyz;
    v_across = (gm_Matrices[MATRIX_WORLD] * vec4(1.0, 0.0, 0.0, 0.0)).xyz;
    if (in_TextureCoord1.w > -0.5) v_across = p; // where the place is on the model itself
    v_along = (gm_Matrices[MATRIX_WORLD] * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
    v_pos = w;
    v_color = in_Colour;
    v_uv = in_TextureCoord;
    vec3 s3 = w - u_sun_at;
    v_sun = vec3(dot(s3, u_sun_right) * u_sun_lens.x, dot(s3, u_sun_up) * u_sun_lens.y, dot(s3, u_sun_ahead) * u_sun_lens.z);
    w.y *= u_mirror.x;
    vec3 q = w - u_eye.xyz;
    v_ray = q;
    vec3 e = vec3(dot(q, u_right), dot(q, u_up), dot(q, u_ahead));
    if (u_eye.w > 0.5) gl_Position = vec4(e.x * u_lens.x, e.y * u_lens.y, e.z * u_lens.z + 0.5, 1.0);
    else gl_Position = vec4(e.x * u_lens.x, e.y * u_lens.y, (e.z - u_lens.z) * u_lens.w / (u_lens.w - u_lens.z), e.z);
}
