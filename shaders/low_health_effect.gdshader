shader_type canvas_item;
render_mode unshaded;

uniform float red_intensity : hint_range(0.0, 1.0) = 0.0;
uniform float dark_intensity : hint_range(0.0, 1.0) = 0.0;


void fragment() {
	vec2 p = UV * 2.0 - 1.0;

	// 距离屏幕边缘的程度：
	// 中心接近 0，边缘接近 1。
	float edge = max(abs(p.x), abs(p.y));

	// 从大约屏幕 55% 的位置开始逐渐出现边缘效果。
	float vignette = smoothstep(0.55, 1.0, edge);

	// 红色边缘
	float red_alpha =
		vignette * red_intensity * 0.75;

	// 全屏变暗。
	// 中央更明显，边缘稍弱一点。
	float dark_alpha =
		dark_intensity * (0.85 - vignette * 0.25);

	// 中央趋近黑色，越靠边越红。
	vec3 overlay_color = mix(
		vec3(0.0, 0.0, 0.0),
		vec3(0.85, 0.0, 0.0),
		vignette
	);

	float final_alpha = clamp(
		red_alpha + dark_alpha,
		0.0,
		0.78
	);

	COLOR = vec4(
		overlay_color,
		final_alpha
	);
}