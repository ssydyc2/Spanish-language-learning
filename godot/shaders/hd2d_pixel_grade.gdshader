shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	float luminance = dot(source.rgb, vec3(0.299, 0.587, 0.114));
	vec3 cool_shadow = vec3(0.80, 0.91, 1.08);
	vec3 warm_light = vec3(1.10, 1.02, 0.84);
	vec3 graded = clamp(source.rgb * mix(cool_shadow, warm_light, smoothstep(0.24, 0.78, luminance)), 0.0, 1.0);
	COLOR = vec4(graded, source.a);
}
