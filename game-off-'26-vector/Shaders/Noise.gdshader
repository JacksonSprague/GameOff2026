shader_type canvas_item;

uniform float noise_strength : hint_range(0.0, 1.0) = 0.12;

float random(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
    float noise = random(
        floor(UV * vec2(900.0, 600.0)) +
        vec2(TIME * 60.0, TIME * 30.0)
    );

    COLOR = vec4(vec3(noise), noise_strength);
}