// Liblast Blinker shader. Used to render complexly animated large arrays of emissive elements
// that feature natural power fluctionations or on/off switch timings such as control panel lights,
// candle flames (?), skyscraper windows etc.

// The shader always draws in additive blending, os it should be used as overlay to another (usually) dark background solid material
// The blinking effect depends on a special texture containing patterns (blinking_patterns)
// The texture is made up of 64 rows, 256 8-bit values each with 4 independent banks encoded in RGBA channels.
// This gives us 256 different blinking patters, mostly divided into groups of 16 similar patterns
// To make a face of a model use this shader it must:
// Assign a material that uses the Blinker shader
// Map UV1 to an emissive shape mask texture (emission_mask) usually selectiung one of the shapes provided
// Map UV3 vertical component (V) to select a pattern row
// Map UV3 horizontal component (U) to determine playback speed (leftmost, U=0 means no animation, rightmost U=1 is 100% animation speed etc.)
// Use Vertex Colors to determine the emission color
// Use per-material shader uniforms to tweak animation speed, select which bank (RGBA channel) to use and how bright the emmision should be.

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
