// Solid letters and small models in the light. gm_BaseTexture: red = how near a letter's edge is, green = the letter; or a picture in colours
precision highp float;
varying vec3 v_pos;
varying vec3 v_ray;
varying vec3 v_normal;
varying vec3 v_across;
varying vec3 v_along;
varying vec4 v_color;
varying vec2 v_uv;
varying float v_layer;
varying vec3 v_sun;
uniform sampler2D u_map;            // the shadows
uniform vec4 u_job;                 // 0 model, 1 solid letter, 2 solid picture, 3 studio, 4 sky of the planet, 5 speech bubble, 6 leaf, 7 planet, 8 evening sky, 9 hill; time; 1 = depth for the shadows; size of a shadow point
uniform vec4 u_tint;                // the colour it wears, how much it glows
uniform vec4 u_cell;                // the letter's place on the texture
uniform vec4 u_sun;                 // where the sun is, how strong
uniform vec4 u_sun_color;           // and how much it shines through leaves
uniform vec4 u_low;                 // light from below, and how glossy things are
uniform vec4 u_high;                // light from above
uniform vec4 u_far;                 // the colour far away, and how thick the air is
uniform vec4 u_more;                // studio: its second colour; bubble: width, height, corner, where its tail is

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float depth(vec2 u) { vec4 c = texture2D(u_map, u); return dot(c.rgb, vec3(1.0, 1.0 / 255.0, 1.0 / 65025.0)); }
float shadow(float back) {
    vec2 u = vec2(v_sun.x, -v_sun.y) * 0.5 + 0.5;
    float z = v_sun.z + 0.5 - back;
    float sum = 0.0;
    for (int i = 0; i < 16; i++) {
        float k = float(i);
        float y = floor(k / 4.0);
        vec2 e = vec2(k - y * 4.0, y) - 1.5;
        sum += step(z, depth(u + e * u_job.w * 1.1));
    }
    sum /= 16.0;
    vec2 a = abs(v_sun.xy);
    return mix(sum, 1.0, smoothstep(0.90, 0.99, max(a.x, a.y)));
}
vec3 light(vec3 col, vec3 n, float gloss, float through) {
    if (u_job.z > 0.5) return col; // only the shadows are drawn
    vec3 to = -normalize(v_ray);
    float d = dot(n, u_sun.xyz);
    float sh = shadow(0.0020);
    float sun = max(d, 0.0) + through * max(-d, 0.0);
    vec3 c = col * (u_sun_color.rgb * sun * sh * u_sun.w + mix(u_low.rgb, u_high.rgb, n.y * 0.5 + 0.5));
    vec3 h = normalize(u_sun.xyz + to);
    float f = pow(1.0 - max(dot(n, to), 0.0), 4.0);
    c += u_sun_color.rgb * (pow(max(dot(n, h), 0.0), 70.0) * 0.9 * sh + pow(max(dot(n, h), 0.0), 9.0) * 0.07) * gloss;
    c += mix(u_low.rgb, u_high.rgb, clamp(reflect(-to, n).y * 2.0 + 0.5, 0.0, 1.0)) * (0.03 + 0.6 * f) * gloss;
    return c;
}
vec3 evening(vec3 d) {
    float y = d.y;
    vec3 c = mix(vec3(1.00, 0.50, 0.20), vec3(0.52, 0.20, 0.34), smoothstep(-0.02, 0.24, y));
    c = mix(c, vec3(0.10, 0.10, 0.30), smoothstep(0.16, 0.75, y));
    float s = max(dot(d, u_sun.xyz), 0.0);
    c += vec3(1.0, 0.62, 0.25) * (smoothstep(0.9984, 0.9988, s) * 2.2 + 0.55 * pow(s, 40.0) + 0.25 * pow(s, 6.0));
    float cl = noise(vec2(d.x * 3.0, y * 16.0) + 3.0) * 0.6 + noise(vec2(d.x * 9.0, y * 40.0)) * 0.4;
    c = mix(c, vec3(1.15, 0.52, 0.36), smoothstep(0.55, 0.85, cl) * smoothstep(0.02, 0.10, y) * smoothstep(0.60, 0.20, y) * 0.6);
    return c;
}
void main()
{
    vec3 col = mix(v_color.rgb * u_tint.rgb, v_color.rgb, v_color.a);
    col *= col;
    vec3 n = normalize(v_normal);
    vec3 c = vec3(0.0);
    float a = 1.0;
    if (u_job.x < 0.5) {
        c = light(col, n, u_low.a, 0.0) + col * u_tint.a;
    }
    else if (u_job.x < 1.5 || (u_job.x > 5.5 && u_job.x < 6.5)) {
        // a layer of a solid letter: the outer layers are smaller, so the edge is round
        float e = abs(v_layer);
        float need = mix(0.20, 0.50, e * e * e);
        vec2 uv = u_cell.xy + v_uv * u_cell.zw;
        vec2 s = u_cell.zw * vec2(0.004, 0.008);
        if (u_job.x > 5.5) { uv = v_uv; s = vec2(1.0 / 512.0); need = 0.30; }
        float r = texture2D(gm_BaseTexture, uv).r;
        if (r < need) discard;
        float gx = texture2D(gm_BaseTexture, uv + vec2(s.x, 0.0)).r - texture2D(gm_BaseTexture, uv - vec2(s.x, 0.0)).r;
        float gy = texture2D(gm_BaseTexture, uv + vec2(0.0, s.y)).r - texture2D(gm_BaseTexture, uv - vec2(0.0, s.y)).r;
        if (u_job.x < 1.5) {
            vec3 front = normalize(cross(v_across, v_along));
            float side = (1.0 - smoothstep(0.5, 0.95, r)) * (1.0 - 0.45 * e * e);
            n = normalize((-normalize(v_across) * gx + normalize(v_along) * gy) / (length(vec2(gx, gy)) + 0.02) * side * 1.6 + front * mix(0.05, 0.25 + e * e * 1.1 * (1.0 - side * 0.5), step(0.0, v_layer * dot(front, -v_ray))));
            col = u_tint.rgb * u_tint.rgb;
            col *= 0.90 + 0.10 * e;
            c = light(col, n, u_low.a, 0.0) + col * u_tint.a;
        }
        else {
            if (dot(n, v_ray) > 0.0) n = -n;
            c = light(col, n, 0.25, 1.15) + col * u_tint.a;
        }
    }
    else if (u_job.x < 2.5) {
        vec4 t = texture2D(gm_BaseTexture, u_cell.xy + v_uv * u_cell.zw);
        if (t.a < 0.5) discard;
        col = t.rgb / t.a;
        col *= col;
        if (abs(v_layer) < 0.95) col *= 0.55;
        c = light(col, n * sign(v_layer + 0.001), u_low.a * 0.6, 0.0) + col * u_tint.a;
    }
    else if (u_job.x < 3.5) {
        // a studio of paper: the floor goes up into the wall without an edge
        float y = clamp((v_pos.y + 0.2) / 9.0, 0.0, 1.0);
        float mid = exp(-dot(v_pos.xz - vec2(0.0, 1.0), v_pos.xz - vec2(0.0, 1.0)) * 0.010);
        vec3 base = mix(u_tint.rgb, u_more.rgb, y);
        base *= base;
        float sh = mix(shadow(0.0012), 1.0, step(0.01, v_pos.y));
        float touch = mix(0.50, 1.0, sh);
        c = base * (0.95 + 0.75 * mid) * mix(vec3(touch), vec3(1.0), 0.15);
        float e = 1.0 - max(-normalize(v_ray).y, 0.0);
        a = v_pos.y < 0.01 ? mix(0.94, 0.70, e * e) : 1.0;
        a = mix(a, 1.0, smoothstep(5.0, 11.0, length(v_pos.xz)));
    }
    else if (u_job.x < 4.5) {
        vec3 d = normalize(v_ray);
        c = mix(vec3(1.00, 0.42, 0.30), vec3(0.13, 0.17, 0.56), smoothstep(-0.34, 0.26, d.y));
        c = mix(c, vec3(0.035, 0.05, 0.20), smoothstep(0.10, 0.75, d.y));
        vec2 g = d.xy * 46.0;
        vec2 id = floor(g);
        float h = hash(id);
        vec2 at = fract(g) - 0.5 - (vec2(hash(id + 3.0), hash(id + 7.0)) - 0.5) * 0.6;
        c += vec3(1.0, 0.95, 0.85) * step(0.80, h) * exp(-dot(at, at) * 260.0) * (0.5 + 0.5 * sin(u_job.y * 2.0 + h * 90.0)) * smoothstep(-0.05, 0.25, d.y) * 1.4;
    }
    else if (u_job.x < 5.5) {
        // a speech bubble: v_uv goes from -1 to 1
        vec2 half_size = u_more.xy;
        vec2 p = (v_uv * vec2(1.0, 1.0)) * (half_size + 0.35);
        vec2 q = abs(p) - half_size + u_more.z;
        float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - u_more.z;
        // its tail
        vec2 t = p - vec2(u_more.w, -half_size.y);
        float tail = max(abs(t.x + t.y * 0.35) - 0.16 * clamp((t.y + 0.34) / 0.34, 0.0, 1.0), max(t.y - 0.1, -t.y - 0.34));
        d = min(d, tail);
        float soft = 0.012;
        a = smoothstep(soft, -soft, d);
        vec2 uv = vec2(p.x / half_size.x, -p.y / half_size.y) * 0.5 + 0.5;
        vec3 ink = texture2D(gm_BaseTexture, u_cell.xy + clamp(uv, 0.0, 1.0) * u_cell.zw).rgb;
        if (max(abs(p.x) - half_size.x, abs(p.y) - half_size.y) > -0.02) ink = vec3(1.0);
        float rim = smoothstep(-0.045, -0.032, d);
        ink = mix(ink, u_tint.rgb, rim);
        gl_FragColor = vec4(ink, a * u_tint.a);
        return;
    }
    else if (u_job.x < 7.5) {
        vec3 o = normalize(v_across);
        float g = noise(o.xy * 9.0 + o.z * 5.0) * 0.6 + noise(o.zy * 27.0 + o.x * 11.0) * 0.4;
        col = mix(vec3(0.10, 0.36, 0.14), vec3(0.30, 0.56, 0.16), g);
        float path = abs(o.z - 0.02 * sin(atan(o.y, o.x) * 9.0));
        col = mix(vec3(0.66, 0.46, 0.26) * (0.85 + 0.3 * g), col, smoothstep(0.085, 0.105, path + g * 0.02));
        float sea = noise(o.xz * 3.1 + 7.0) * 0.45 + noise(o.yz * 4.0 + 2.0) * 0.45;
        sea *= smoothstep(0.16, 0.30, abs(o.z));
        col = mix(col, vec3(0.80, 0.68, 0.42), smoothstep(0.46, 0.48, sea));
        float wet = smoothstep(0.49, 0.50, sea);
        col = mix(col, vec3(0.05, 0.28, 0.48), wet);
        c = light(col, n, wet * 0.8, 0.0);
    }
    else if (u_job.x < 8.5) {
        c = evening(normalize(v_ray));
    }
    else {
        float g = noise(v_pos.xz * 1.1) * 0.55 + noise(v_pos.xz * 4.0) * 0.30 + noise(v_pos.xz * vec2(23.0, 15.0)) * 0.15 * smoothstep(16.0, 4.0, length(v_ray));
        col = mix(vec3(0.10, 0.13, 0.03), vec3(0.34, 0.27, 0.06), g);
        c = light(col, normalize(n + vec3(g - 0.5, 0.0, noise(v_pos.zx * 9.0) - 0.5) * 0.5), 0.05, 0.0);
    }
    if (u_job.z > 0.5) {
        float z = clamp(v_sun.z + 0.5, 0.0, 0.9999);
        vec3 e = fract(z * vec3(1.0, 255.0, 65025.0));
        gl_FragColor = vec4(e - vec3(e.yz, 0.0) * vec3(1.0 / 255.0, 1.0 / 255.0, 0.0), 1.0);
        return;
    }
    if (u_far.a > 0.0 && (u_job.x < 7.5 || u_job.x > 8.5)) {
        float far = length(v_ray);
        c = mix(evening(normalize(v_ray) + vec3(0.0, 0.03, 0.0)), c, exp(-far * far * u_far.a));
    }
    c = c / (1.0 + max(max(c.r, c.g), c.b) * 0.28);
    gl_FragColor = vec4(pow(max(c, 0.0), vec3(0.48)), a);
}
