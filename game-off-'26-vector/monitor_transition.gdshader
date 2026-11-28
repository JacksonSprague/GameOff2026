
shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D old_screen : source_color;
uniform sampler2D new_screen : source_color;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float direction = 1.0;

void fragment() {
    vec2 uv = UV;

    // Move the old screen out of view.
    vec2 old_uv = uv + vec2(progress * direction, 0.0);

    // Bring the new screen in from the opposite side.
    vec2 new_uv = uv + vec2((1.0 - progress) * -direction, 0.0);

    // Select whichever screen is currently inside the monitor.
    float boundary = direction > 0.0
        ? 1.0 - progress
        : progress;

    vec4 final_color;

    if (direction > 0.0) {
        final_color = uv.x < boundary
            ? texture(old_screen, old_uv)
            : texture(new_screen, new_uv);
    } else {
        final_color = uv.x > boundary
            ? texture(old_screen, old_uv)
            : texture(new_screen, new_uv);
    }

    ALBEDO = final_color.rgb;
}
