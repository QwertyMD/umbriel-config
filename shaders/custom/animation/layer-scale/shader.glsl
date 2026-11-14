const float START_SCALE = 0.9;

vec4 animation(vec2 uv) {
    float t = clamp(umbriel_clamped_progress, 0.0, 1.0);
    float reveal = umbriel_direction > 0.0 ? t : 1.0 - t;

    if (reveal <= 0.0) return vec4(0.0);
    if (reveal >= 1.0) return umbriel_sample(uv);

    float scale = mix(START_SCALE, 1.0, reveal);
    vec2 centre = vec2(0.5);
    vec2 src = centre + (uv - centre) / scale;

    return umbriel_sample(src) * reveal;
}
