// A street in the rain at night, lit by its signs. GMHarfBuzz makes the letters (gm_BaseTexture); all else is made here
precision highp float;
varying vec3 v_world;
varying vec3 v_normal;
varying vec2 v_uv;
varying vec4 v_clip;
uniform vec4 u_kind;       // 0 walls, 1 road, 2 signs, 3 sky; time; which way up the target is; how bright this sign is
uniform vec3 u_eye;
uniform vec4 u_light[8];   // the nearest signs: place, how bright
uniform vec3 u_colour[8];
uniform vec3 u_neon;       // this sign's colour
uniform sampler2D u_mirror;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p)
{
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
const vec3 FOG = vec3(0.040, 0.034, 0.082);
void main()
{
    vec3 p = v_world, n = normalize(v_normal), to = normalize(u_eye - p), c = vec3(0.0);
    float far = length(u_eye - p), fog = 1.0 - exp(-far * 0.016);
    if (u_kind.x > 2.5) { gl_FragColor = vec4(FOG + vec3(0.03, 0.02, 0.05) * noise(p.xz * 0.02 + u_kind.y * 0.02), 1.0); return; }
    if (u_kind.x > 1.5)
    {
        vec4 t = texture2D(gm_BaseTexture, v_uv);
        // r: letters, g: the frame, b: the panel. Tubes are white inside and coloured at the edge
        float tube = max(t.r, t.g * 0.8);
        c = vec3(0.012, 0.013, 0.02) * t.b + u_neon * 0.11 * u_kind.w * t.b;
        c += (u_neon * 1.15 + vec3(0.55) * smoothstep(0.6, 1.0, t.r)) * tube * u_kind.w;
        gl_FragColor = vec4(mix(c, FOG, fog * 0.55), max(t.b * 0.93, tube));
        return;
    }
    vec3 base;
    float shine = 24.0, gloss = 0.25, wet = 0.0;
    if (u_kind.x < 0.5)
    {
        vec2 q = abs(n.x) > 0.5 ? vec2(p.y, p.z) : vec2(p.x + 40.0, p.z);
        float g = noise(q * 0.8) * 0.6 + noise(q * 4.0) * 0.4, side = p.x > 0.0 ? 7.0 : 0.0;
        base = mix(vec3(0.10, 0.105, 0.125), vec3(0.17, 0.155, 0.16), g);
        vec2 cell = q / vec2(1.7, 2.1), id = floor(cell), at = fract(cell);
        float pane = step(0.18, at.x) * step(at.x, 0.82) * step(0.22, at.y) * step(at.y, 0.82) * step(2.0, id.y), rnd = hash(id + side);
        base = mix(base, vec3(0.03, 0.035, 0.05), pane);
        gloss = mix(gloss, 0.8, pane);
        // a few windows have light
        float on = step(0.70, rnd) * pane, bars = 0.75 + 0.25 * step(0.5, fract(at.x * 3.0));
        c += on * bars * mix(vec3(0.55, 0.34, 0.14), vec3(0.20, 0.34, 0.50), step(0.92, rnd)) * (0.6 + 0.8 * hash(id * 3.1)) * (0.6 + 0.4 * noise(q * 3.0));
        base *= 0.6 + 0.4 * smoothstep(0.0, 0.08, abs(fract(q.y / 2.1) - 0.02));
    }
    else
    {
        float g = noise(p.xy * 2.0) * 0.5 + noise(p.xy * 9.0) * 0.5;
        base = mix(vec3(0.045, 0.048, 0.06), vec3(0.085, 0.088, 0.10), g);
        base += vec3(0.10) * step(abs(p.x), 0.07) * step(0.5, fract(p.y / 4.0));
        base = mix(base, vec3(0.13, 0.13, 0.14) * (0.6 + 0.4 * step(0.03, fract(p.y / 1.2))), step(4.4, abs(p.x)));
        wet = smoothstep(0.30, 0.60, noise(p.xy * vec2(0.45, 0.22) + 3.0) * 0.7 + g * 0.3);
        // rings of the rain
        vec2 cell = p.xy * 1.6, id = floor(cell);
        float t = fract(u_kind.y * 1.3 + hash(id)), r = length(fract(cell) - 0.5 - (vec2(hash(id + 4.0), hash(id + 8.0)) - 0.5) * 0.4);
        float ring = sin((r - t * 0.45) * 60.0) * exp(-abs(r - t * 0.45) * 26.0) * (1.0 - t) * wet;
        n = normalize(vec3((noise(p.xy * 5.0) - 0.5) * 0.10 + ring * 0.25, (noise(p.xy * 5.0 + 7.0) - 0.5) * 0.10 + ring * 0.25, 1.0));
        shine = 60.0;
        gloss = 0.5 + wet;
    }
    c += base * vec3(0.30, 0.34, 0.58);
    for (int i = 0; i < 8; i++)
    {
        vec3 l = u_light[i].xyz - p;
        float d2 = dot(l, l), s = u_light[i].w / (1.0 + d2 * 0.075);
        l /= sqrt(d2);
        c += u_colour[i] * s * (base * (max(dot(n, l), 0.0) + 0.12) * 7.0 + pow(max(dot(n, normalize(l + to)), 0.0), shine) * gloss * 0.7);
    }
    if (u_kind.x > 0.5)
    {
        vec2 at = vec2(0.5 + 0.5 * v_clip.x / v_clip.w, 0.5 - 0.5 * u_kind.z * v_clip.y / v_clip.w) + n.xy * vec2(0.10, 0.22) * (1.4 - wet);
        vec3 m = vec3(0.0);
        for (int i = -3; i <= 3; i++) m += texture2D(u_mirror, at + vec2(0.0, float(i) * 0.006 * (1.4 - wet))).rgb / 7.0;
        c = mix(c, m * 1.35, (0.30 + 0.70 * pow(1.0 - max(to.z, 0.0), 2.0)) * (0.40 + 0.58 * wet));
    }
    gl_FragColor = vec4(mix(c, FOG, fog), 1.0);
}
