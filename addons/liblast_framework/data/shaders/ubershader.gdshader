shader_type spatial;
render_mode blend_mix, cull_back, diffuse_burley, specular_schlick_ggx, alpha_to_coverage_and_one;

group_uniforms BaseMaterial.Textures;
uniform int texture_base_uv_channel : hint_range(0,5) = 0;
uniform lowp vec2 texture_base_uv_scale = vec2(1.0, 1.0);
uniform lowp vec2 texture_base_uv_offset = vec2(0.0, 0.0);
uniform lowp sampler2D texture_base_rgba : source_color,	hint_default_white, filter_linear_mipmap,				repeat_enable;
uniform lowp sampler2D texture_base_ormd : 				hint_default_white, filter_linear_mipmap,				repeat_enable;
uniform lowp sampler2D texture_base_cxhy : 				hint_default_white, filter_linear_mipmap_anisotropic,	repeat_enable; // turns out using anisotropic sampling for just this one map gives a big visual improvement
group_uniforms;

group_uniforms BaseMaterial.Parameters;
uniform lowp vec4 albedo : source_color = vec4(1.0);

uniform bool alpha_blend = false;
uniform bool alpha_hash = false;
uniform bool alpha_clip = false;
uniform lowp float alpha_clip_threshold : hint_range(0.0, 1.0) = 0.5;

uniform lowp float roughness_min : hint_range(0.0, 1.0) = 0.0;
uniform lowp float roughness_max : hint_range(0.0, 1.0) = 1.0;

uniform lowp float metallic_min : hint_range(0.0, 1.0) = 0.0;
uniform lowp float metallic_max : hint_range(0.0, 1.0) = 1.0;

uniform lowp float occlusion_min : hint_range(0.0, 1.0) = 0.0;
uniform lowp float occlusion_max : hint_range(0.0, 1.0) = 1.0;

uniform lowp float emission_energy_max : hint_range(0.0, 16.0) = 0.0;
uniform lowp float emission_energy_min : hint_range(0.0, 16.0) = 0.0;
//uniform sampler2D texture_albedo : source_color,filter_linear_mipmap,repeat_enable;
//uniform float point_size : hint_range(0,128) = 1.0;
//uniform sampler2D texture_orm : hint_roughness_g,filter_linear_mipmap,repeat_enable;
//uniform sampler2D texture_normal : hint_roughness_normal,filter_linear_mipmap,repeat_enable;
uniform lowp float height_scale : hint_range(-16,16) = 1.0;
uniform lowp float height_offset : hint_range(-1,1) = 0.0;
uniform lowp float normal_scale : hint_range(-16,16) = 1.0;
//uniform sampler2D texture_heightmap : hint_default_black,filter_linear_mipmap,repeat_enable;
group_uniforms;

group_uniforms EdgeEffects;
uniform bool edge_effects = false;
uniform lowp float edge_effects_height_scale : hint_range(-16.0, 16.0, 0.001) = 1.0;
uniform lowp sampler2D texture_edge_effects_cxhy : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform int texture_edge_effects_uv_channel : hint_range(0,5) = 2;
//uniform int edge_effects_uv_channel : hint_range(1, 6, 1);
group_uniforms;

group_uniforms ProceduralMasks;
group_uniforms ProceduralMasks.Textures;
uniform lowp sampler2D texture_effect_masks : hint_default_transparent, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform int texture_effect_masks_uv_channel : hint_range(0,5) = 0;
uniform lowp float texture_effect_masks_uv_scale : hint_range(0.01, 8.0) = 1.0;
uniform lowp vec2 texture_effect_masks_uv_offset = vec2(0.0, 0.0);

group_uniforms ProceduralMasks.WorldNoise;
uniform bool world_noise_enabled = true;
instance uniform bool world_noise_dynamic_object = false; // enable for models that are supposed to move around
global uniform lowp sampler3D world_noise : hint_default_transparent, filter_linear_mipmap_anisotropic,			repeat_enable;
instance uniform vec3 texture_world_noise_uvw_scale = vec3(0.1);
instance uniform vec3 texture_world_noise_uvw_offset = vec3(0.0);
group_uniforms ProceduralEffects.EdgeWear;
group_uniforms ProceduralEffects.EdgeWearMask;
uniform lowp float edge_wear_mask_power : hint_range(0.0, 4.0) = 1.0;
uniform lowp float edge_wear_mask_bias : hint_range(-1.0, 1.0) = 0.0;
uniform lowp float edge_wear_mask_mesh_curvature_power : hint_range(0.0, 4.0) = 2.0;
uniform lowp float edge_wear_mask_mesh_occlusion_power : hint_range(0.0, 4.0) = 1.5;
uniform lowp float edge_wear_mask_edge_effects_power  : hint_range(0.0, 4.0) = 1.0;
uniform lowp float edge_wear_mask_scratches_amount : hint_range(0.0, 4.0) = 0.75;
uniform lowp float edge_wear_mask_world_noise_amount : hint_range(-4.0, 4.0, 0.05) = 2.0;
uniform lowp int edge_wear_mask_world_noise_channel : hint_range(0,2,1) = 0;

