shader_type canvas_item;

uniform vec4 web_color : source_color = vec4(1.0);
uniform vec4 glow_color : source_color = vec4(1.0, 0.76, 0.36, 1.0);
uniform float glow_strength : hint_range(0.0, 1.0, 0.01) = 0.55;
uniform float pulse_speed : hint_range(0.0, 8.0, 0.1) = 2.4;

void fragment() {
	float web_alpha = texture(TEXTURE, UV).a * web_color.a;
	vec2 pixel = TEXTURE_PIXEL_SIZE;
	float nearby_alpha = max(
		max(texture(TEXTURE, UV + vec2(pixel.x, 0.0)).a,
			texture(TEXTURE, UV - vec2(pixel.x, 0.0)).a),
		max(texture(TEXTURE, UV + vec2(0.0, pixel.y)).a,
			texture(TEXTURE, UV - vec2(0.0, pixel.y)).a)
	);

	float pulse = 0.5 + 0.5 * sin(TIME * pulse_speed);
	float halo_alpha = nearby_alpha * glow_color.a * glow_strength * mix(0.45, 1.0, pulse);
	COLOR = vec4(mix(glow_color.rgb, web_color.rgb, web_alpha), max(web_alpha, halo_alpha));
}
