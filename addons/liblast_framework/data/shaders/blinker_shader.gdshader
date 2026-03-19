shader_type spatial;

render_mode unshaded, blend_add;

uniform sampler2D emission_mask : filter_linear_mipmap_anisotropic;
uniform sampler2D blinking_paterns : filter_nearest;
uniform lowp float blinking_smoothness : hint_range(0.001, 1.0, 0.01) = 0.25;
uniform lowp float emission_strength = 8.0;
uniform lowp float time_denominator : hint_range(0.0, 1024.0, 8) = 256.0;
uniform lowp int pattern_channel : hint_range(0, 3, 1) = 0;

varying vec2 UV3;

void vertex() {
	UV3.xy = CUSTOM0.xy;
	UV3.x += (TIME / time_denominator) * CUSTOM0.x;
	// Called for every vertex the material is visible on.
}

void fragment() {
	ALBEDO = COLOR.rgb; // vertex colors define base color
	ALBEDO *= texture(emission_mask, UV).rgb; // apply emission mask on UV1
	ALBEDO *= emission_strength; // apply emission stength
	//vec2 uv2 = UV2;
	//uv2.x += TIME;
	//uv2.y *= 0.0;
	//ALBEDO = COLOR.rgb;
	//ALBEDO *= texture(blinking_paterns, uv2)[pattern_channel];
	ALBEDO *= smoothstep(0.5 - blinking_smoothness / 2.0, 0.5 + blinking_smoothness / 2.0, vec3(texture(blinking_paterns, UV3)[pattern_channel]));
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