group_uniforms ProceduralEffects.EdgeWearParameters;
uniform lowp float edge_wear_roughness_amount : hint_range(-2.0, 2.0) = 0.5;
uniform lowp float edge_wear_metallic_amount : hint_range(-2.0, 2.0) = 0.0;

group_uniforms;

group_uniforms UdimVariants;
uniform bool udim_variants = false;
uniform int  udim_variants_active : hint_range(0,4) = 0;
uniform int udim_variants_uv_channel : hint_range(0,5) = 1;
uniform ivec2 udim_variants_direction = ivec2(1,0);

group_uniforms UdimVariants.Variant1;
uniform lowp vec3  	  udim_variant_1_base_color_override : source_color = vec3(1.0);
uniform lowp float	  udim_variant_1_roughness_power : hint_range(0,4) = 1.0;
uniform lowp float	  udim_variant_1_metallic_override : hint_range(0,1) = 1.0;
uniform lowp float	  udim_variant_1_normal_map_strength_override : hint_range(0,4) = 1.0;
group_uniforms;
group_uniforms UdimVariants.Variant2;
uniform lowp vec3  	  udim_variant_2_base_color_override : source_color = vec3(1.0);
uniform lowp float	  udim_variant_2_roughness_power : hint_range(0,4) = 1.0;
uniform lowp float	  udim_variant_2_metallic_override : hint_range(0,1) = 1.0;
uniform lowp float	  udim_variant_2_normal_map_strength_override : hint_range(0,4) = 1.0;
group_uniforms;
group_uniforms UdimVariants.Variant3;
uniform lowp vec3 	  udim_variant_3_base_color_override : source_color = vec3(1.0);
uniform lowp float	  udim_variant_3_roughness_power : hint_range(0,4) = 1.0;
uniform lowp float	  udim_variant_3_metallic_override : hint_range(0,1) = 1.0;
uniform lowp float	  udim_variant_3_normal_map_strength_override : hint_range(0,4) = 1.0;
group_uniforms;
group_uniforms UdimVariants.Variant4;
uniform lowp vec3	  udim_variant_4_base_color_override : source_color = vec3(1.0);
uniform lowp float	  udim_variant_4_roughness_power : hint_range(0,4) = 1.0;
uniform lowp float	  udim_variant_4_metallic_override : hint_range(0,1) = 1.0;
uniform lowp float	  udim_variant_4_normal_map_strength_override : hint_range(0,4) = 1.0;
group_uniforms;

group_uniforms OverlayLayers;
uniform bool overlay_layers = false;
uniform int  overlay_layers_active : hint_range(0,3) = 0;

group_uniforms OverlayLayers.Layer1;
uniform lowp sampler2D overlay_layer_1_rgba : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp sampler2D overlay_layer_1_ormd : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform int			  overlay_layer_1_uv_channel : hint_range(0,5) = 2;
uniform lowp float	  overlay_layer_1_alpha_range : hint_range(0.01, 2.0, 0.01) = 1.0;
uniform lowp float	  overlay_layer_1_alpha_bias : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform lowp vec3	  overlay_layer_1_tint : source_color = vec3(1.0);
uniform lowp float	  overlay_layer_1_roughness_power : hint_range(0,4) = 1.0;
uniform lowp float	  overlay_layer_1_metallic_override : hint_range(0,1) = 1.0;
uniform lowp float	  overlay_layer_1_normal_map_strength_override : hint_range(0,4) = 1.0;
uniform bool		  overlay_layer_1_vertex_color_mask = false;
uniform int			  overlay_layer_1_vertex_color_mask_channel : hint_range(0, 3, 1) = 0;
uniform lowp float	  overlay_layer_1_vertex_color_mask_amount : hint_range(0.05, 4, 0.05) = 1.0;

