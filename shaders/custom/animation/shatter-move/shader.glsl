const float TILE = 64.0;
const float SCATTER = 50.0;
const float CRACK = 4.0;
const float CORNER_RADIUS = 4.0;
const float STAGGER = 0.12;
const float SPREAD = 0.3;
const float KEEP = 0.5;
const float BORDER_WIDTH = 1.0;

// Accent from [colors] (accent_primary) via palette = true; neutral white if absent.
vec3 accent_colour() {
    return umbriel_palette_count > 0 ? umbriel_palette_at(0.0).rgb : vec3(1.0);
}
const float BORDER_OPACITY = 0.6;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7)) + fract(umbriel_random_seed.x) * 97.0) * 43758.5453);
}

float rounded_box(vec2 p, vec2 half_size, float r) {
    vec2 q = abs(p) - (half_size - r);
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float ring_of(vec2 p, vec2 window_px) {
    vec2 rel = abs(p - 0.5 * window_px) / (0.5 * KEEP * window_px);
    return max(rel.x, rel.y);
}

vec2 tile_offset(vec2 cell, vec2 window_px, float p, out float amount) {
    vec2 centre_px = (cell + 0.5) * TILE;
    float ring = ring_of(centre_px, window_px);
    if (ring <= 1.0) {
        amount = 0.0;
        return vec2(0.0);
    }
    float outward = clamp((ring - 1.0) / (1.0 / KEEP - 1.0), 0.0, 1.0);
    float phase = clamp((p - STAGGER * hash(cell + vec2(5.3)) - SPREAD * outward) / (1.0 - STAGGER - SPREAD), 0.0, 1.0);
    amount = sin(3.14159265 * phase);
    vec2 from_centre = centre_px - 0.5 * window_px;
    float dist = max(length(from_centre), 1.0);
    float speed = 0.8 + 0.4 * hash(cell + vec2(1.9));
    return from_centre / dist * SCATTER * amount * speed;
}

vec4 animation(vec2 uv) {
    float p = clamp(umbriel_linear_progress, 0.0, 1.0);
    if (p <= 0.0 || p >= 1.0) return umbriel_sample(uv);

    vec2 px = uv * umbriel_size;
    vec2 home = floor(px / TILE);
    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            vec2 cell = home + vec2(float(i), float(j));
            float amount;
            vec2 off = tile_offset(cell, umbriel_size, p, amount);
            float inset = 0.5 * CRACK * amount;
            vec2 lo = cell * TILE + off + inset;
            vec2 hi = (cell + 1.0) * TILE + off - inset;
            if (all(greaterThanEqual(px, lo)) && all(lessThan(px, hi))) {
                vec4 content = umbriel_sample((px - off) / umbriel_size);
                if (amount <= 0.0) return content;
                float fade = smoothstep(0.0, 0.2, amount);
                vec2 mid = 0.5 * (lo + hi);
                float inside_px = -rounded_box(px - mid, 0.5 * (hi - lo), CORNER_RADIUS * fade);
                float mask = smoothstep(-0.5, 0.5, inside_px);
                float border = (1.0 - smoothstep(BORDER_WIDTH - 0.5, BORDER_WIDTH + 0.5, inside_px))
                    * BORDER_OPACITY * fade;
                content.rgb = mix(content.rgb, accent_colour() * content.a, border);
                return content * mask;
            }
        }
    }
    return vec4(0.0);
}
