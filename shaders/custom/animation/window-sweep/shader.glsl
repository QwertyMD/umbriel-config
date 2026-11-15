const float MARGIN = 0.04;
const float WAVE_HEIGHT = 0.06;
const float WAVE_COUNT = 7.0;
const float WAVE_RAMP = 0.3;
const float WAVE_SPEED = 0.5;
const float PIECE_SPEED = 0.75;
const float PIECE = 32.0;
const float BAND = 0.12;
const float FLY = 0.2;
const float BREAK_CHANCE = 0.75;
const float CORNER_RADIUS = 4.0;
const float BORDER_WIDTH = 1.0;
const float BORDER_OPACITY = 0.6;
const float GLOW_WIDTH = 1.5;
const float GLOW_STRENGTH = 0.5;

// Accent from [colors] (accent_primary) via palette = true; neutral white if absent.
vec3 accent_colour() {
    return umbriel_palette_count > 0 ? umbriel_palette_at(0.0).rgb : vec3(1.0);
}

float rounded_box(vec2 p, vec2 half_size, float r) {
    vec2 q = abs(p) - (half_size - r);
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7)) + fract(umbriel_random_seed.x) * 97.0) * 43758.5453);
}

float corner_distance() {
    return length(umbriel_size * 0.5) / umbriel_size.x;
}

float base_front(float reveal) {
    return mix(-MARGIN, corner_distance() + MARGIN, reveal);
}

float block_front(vec2 rel, float base, float ramp, float reveal, float env) {
    vec2 safe = length(rel) > 0.0 ? rel : vec2(1.0, 0.0);
    float theta = atan(safe.y, safe.x);
    float wave = sin(theta * WAVE_COUNT + reveal * 12.0 * WAVE_SPEED) * WAVE_HEIGHT * env * ramp;
    return base + wave;
}

vec4 animation(vec2 uv) {
    float t = clamp(umbriel_clamped_progress, 0.0, 1.0);
    float reveal = umbriel_direction > 0.0 ? t : 1.0 - t;
    if (reveal >= 1.0) return umbriel_sample(uv);
    if (reveal <= 0.0) return vec4(0.0);

    float env = 4.0 * reveal * (1.0 - reveal);
    float base = base_front(reveal);
    float ramp = smoothstep(0.0, WAVE_RAMP, base);
    float width = umbriel_size.x;
    vec2 centre = umbriel_size * 0.5;
    float fly_max = FLY * PIECE_SPEED * env;
    float fly_blocks_max = fly_max * width / PIECE;

    vec2 pos = uv * umbriel_size;
    vec2 cell = floor(pos / PIECE);
    vec2 cell_centre = (cell + 0.5) * PIECE;
    vec2 cell_rel = cell_centre - centre;

    vec2 rel = pos - centre;
    float s = length(rel) / width;
    float edge = block_front(rel, base, ramp, reveal, env);

    bool inside = s <= edge;
    vec4 whole = inside ? umbriel_sample(uv) : vec4(0.0);

    vec4 piece = vec4(0.0);
    float reach = base + WAVE_HEIGHT * env + fly_max + BAND;
    if (!inside && s < reach) {
        vec2 outward = length(cell_rel) > 0.0 ? cell_rel / length(cell_rel) : vec2(0.0, 1.0);
        for (int k = 0; k < 24; k++) {
            float dist_blocks = float(k) * 0.5;
            if (dist_blocks > fly_blocks_max + 1.0) break;
            vec2 cand = floor((cell_centre - outward * dist_blocks * PIECE) / PIECE);
            vec2 cand_centre = (cand + 0.5) * PIECE;
            vec2 cand_rel = cand_centre - centre;
            float cand_s = length(cand_rel) / width;
            float cand_edge = block_front(cand_rel, base, ramp, reveal, env);
            if (cand_s < cand_edge - BAND || cand_s > cand_edge) continue;
            if (hash(cand) < 1.0 - BREAK_CHANCE) continue;
            float fly = fly_max * hash(cand + vec2(3.7));
            vec2 cand_dir = length(cand_rel) > 0.0 ? cand_rel / length(cand_rel) : vec2(0.0, 1.0);
            vec2 shift = floor(cand_dir * fly * width / PIECE + 0.5);
            if (any(notEqual(cand + shift, cell))) continue;
            vec2 source = pos - shift * PIECE;
            vec2 local_px = (fract(pos / PIECE) - 0.5) * PIECE;
            float inside_px = -rounded_box(local_px, vec2(0.5 * PIECE), CORNER_RADIUS);
            float mask = smoothstep(-0.5, 0.5, inside_px);
            float border = (1.0 - smoothstep(BORDER_WIDTH - 0.5, BORDER_WIDTH + 0.5, inside_px)) * BORDER_OPACITY;
            vec4 shard = umbriel_sample(source / umbriel_size);
            piece = (vec4(accent_colour() * border, border) + shard * (1.0 - border)) * mask;
            break;
        }
    }

    float d = (s - edge) * width / GLOW_WIDTH;
    vec4 glow = vec4(0.0);
    if (abs(d) < 3.0) {
        float falloff = exp(-d * d);
        float core = falloff * falloff * falloff * falloff;
        float glow_alpha = GLOW_STRENGTH * falloff * env;
        glow = vec4(mix(accent_colour(), vec3(1.0), core) * glow_alpha, glow_alpha);
    }
    vec4 content = whole + piece;
    return glow + content * (1.0 - glow.a);
}