group_uniforms;
group_uniforms OverlayLayers.Layer2;
uniform lowp sampler2D overlay_layer_2_rgba : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp sampler2D overlay_layer_2_ormd : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform int			  overlay_layer_2_uv_channel : hint_range(0,5) = 3;
uniform lowp float	  overlay_layer_2_alpha_range : hint_range(0.01, 2.0, 0.01) = 1.0;
uniform lowp float	  overlay_layer_2_alpha_bias : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform lowp vec3  	  overlay_layer_2_tint : source_color = vec3(1.0);
uniform lowp float	  overlay_layer_2_roughness_power : hint_range(0,4) = 1.0;
uniform lowp float	  overlay_layer_2_metallic_override : hint_range(0,1) = 1.0;
uniform bool		  overlay_layer_2_is_eraser = false;
uniform bool		  overlay_layer_2_vertex_color_mask = false;
uniform int			  overlay_layer_2_vertex_color_mask_channel : hint_range(0, 3, 1) = 0;
uniform lowp float	  overlay_layer_2_vertex_color_mask_amount : hint_range(0.05, 4, 0.05) = 1.0;
//uniform lowp float overlay_layer_2_normal_map_strength_override : hint_range(0,4) = 1.0;
group_uniforms;
group_uniforms OverlayLayers.Layer3;
uniform lowp sampler2D overlay_layer_3_rgba : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp sampler2D overlay_layer_3_ormd : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform int			  overlay_layer_3_uv_channel : hint_range(0,5) = 4;
uniform lowp float	  overlay_layer_3_alpha_range : hint_range(0.01, 2.0, 0.01) = 1.0;
uniform lowp float	  overlay_layer_3_alpha_bias : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform lowp vec3  	  overlay_layer_3_tint : source_color = vec3(1.0);
uniform lowp float	  overlay_layer_3_roughness_power : hint_range(0,4) = 1.0;
uniform lowp float	  overlay_layer_3_metallic_override : hint_range(0,1) = 1.0;
uniform bool		  overlay_layer_3_is_eraser = false;
uniform bool		  overlay_layer_3_vertex_color_mask = false;
uniform int			  overlay_layer_3_vertex_color_mask_channel : hint_range(0, 3, 1) = 0;
uniform lowp float	  overlay_layer_3_vertex_color_mask_amount : hint_range(0.05, 4, 0.05) = 1.0;
//uniform lowp float overlay_layer_3_normal_map_strength_override : hint_range(0,4) = 1.0;
group_uniforms;
group_uniforms OverlayLayers.Layer4;
uniform lowp sampler2D overlay_layer_4_rgba : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp sampler2D overlay_layer_4_ormd : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform int			  overlay_layer_4_uv_channel : hint_range(0,5) = 5;
uniform lowp float	  overlay_layer_4_alpha_range : hint_range(0.01, 2.0, 0.01) = 1.0;
uniform lowp float	  overlay_layer_4_alpha_bias : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform lowp vec3	  overlay_layer_4_tint : source_color = vec3(1.0);
uniform lowp float	  overlay_layer_4_roughness_power : hint_range(0,4) = 1.0;
uniform lowp float	  overlay_layer_4_metallic_override : hint_range(0,1) = 1.0;
uniform bool		  overlay_layer_4_is_eraser = false;
uniform bool		  overlay_layer_4_vertex_color_mask = false;
uniform int			  overlay_layer_4_vertex_color_mask_channel : hint_range(0, 3, 1) = 0;
uniform lowp float    overlay_layer_4_vertex_color_mask_amount : hint_range(0.05, 4, 0.05) = 1.0;
//uniform lowp float overlay_layer_4_normal_map_strength_override : hint_range(0,4) = 1.0;
group_uniforms;

//group_uniforms ShapeDecals.Textures;
//uniform bool shape_decals = false;
//uniform sampler2D texture_shape_decals_cxhy : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
//uniform int texture_shape_decals_uv_channel : hint_range(0,3) = 3;
//uniform float shape_decals_height_scale : hint_range(-16.0, 16.0, 0.001) = 1.0;

group_uniforms HeightMapping;
uniform bool height_mapping = false;
uniform bool deep_parallax = false;

//uniform float heightmap_scale : hint_range(-16.0, 16.0, 0.001) = 5.0;
uniform int heightmap_min_layers : hint_range(1, 64) = 8;
uniform int heightmap_max_layers : hint_range(1, 64) = 32;
uniform ivec2 heightmap_flip = ivec2(1,1);
group_uniforms;

group_uniforms LevelOfDetail_EXPERIMENTAL;
uniform float lod_min = 0.0;
uniform float lod_max = 10.0;
uniform float lod_bias = 0.0;
instance uniform float lod : hint_range(0.0, 10.0, 0.0125) = 0.0;
group_uniforms;

group_uniforms Debug;
uniform bool debug_enabled = false;
uniform bool debug_vertex_colors = false;
uniform int debug_vertex_color_channel : hint_range(-1,3) = -1;
uniform bool debug_uv = false;
uniform int debug_uv_channel : hint_range(0,4) = 0;
uniform bool debug_world_noise = false;
uniform int debug_world_noise_channel : hint_range(-1,2) = -1;
uniform bool debug_edge_mask = false;
uniform bool debug_wear_mask = false;
uniform bool debug_dirt_mask = false;
uniform bool debug_dust_mask = false;


//uniform int debug_custom_attribute : hint_range(-1,3) = -1;
group_uniforms;


varying lowp vec2 UV3;
varying lowp vec2 UV4;
varying lowp vec2 UV5;
varying lowp vec2 UV6;
varying lowp vec4 C2;
varying lowp vec4 C3;
varying lowp vec4 IC;


