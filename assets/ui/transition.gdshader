// Balayage de chevrons entre deux scènes (voir autoload/transition.gd).
shader_type canvas_item;
uniform float progress = 0.0;              // 0 = rien, 1 = écran couvert, 2 = sorti
void fragment() {
	float edge = UV.x - 0.18 * (0.5 - abs(UV.y - 0.5)) * 2.0;   // bord en pointe
	float front = progress * 1.4 - 0.2;
	float back = (progress - 1.0) * 1.4 - 0.2;
	float inside = step(edge, front) * step(back, edge);
	float stripe = step(front - 0.07, edge) + step(edge, back + 0.07) * step(1.0, progress);
	vec3 col = mix(vec3(0.106, 0.29, 0.27), vec3(0.96, 0.65, 0.14), clamp(stripe, 0.0, 1.0));
	COLOR = vec4(col, inside);
}