// Display Shader by unfa.
// Written for Liblast on 2024-09-14
// Based on Godot Engine 4.3.stable's StandardMaterial3D

shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 albedo : source_color;
uniform sampler2D texture_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float point_size : hint_range(0.1, 128.0, 0.1);

uniform float roughness : hint_range(0.0, 1.0);
uniform sampler2D texture_metallic : hint_default_white, filter_nearest, repeat_enable;
uniform vec4 metallic_texture_channel;
uniform sampler2D texture_roughness : hint_roughness_r, filter_nearest, repeat_enable;

uniform float specular : hint_range(0.0, 1.0, 0.01);
uniform float metallic : hint_range(0.0, 1.0, 0.01);

uniform sampler2D texture_emission : source_color, hint_default_black, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 emission : source_color;
uniform float emission_energy : hint_range(0.0, 100.0, 0.01);

uniform vec3 uv1_scale;
uniform vec3 uv1_offset;
uniform vec3 uv2_scale;
uniform vec3 uv2_offset;

void vertex() {
	UV = UV * uv1_scale.xy + uv1_offset.xy;
}

float aastep(float threshold, float width, float value) {
	//return step(threshold, value);
	return smoothstep(threshold - width/2.0, threshold + width / 2.0, value);
}

float aastrip(float threshold1, float threshold2, float step_width, float value) {
	return aastep(threshold1, step_width, value) * (1.0 - aastep(threshold2, step_width, value));
}


void fragment() {
	bool preview = false;
	vec2 base_uv = UV;
	
	vec4 albedo_tex = texture(texture_albedo, base_uv);
	//vec4 albedo_tex = textureQueryLod(texture_albedo, base_uv);
	ALBEDO = albedo.rgb * albedo_tex.rgb;

	float metallic_tex = dot(texture(texture_metallic, base_uv), metallic_texture_channel);
	METALLIC = metallic_tex * metallic;
	SPECULAR = specular;

	vec4 roughness_texture_channel = vec4(1.0, 0.0, 0.0, 0.0);
	float roughness_tex = dot(texture(texture_roughness, base_uv), roughness_texture_channel);
	ROUGHNESS = roughness_tex * roughness;

	// Emission: Enabled
	//vec2 lod = textureQueryLod(texture_albedo, base_uv);
	
	vec2 raster_uv = base_uv;
	
	ivec2 resolution = textureSize(texture_emission, 0);
	// offset the image by half a pixel to align with the raster, but clamp off so it doesn't wrap around the screen
	base_uv.x = clamp(base_uv.x + (0.5 / vec2(resolution).x), 0, 1.0 - (1.0 / float(resolution.x))); // offset by half a SUB-pixel horizontally to align texels with the screen raster
	base_uv.y = clamp(base_uv.y + (0.5 / vec2(resolution).y), 0, 1.0 - (1.0 / float(resolution.y))); // offset by half a pixel vertically to align texels with the screen raster

	vec2 base_uv_pixelated = round(base_uv * vec2(resolution)) / vec2(resolution);
	
	//                          this 0.01 offset prevents pixels from never getting fully black in close-ups
	float pixelation_factor = 1.01 - clamp(mix(
		fwidth(UV.x) * float(resolution.x),
		fwidth(UV.y) * float(resolution.y),
		0.5) * 0.5,
		0, 1);
	//pixelation_factor = sin(TIME * 4.0) / 2.0 + 0.5;
	
	vec3 emission_tex;
	
	if (pixelation_factor < 0.001) {
		emission_tex = texture(texture_emission, base_uv).rgb;
		//EMISSION = vec3(1,0,0);
	} else if (pixelation_factor < 0.99) {
		//EMISSION = vec3(0,1,0);
		emission_tex = texture(texture_emission, mix(base_uv, base_uv_pixelated, pixelation_factor)).rgb;
	} else {
		//EMISSION = vec3(0,0,1);
		emission_tex = texture(texture_emission, base_uv_pixelated).rgb;
	}
	
	//emission_tex = texture(texture_emission, base_uv).rgb;
	
	vec3 raster;
	
	vec2 step_width;
	step_width.x = fwidth(raster_uv.x) * float(resolution.x * 6);// max(abs(dFdx(UV.x)),abs((dFdy(UV.x)))) * 4000.0;
	step_width.y = fwidth(raster_uv.y) * float(resolution.y * 6);// max(abs(dFdx(UV.x)),abs((dFdy(UV.x)))) * 4000.0;
	
	raster.r = aastrip(1, 2, step_width.x, mod(raster_uv.x * float(resolution.x * 3) - 1.0, 3.0));
	raster.g = aastrip(1, 2, step_width.x, mod(raster_uv.x * float(resolution.x * 3) + 0.0, 3.0));
	raster.b = aastrip(1, 2, step_width.x, mod(raster_uv.x * float(resolution.x * 3) + 1.0, 3.0));
		
	//raster *= 2.0;
	
	//float raster_strength = clamp(1.0 - fwidth(raster_uv.x) * float(resolution.x / 4), 0.0, 1.0);
	float raster_strength = pixelation_factor;
	//float raster_mask_strength = pow(smoothstep(0.002, 0.0, max(abs(dFdx(UV.x)), abs(dFdy(UV.y)))), 12.0);
	//float raster_mask_strength = 0.0;
	
	//float raster_mask = smoothstep(0.0, 0.8, sin(mod((UV.x * float(resolution.x * 3)), 1.0) * 3.2)) * smoothstep(0.0, 0.3, sin(mod(UV.y * float(resolution.y), 1.0) * 3.2));
	float raster_mask = pow(smoothstep(0.05, step_width.x * 12.0, sin(mod((UV.x * float(resolution.x * 3)), 1.0) * 3.2)) * smoothstep(0.0, step_width.y * 24.0, sin(mod(UV.y * float(resolution.y), 1.0) * 3.2)), 0.3);
	
	vec3 raster_combined = clamp(mix(vec3(1.0), (raster * 0.5), raster_strength) * 1.0, 0.0, 1.0) * mix(1.0, raster_mask, raster_strength);
	
	// this is necessary to avoid the screen dipping in brightness in the areas between no-rster and full-raster
	float anti_dim = aastrip(0.6, 1, 0.9, pow(pixelation_factor, 4)) * 6.0;
	//preview = true;
	
	// Emission Operator: Multiply
	EMISSION = (emission.rgb * emission_tex * raster_combined) * (emission_energy * (1.0 + raster_strength + (anti_dim - 0.7)));
	
	if (preview == true) {
		ALBEDO = vec3(0.0);
		AO = 0.0;
		METALLIC = 0.0;
		EMISSION = vec3(anti_dim);
	}
	
}