void vertex() {
	UV3 = CUSTOM0.xy;
	UV4 = CUSTOM0.zw;
	UV5 = CUSTOM1.xy;
	UV6 = CUSTOM1.zw;
	//C1 = CUSTOM1;
	C2 = CUSTOM2;
	C3 = CUSTOM3;
	IC = INSTANCE_CUSTOM;
}


// taken from Normal Blend node in Material Maker 1.3 by RodZilla
vec3 normal_map_blend(vec3 n1, vec3 n2, float opacity) {
	//n1.z = 1.0 - n1.z; // inverting z channel before calculations
	//n2.z = 1.0 - n2.z; // inverting z channel before calculations
	//vec3 t = n1*vec3( 2,  2, 2) + vec3(-1, -1,  0);
	//vec3 u = n2*vec3(-2, -2, 2) + vec3( 1,  1, -1);
	//vec3 r = mix(n2 * 2.0 - 1.0, t * dot(t, u) / t.z - u, opacity);
	//r.z = r.z * -1.0; // inverting z channel after calculations
	//return r * 0.5 + 0.5;

	vec3 nor = n2 - vec3(0.5);
	nor += (n1 - vec3(0.5) * vec3(opacity));

	return nor + vec3(0.5);
}


float sample_height_textures(vec2 uv) {
	//vec4 sample_shape_decals_cxhy;
	//float shape_decals_factor;
//
	//if (shape_decals) {
	 //sample_shape_decals_cxhy = texture(texture_shape_decals_cxhy, uv);
	//}

	//vec4 sample_edge_effects_cxhy;
	//float edge_effects_factor;
	//if (edge_effects) {
		//sample_edge_effects_cxhy = texture(texture_edge_effects_cxhy, uv);
	//}

	float height = texture(texture_base_cxhy, uv)[2];

	//if (shape_decals) { // this implementation does not branch on a per-fragment basis, only on a per instance one
		//shape_decals_factor = float(sample_shape_decals_cxhy[2] < 0.99);
		//height = height - (sample_shape_decals_cxhy[2] * shape_decals_height_scale) * shape_decals_factor;
	//}
//
	//if (edge_effects) { // this implementation does not branch on a per-fragment basis, only on a per instance one
		//edge_effects_factor = float(sample_edge_effects_cxhy[2] < 0.99);
		//height = height - (sample_edge_effects_cxhy[2] * edge_effects_height_scale) * edge_effects_factor;
	//}

	return height;
}


// Remaps a normalized value to a new min-max range (and clips)
float remap(float x, float min_, float max_) {
	return fma(x, max_ - min_, min_);
}


