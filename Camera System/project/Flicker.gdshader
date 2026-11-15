shader_type canvas_item;

uniform float flicker_strength : hint_range(0.0, 1.0) = 0.08;
uniform float flicker_speed : hint_range(1.0, 30.0) = 8.0;

void fragment() {
    float flicker = sin(TIME * flicker_speed) * 0.5 + 0.5;
    float brightness = 1.0 - (flicker * flicker_strength);

    COLOR = vec4(0.0, 0.0, 0.0, 1.0 - brightness);
}