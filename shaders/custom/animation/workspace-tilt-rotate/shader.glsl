uniform vec2 umbriel_workspace_axis;

const float CAMERA_DISTANCE = 1.8;
const vec4 GAP_COLOUR = vec4(0.0, 0.0, 0.0, 1.0);
const float HALF_PI = 1.5707963;

float workspace_sign() {
    return umbriel_workspace_axis.x + umbriel_workspace_axis.y < 0.0 ? -1.0 : 1.0;
}

bool cube_face(vec2 uv, float s, float c, bool vertical, out vec2 src, out float depth) {
    float along = vertical ? umbriel_size.y : umbriel_size.x;
    float across = vertical ? umbriel_size.x : umbriel_size.y;
    float h = 0.5 * along;
    float d = CAMERA_DISTANCE * along;
    float e = h + d;

    float x = ((vertical ? uv.y : uv.x) - 0.5) * along;
    float y = ((vertical ? uv.x : uv.y) - 0.5) * across;

    float k = x / d;
    float denominator = c + k * s;
    if (denominator <= 0.0) return false;

    float u = (h * s + k * (e - h * c)) / denominator;
    if (abs(u) > h) return false;
    float z = -u * s - h * c;

    float v = y * (z + e) / d;
    if (abs(v) > 0.5 * across) return false;

    float along_norm = u / along + 0.5;
    float across_norm = v / across + 0.5;
    src = vertical ? vec2(across_norm, along_norm) : vec2(along_norm, across_norm);
    depth = z;
    return true;
}

vec4 animation(vec2 uv) {
    float p = umbriel_clamped_progress;
    if (p <= 0.0) return umbriel_sample(uv);
    if (p >= 1.0) return umbriel_sample_incoming(uv);

    bool vertical = abs(umbriel_workspace_axis.y) > abs(umbriel_workspace_axis.x);
    float s = workspace_sign();

    float cube_angle = s * p * HALF_PI;
    vec2 src_out;
    vec2 src_in;
    float depth_out;
    float depth_in;
    float sin_a = sin(cube_angle);
    float cos_a = cos(cube_angle);
    bool hit_out = cube_face(uv, sin_a, cos_a, vertical, src_out, depth_out);
    bool hit_in = cube_face(uv, -s * cos_a, s * sin_a, vertical, src_in, depth_in);

    if (hit_out && (!hit_in || depth_out <= depth_in)) {
        return umbriel_sample(src_out);
    }
    if (hit_in) {
        return umbriel_sample_incoming(src_in);
    }
    return GAP_COLOUR;
}
