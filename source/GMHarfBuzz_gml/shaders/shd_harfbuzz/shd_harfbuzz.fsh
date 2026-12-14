// GMHarfBuzz: letters from distance fields, sharp at any size
#ifdef GL_FRAGMENT_PRECISION_HIGH
precision highp float;
#endif
varying vec2 v_uv;
varying vec4 v_color;
varying vec4 v_layer;
varying vec4 v_edge;

uniform float u_hb_scale;        // pixels on the screen for one pixel of the text

void main()
{
    vec4 texel = texture2D(gm_BaseTexture, v_uv);
    // 128 = on the edge, 255 = as far inside as the field reaches
    float inside = (dot(texel, v_layer) * 255.0 - 128.0) / 127.0 * v_edge.x + v_edge.y;
    float cover = clamp(inside * u_hb_scale / max(1.0, v_edge.z * u_hb_scale) + 0.5, 0.0, 1.0);
    vec3 color = v_color.rgb;
    if (v_edge.w > 0.5) cover = 1.0;
    if (v_edge.w > 1.5) cover = texel.a;
    if (v_edge.w > 1.5 && v_edge.w < 2.5) color *= texel.rgb / max(texel.a, 0.004); // the pictures of emoji are multiplied by their alpha
    gl_FragColor = vec4(color, v_color.a * cover);
}
