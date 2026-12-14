varying vec2 v_uv;

void main()
{
    gl_FragColor = texture2D(gm_BaseTexture, v_uv);
}
