// Simple and fast shader that always renders to pure black. Useful for invisible shadowcasters used to mask directional shadow light leaks

shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always;
void fragment() {
	ALBEDO = vec3(0.0);
}
