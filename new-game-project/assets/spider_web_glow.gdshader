shader_type canvas_item;

uniform vec4 web_color : source_color = vec4(1.0);
uniform vec4 glow_color : source_color = vec4(1.0, 0.76, 0.36, 1.0);
uniform float glow_strength : hint_range(0.0, 1.0, 0.01) = 0.55;
uniform float pulse_speed : hint_range(0.0, 8.0, 0.1) = 2.4;

varying vec4 sprite_modulate;

void vertex() {
	sprite_modulate = COLOR;
}

void fragment() {
	vec2 pixel = TEXTURE_PIXEL_SIZE;
	// Mirror the quarter web across the center of its bottom strand.
	float web_y = min(UV.y, 1.0 - UV.y) * 59.0 * pixel.y;
	vec2 web_uv = vec2(UV.x, web_y);
	float web_alpha = texture(TEXTURE, web_uv).a * web_color.a;
	float nearby_alpha = max(
		max(texture(TEXTURE, web_uv + vec2(pixel.x, 0.0)).a,
			texture(TEXTURE, web_uv - vec2(pixel.x, 0.0)).a),
		max(texture(TEXTURE, web_uv + vec2(0.0, pixel.y)).a,
			texture(TEXTURE, web_uv - vec2(0.0, pixel.y)).a)
	);

	float pulse = 0.5 + 0.5 * sin(TIME * pulse_speed);
	float halo_alpha = nearby_alpha * glow_color.a * glow_strength * mix(0.45, 1.0, pulse);
	COLOR = vec4(mix(glow_color.rgb, web_color.rgb, web_alpha), max(web_alpha, halo_alpha)) * sprite_modulate;
}
