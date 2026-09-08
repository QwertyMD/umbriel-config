vec4 animation(vec2 uv) {
    float progress = umbriel_clamped_progress;

    float seed = fract(sin(dot(umbriel_size, vec2(12.9898, 78.233))) * 43758.5453);
    float random_angle = seed * 6.28318530718;

    float cos_a = cos(random_angle);
    float sin_a = sin(random_angle);

    vec2 coords = uv - 0.5;
    vec2 rotated = vec2(
        coords.x * cos_a - coords.y * sin_a,
        coords.x * sin_a + coords.y * cos_a
    );

    float y_pos = rotated.y + 0.5;

    float ribbon_count = 30.0;
    float ribbon_index = floor(y_pos * ribbon_count);

    float is_even = step(mod(ribbon_index, 2.0), 0.5);
    float direction = is_even * -2.0 + 1.0;

    float delay = ribbon_index / ribbon_count * 0.5;

    float t = umbriel_direction > 0.0 ? progress : 1.0 - progress;
    float ribbon_progress = clamp((t - delay) / (1.0 - delay), 0.0, 1.0);

    float slide = (1.0 - ribbon_progress) * direction * 2.0;
    if (umbriel_direction < 0.0) {
        slide = ribbon_progress * direction * 2.0;
    }
    rotated.x += slide;

    coords = vec2(
         rotated.x * cos_a + rotated.y * sin_a,
        -rotated.x * sin_a + rotated.y * cos_a
    );
    coords += 0.5;

    if (coords.x < 0.0 || coords.x > 1.0 ||
        coords.y < 0.0 || coords.y > 1.0) {
        return vec4(0.0);
    }

    return umbriel_sample(coords);
}
