const float SATURATION = 1.5;
const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

vec4 screen(vec2 uv) {
    vec4 source = umbriel_sample(uv);
    if (source.a <= 0.0) return source;

    vec3 colour = source.rgb / source.a;
    float grey = dot(colour, LUMA);
    colour = mix(vec3(grey), colour, SATURATION);
    colour = clamp(colour, 0.0, 1.0);

    return vec4(colour * source.a, source.a);
}
