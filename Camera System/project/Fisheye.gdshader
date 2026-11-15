shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float distortion_strength : hint_range(0.0, 0.5) = 0.12;

void fragment() {
    vec2 uv = SCREEN_UV;
    vec2 centered = uv * 2.0 - 1.0;

    float r2 = dot(centered, centered);

    vec2 distorted_uv = centered * (1.0 - distortion_strength * r2);
    distorted_uv = distorted_uv * 0.5 + 0.5;

    COLOR = texture(screen_texture, distorted_uv);
}