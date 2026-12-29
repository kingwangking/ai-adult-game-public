shader_type canvas_item;

uniform float phase = 0.0;

void fragment() {
	float permission = texture(TEXTURE, UV).a;
	float ripple = 0.5 + 0.5 * sin(UV.x * 42.0 + UV.y * 11.0 - phase * 1.3);
	float glint = smoothstep(0.70, 0.96, ripple);
	float shimmer = 0.72 + 0.28 * (0.5 + 0.5 * sin(phase * 1.7 + UV.y * 9.0));
	float alpha = permission * glint * shimmer * 0.14;
	COLOR = vec4(0.66, 0.86, 0.81, alpha);
}
