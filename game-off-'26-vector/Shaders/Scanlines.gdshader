shader_type canvas_item;

void fragment() {
    float line = step(0.5, fract(UV.y * 300.0));
    float darkness = mix(0.88, 1.0, line);

    COLOR = vec4(0.0, 0.0, 0.0, 1.0 - darkness);
}