void fragment() {
	vec3 debug; // debug view sink
	float debug_gamma = 2.4; // corrective function
	mediump vec2 uvs[6];

	uvs[0] = UV;
	uvs[1] = UV2; // WARNING - used for lightmaps!
	uvs[2] = UV3;
	uvs[3] = UV4;
	uvs[4] = UV5;
	uvs[5] = UV6;

	mediump vec2 base_uv = (uvs[texture_base_uv_channel] + texture_base_uv_offset) * texture_base_uv_scale;

    if (height_mapping) { // Height Mapping Enabled
		vec3 view_dir = normalize(normalize(-VERTEX + EYE_OFFSET) * mat3(TANGENT * float(heightmap_flip.x), -BINORMAL * float(heightmap_flip.y), NORMAL));
		if (deep_parallax) { // Height Deep Parallax Enabled
			float num_layers = mix(float(heightmap_max_layers), float(heightmap_min_layers), abs(dot(vec3(0.0, 0.0, 1.0), view_dir)));
			float layer_depth = 1.0 / num_layers;
			//float current_layer_depth = 0.0;
			vec2 p = view_dir.xy * height_scale * 0.01;
			vec2 delta = p / num_layers;
			vec2 ofs = base_uv;

			//float height = 0.0;
			//height += texture(texture_base_cxhy, ofs)[2];
			//if (shape_decals) {
				//height += 1.0 - texture(texture_shape_decals_cxhy, ofs)[2];
			//}

			float depth = 1.0 - sample_height_textures(ofs);

			float current_depth = 0.0;
			while (current_depth < depth) {
				ofs -= delta;
				//height = 0.0;
				//height += texture(texture_base_cxhy, ofs)[2];
				//if (shape_decals) {
					//height += 1.0 - texture(texture_shape_decals_cxhy, ofs)[2] * 5.0;
				//}
				depth = 1.0 - sample_height_textures(ofs);

				current_depth += layer_depth;
			}
			vec2 prev_ofs = ofs + delta;
			float after_depth = depth - current_depth;
			float before_depth = (1.0 - sample_height_textures(prev_ofs)) - current_depth + layer_depth;

			float weight = after_depth / (after_depth - before_depth);
			ofs = mix(ofs, prev_ofs, weight);
			base_uv = ofs;
		} else { // Height Deep Parallax: Disabled
			vec3 view_dir = normalize(normalize(-VERTEX + EYE_OFFSET) * mat3(TANGENT * float(heightmap_flip.x), -BINORMAL * float(heightmap_flip.y), NORMAL));
			float depth = 1.0 - sample_height_textures(base_uv);
			vec2 ofs = base_uv - view_dir.xy * depth * height_scale * 0.01;
			base_uv = ofs;
		}
	}


	// sample all base material textures
	lowp vec4 sample_rgba = texture(texture_base_rgba, base_uv);
	lowp vec4 sample_ormd = texture(texture_base_ormd, base_uv);
	mediump vec4 sample_cxhy = texture(texture_base_cxhy, base_uv);

	// select UV channel
	lowp vec2 effect_masks_uv = (uvs[texture_effect_masks_uv_channel] + texture_effect_masks_uv_offset) * texture_effect_masks_uv_scale;

	effect_masks_uv -= (NODE_POSITION_WORLD.xy * 3.33) + (NODE_POSITION_WORLD.zz * vec2(1.77, 0.88));
	lowp vec4 sample_effect_masks = texture(texture_effect_masks,  effect_masks_uv);

	lowp vec4 sample_world_noise;

	//vec4 sample_shape_decals_cxhy; // conditionally sample
	//if (shape_decals) {
		//sample_shape_decals_cxhy = texture(texture_shape_decals_cxhy, uvs[texture_shape_decals_uv_channel]);
	//}

	lowp vec4 sample_edge_effects_cxhy; // conditionally sample
	if (edge_effects) {
		sample_edge_effects_cxhy = texture(texture_edge_effects_cxhy, uvs[texture_edge_effects_uv_channel]);
	}

	//EMISSION = pow(sample_cxhy.rrr, vec3(2.4));


	if (world_noise_enabled && lod < 9.0) {
		lowp vec3 uvw;
		if (world_noise_dynamic_object == false){
			// local space to global space, correcting for object position
			uvw = (INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz - NODE_POSITION_WORLD;
			uvw += (MODEL_MATRIX * vec4(texture_world_noise_uvw_offset, 0.0)).xyz; // applying offset
		} else {
			uvw = vec3(UV.x, UV.y, (UV.x + UV.y) * 0.005) * vec3(texture_base_uv_scale, 1.0) + texture_world_noise_uvw_offset;
		}
		//lowp float texture_world_noise_uvw_scale = 1.0;
		// for testing - enabling this helps with balancing the noise to moddle grey
		//uvw *= 100000.0;

		/*
		the following 7 samplers should be able to execute in parallel
		because none of them depends on the other
		*/

		//		sampling world noise							applying UI scale					coordinates swizzle		color
		//if (lod >= 9.0) {
			//sample_world_noise = vec4(0.5);
		//}
		if (lod < 9.0) {
			lowp vec4 sample_world_noise_1 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 0.02351).zxy) * 	vec4(-0.3,	1.4,	0.2,	1.0);
			sample_world_noise = sample_world_noise_1 * 5.0;
		}
		if (lod < 8.0) {
			lowp vec4 sample_world_noise_2 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 0.1032).yzx) * 	vec4(1.3,	-2.0,	-1.0,	1.0);
			sample_world_noise += sample_world_noise_2 * 1.0;
		}
		if (lod < 6.0) {
			lowp vec4 sample_world_noise_3 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 0.53).xzy) * 		vec4(1.2,	1.75,	0.5,	1.0);
			sample_world_noise += sample_world_noise_3 * 0.8;
		}
		if (lod < 4.0) {
			lowp vec4 sample_world_noise_4 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 1.0).xyz) * 		vec4(1.0,	-.75,	2.2,	1.0);
			lowp vec4 sample_world_noise_5 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 3.1).yxz) * 		vec4(0.7,	-1.5,	-1.0,	1.0);
			sample_world_noise += sample_world_noise_4 * sample_world_noise_5 * 4.0;
		}
		if (lod < 2.0) {
			lowp vec4 sample_world_noise_6 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 7.23).xzy) * 		vec4(-0.8,	0.75,	1.4,	1.0);
			lowp vec4 sample_world_noise_7 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 9.821).zyx) * 		vec4(0.9,	-0.2,	-1.5,	1.0);

			sample_world_noise += (sample_world_noise_6 * sample_world_noise_7 * 2.0) - 0.5;
		}
		if (lod < 9.0) {
			sample_world_noise /= 3.0;
			sample_world_noise += vec4(0.2, -0.5, 1.8, 0.0); // bias
			sample_world_noise *= vec4(1.8, 0.65, 0.85, 1.0); // gain
		}

	} else {
		sample_world_noise = vec4(0.5); // middle grey so the influence is neutral
	}


	// FINAL OUTPUTS

	// BASE MATERIAL
	ALBEDO = albedo.rgb * sample_rgba.rgb;

	//ALPHA = -1.0;
	/*
	//#ifdef alpha_blend
	if (alpha_blend == true) {
		ALPHA = albedo.a * sample_rgba.a;
	}
	if (alpha_clip == true) {
		ALPHA = albedo.a * sample_rgba.a;
	}
	//#endif
	//}
	if (alpha_hash == true) {
		//ALPHA = albedo.a * sample_rgba.a * COLOR.a;
		//ALPHA_SCISSOR_THRESHOLD = 0.0;
		ALPHA_HASH_SCALE = 0.5;
		//ALPHA_TEXTURE_COORDINATE = vec2(0);
		//ALPHA_ANTIALIASING_EDGE = 0.5;
	}
	*/
	//#ifdef alpha_clip
	if (alpha_clip) {
		ALPHA = albedo.a * sample_rgba.a;
		ALPHA_SCISSOR_THRESHOLD = alpha_clip_threshold;// setting this value enabled alpha clip

		//ALPHA_ANTIALIASING_EDGE = 0.12;
		//ALPHA_HASH_SCALE = 1.0;

	}
	//#endif
	//EMISSION = ALBEDO * vec3(sample_ormd[3]);

	// very rough attempt at testing the vertex color masks

	METALLIC = remap(sample_ormd[2], metallic_min, metallic_max);
	ROUGHNESS = remap(sample_ormd[1], roughness_min, roughness_max);
	AO = remap(sample_ormd[0] * COLOR.x, occlusion_min, occlusion_max);

	lowp vec3 normal_map;
	lowp vec3 nor_base = vec3(1.0 - sample_cxhy[1], sample_cxhy[3], 1.0);
	//vec3 nor_base = vec3(0.5, 0.5, 1.0);.

	normal_map = nor_base;

	NORMAL_MAP = normal_map;
	NORMAL_MAP_DEPTH = normal_scale;

	// Applying UDIM variants
	if (udim_variants) {
		lowp vec3 	udim_variants_base_color_override[5];
		lowp float	udim_variants_roughness_power[5];
		lowp float	udim_variants_metallic_override[5];
		lowp float	udim_variants_normal_map_strength_override[5];

			udim_variants_base_color_override[0] = ALBEDO;
			udim_variants_roughness_power[0] = 1.0;
			udim_variants_metallic_override[0] = METALLIC;
			udim_variants_normal_map_strength_override[0] = NORMAL_MAP_DEPTH;
		//if (udim_variants_active >= 0) {
			udim_variants_base_color_override[1] = udim_variant_1_base_color_override;
			udim_variants_roughness_power[1] = udim_variant_1_roughness_power;
			udim_variants_metallic_override[1] = udim_variant_1_metallic_override;
		 	udim_variants_normal_map_strength_override[1] = udim_variant_1_normal_map_strength_override;
		//}
		if (udim_variants_active >= 1) {
			udim_variants_base_color_override[2] = udim_variant_2_base_color_override;
			udim_variants_roughness_power[2] = udim_variant_2_roughness_power;
			udim_variants_metallic_override[2] = udim_variant_2_metallic_override;
		 	udim_variants_normal_map_strength_override[2] = udim_variant_2_normal_map_strength_override;
		}
		if (udim_variants_active >= 2) {
			udim_variants_base_color_override[3] = udim_variant_3_base_color_override;
			udim_variants_roughness_power[3] = udim_variant_3_roughness_power;
			udim_variants_metallic_override[3] = udim_variant_3_metallic_override;
			udim_variants_normal_map_strength_override[3] = udim_variant_3_normal_map_strength_override;
		}
		if (udim_variants_active >= 3) {
			udim_variants_base_color_override[4] = udim_variant_4_base_color_override;
			udim_variants_roughness_power[4] = udim_variant_4_roughness_power;
			udim_variants_metallic_override[4] = udim_variant_4_metallic_override;
			udim_variants_normal_map_strength_override[4] = udim_variant_4_normal_map_strength_override;
		}

		lowp vec2 udim_uv = uvs[udim_variants_uv_channel];
		lowp int udim = int(ceil(length(udim_uv * vec2(udim_variants_direction)) / 1.0)) - 1;
		// for udims that are out of usable range we sample the variant 0 (base material) instead
		if (udim > udim_variants_active) {
			udim = 0;
		}

		ALBEDO = udim_variants_base_color_override[udim];
		ROUGHNESS = pow(ROUGHNESS, udim_variants_roughness_power[udim]);
		METALLIC *= udim_variants_metallic_override[udim];
		NORMAL_MAP_DEPTH *= udim_variants_normal_map_strength_override[udim];
	}

	//AO_LIGHT_AFFECT = 1.0;
	//ALBEDO = COLOR.rgb; //vec3(UV3, 1); //vec3(0.18);0.125
	//ROUGHNESS = 0.5;
	//METALLIC = 0.0;
	//ALPHA_ANTIALIASING_EDGE

	lowp float CURVATURE = sample_cxhy[0] * 2.0 - 1.0; // negative is cavity, positive is edge

	//if (shape_decals) {
		//CURVATURE += sample_shape_decals_cxhy[0] * 2.0 - 1.0;
		//AO *= min(sample_shape_decals_cxhy[0] * 2.0, 1.0); // range 0.0 - 0.5 is AO, stuff above is edge wear
	//}

	if (edge_effects) {
		CURVATURE += sample_edge_effects_cxhy[0] * 2.0 - 1.0;
		//aAO *= min(sample_edge_effects_cxhy[0] * 2.0, 1.0); // range 0.0 - 0.5 is AO, stuff above is edge wear
	}

	// NORMAL MAP OVERLAY
	lowp vec3 nor_overlay;

	//if (shape_decals && false) {
		//nor_overlay = vec3(1.0 - sample_shape_decals_cxhy[1], sample_shape_decals_cxhy[3], 1.0);
		//normal_map = normal_map_blend(nor_overlay, normal_map, 1.0);
	//}
	lowp float ANGLE = remap(COLOR.b, -1.75, 1.75); //pow(COLOR.b, 2.4);
	if (edge_effects) {
		nor_overlay = vec3(1.0 - sample_edge_effects_cxhy[1], sample_edge_effects_cxhy[3], 0.0);
		nor_overlay = mix(normal_map, nor_overlay, ANGLE);
		normal_map = normal_map_blend(nor_overlay, normal_map, 1.0);
	}

	NORMAL_MAP = normal_map;

	//ROUGHNESS = clamp(ROUGHNESS - (CURVATURE),0,1);

	lowp float MASK_EDGE = 0.0;
	lowp float MASK_WEAR = 0.0;
	lowp float MASK_DIRT = 0.0;
	lowp float MASK_DUST = 0.0;


	// EDGE MASK
	// base_material curvature
	MASK_EDGE += clamp(0.0,1.0, (sample_cxhy[0] - 0.5) * 2.0);

	// vcolor curvature
	MASK_EDGE += pow(clamp(COLOR[1] - 0.5, 0.001, 1.0), edge_wear_mask_mesh_curvature_power);

	// vcolor AO
	MASK_EDGE -= pow(clamp(0.0, 1.0, 1.0 - COLOR[0]), edge_wear_mask_mesh_occlusion_power);

	// bevel atlas curvature
	if (edge_effects) {
		MASK_EDGE += pow(clamp(0.0, 1.0, sample_edge_effects_cxhy[0] * 2.0 - 1.0), edge_wear_mask_edge_effects_power);
	}

	// scratches
	MASK_EDGE += sample_effect_masks[0] * edge_wear_mask_scratches_amount;

	// world noise
	MASK_EDGE += remap(sample_world_noise[edge_wear_mask_world_noise_channel], -1, 1) * edge_wear_mask_world_noise_amount;

	MASK_EDGE = clamp(0.0, 1.0, MASK_EDGE);
	MASK_EDGE += edge_wear_mask_bias;
	MASK_EDGE = pow(MASK_EDGE, edge_wear_mask_power);
	MASK_EDGE = smoothstep(-0.05, 1.0, MASK_EDGE);

	//preview = vec3(MASK_EDGE);
	//preview = sample_world_noise.rgb;
	//preview = ALBEDO;
	//use_preview = true;


	// APPLYING OVERLAY LAYERS
	if ( overlay_layers ){
		// including "base layer" we're couinting 5, hence the size of the arrays
		lowp vec4 sample_overlay_layers_rgba[4];
		lowp vec4 sample_overlay_layers_ormd[4];

		sample_overlay_layers_rgba[0] = texture(overlay_layer_1_rgba, uvs[overlay_layer_1_uv_channel]);
		sample_overlay_layers_ormd[0] = texture(overlay_layer_1_ormd, uvs[overlay_layer_1_uv_channel]);

		lowp float layer_1_alpha = sample_overlay_layers_rgba[0].a + overlay_layer_1_alpha_bias - MASK_EDGE;
		layer_1_alpha = clamp(smoothstep(0.5 - (overlay_layer_1_alpha_range / 2.0), 0.5 + (overlay_layer_1_alpha_range / 2.0), layer_1_alpha), 0, 1);
		ALBEDO = mix(ALBEDO, sample_overlay_layers_rgba[0].rgb * overlay_layer_1_tint, layer_1_alpha);

		if (overlay_layers_active >= 1) {
			sample_overlay_layers_rgba[1] = texture(overlay_layer_2_rgba, uvs[overlay_layer_2_uv_channel]);
			sample_overlay_layers_ormd[1] = texture(overlay_layer_2_ormd, uvs[overlay_layer_2_uv_channel]);

			lowp float layer_2_alpha = sample_overlay_layers_rgba[1].a + overlay_layer_2_alpha_bias - MASK_EDGE;
			layer_2_alpha = clamp(smoothstep(0.5 - (overlay_layer_2_alpha_range / 2.0), 0.5 + (overlay_layer_2_alpha_range / 2.0), layer_2_alpha), 0, 1);
			ALBEDO = mix(ALBEDO, sample_overlay_layers_rgba[1].rgb * overlay_layer_2_tint, layer_2_alpha);
		}

		if (overlay_layers_active >= 2) {
			sample_overlay_layers_rgba[2] = texture(overlay_layer_3_rgba, uvs[overlay_layer_3_uv_channel]);
			sample_overlay_layers_ormd[2] = texture(overlay_layer_3_ormd, uvs[overlay_layer_3_uv_channel]);

			lowp float layer_3_alpha = sample_overlay_layers_rgba[2].a + overlay_layer_3_alpha_bias - MASK_EDGE;
			layer_3_alpha = clamp(smoothstep(0.5 - (overlay_layer_3_alpha_range / 2.0), 0.5 + (overlay_layer_3_alpha_range / 2.0), layer_3_alpha), 0, 1);
			ALBEDO = mix(ALBEDO, sample_overlay_layers_rgba[2].rgb * overlay_layer_3_tint, layer_3_alpha);
		}

		if (overlay_layers_active >= 3) {
			sample_overlay_layers_rgba[3] = texture(overlay_layer_4_rgba, uvs[overlay_layer_4_uv_channel]);
			sample_overlay_layers_ormd[3] = texture(overlay_layer_4_ormd, uvs[overlay_layer_4_uv_channel]);

			lowp float layer_4_alpha = sample_overlay_layers_rgba[3].a + overlay_layer_4_alpha_bias - MASK_EDGE;
			layer_4_alpha = clamp(smoothstep(0.5 - (overlay_layer_4_alpha_range / 2.0), 0.5 + (overlay_layer_4_alpha_range / 2.0), layer_4_alpha), 0, 1);
			ALBEDO = mix(ALBEDO, sample_overlay_layers_rgba[3].rgb * overlay_layer_4_tint, layer_4_alpha);
		}
	}



	// APPLYING MASK-BASED EFFECTS

	// EDGE WEAR
	ROUGHNESS = clamp(0.0, 1.0, ROUGHNESS + MASK_EDGE * edge_wear_roughness_amount);
	METALLIC = clamp(0.0, 1.0, METALLIC + MASK_EDGE * edge_wear_metallic_amount);

	if (debug_enabled) {

		if (debug_vertex_colors){
			debug_gamma = 1.0;
			if (debug_vertex_color_channel == -1){
				debug = COLOR.rgb;
			} else {
				debug = vec3(COLOR[debug_vertex_color_channel]);
			}
		// ---
		} else if (debug_world_noise) {
			if (debug_world_noise_channel == -1){
				debug = sample_world_noise.rgb; //, vec3(1,0,1), 1.0 - sample_world_noise.a);
			} else {
				debug = vec3(sample_world_noise[debug_world_noise_channel]);
			}
		// ---
		} else if (debug_uv) {
			debug = vec3(uvs[debug_uv_channel], 0.0);
		// ---
		} else if (debug_edge_mask) {
			debug = vec3(MASK_EDGE);
		// ---
		} else if (debug_wear_mask) {
			debug = vec3(MASK_WEAR);
		// ---
		} else if (debug_dirt_mask) {
			debug = vec3(MASK_DIRT);
		// ---
		} else if (debug_dust_mask) {
			debug = vec3(MASK_DUST);
		// ---
		} else {
			// ANIMATED GREEN/FUSHSIA PATTERN
			debug = pow(mix(vec3(1,0,1), vec3(0,1,0), smoothstep(0.3, 0.7, sin(TIME * 4.0 + (SCREEN_UV.y - 0.1 / (FRAGCOORD.z * 16.0)) * 16.0 ) /2.0 + 0.5)), vec3(0.5));
		}
	}

	// DIRT
	//DIRT_MASK
	if (debug_enabled) {
		ALBEDO = vec3(0);
		SPECULAR = 0.0;
		AO = 0.0;
		IRRADIANCE = vec4(0.0);
		RADIANCE = vec4(0.0);
		NORMAL_MAP_DEPTH = 0.0;
		NORMAL_MAP = vec3(0.5,0.5,1.0);
		ROUGHNESS = 1.0;
		METALLIC = 0.0;
		ALPHA = 1.0;
		EMISSION = clamp(pow(debug, vec3(debug_gamma)), vec3(0), vec3(1));
	}
}

//void light() {
	// Called for every pixel for every light affecting the material.
	// Uncomment to replace the default light processing function with this one.
//}
