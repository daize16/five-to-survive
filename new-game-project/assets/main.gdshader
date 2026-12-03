shader_type canvas_item;

uniform vec4 tint_color : source_color = vec4(0.16, 0.04, 0.23, 1.0);
uniform float tint_strength : hint_range(0.0, 1.0) = 0.3;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.7;
uniform float vignette_size : hint_range(0.1, 1.5) = 0.75;

void fragment() {
	vec2 uv = UV - vec2(0.5);
	float dist = length(uv) * 1.414;                      // 0 at centre, ~1 at corners
	float vig = smoothstep(vignette_size, 1.0, dist);     // 0 in the middle, 1 at the edges

	float alpha = tint_strength + vig * vignette_strength;
	COLOR = vec4(tint_color.rgb * (1.0 - vig), clamp(alpha, 0.0, 1.0));
}