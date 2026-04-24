// Liblast Ubershader created by unfa.
// Thanks to Yo Soy Freeman for bringing me a lot of inspiration and helping prototype this thing.

shader_type spatial;
render_mode blend_mix, cull_back, diffuse_burley, specular_schlick_ggx; //, alpha_to_coverage_and_one;

group_uniforms Base;
// Base material. This defines the most
group_uniforms Base.Textures;
uniform lowp int texture_base_uv_channel : hint_range(0,5) = 0;
uniform lowp vec2 texture_base_uv_scale = vec2(1.0, 1.0);
uniform lowp vec2 texture_base_uv_offset = vec2(0.0, 0.0);
uniform lowp sampler2D texture_base_rgba : source_color,	hint_default_white, filter_linear_mipmap,				repeat_enable;
uniform lowp sampler2D texture_base_ormd : 					hint_default_white, filter_linear_mipmap,				repeat_enable;
// using anisotropic sampling for just the CXHY map gives a big visual improvement
uniform mediump sampler2D texture_base_cxhy : 				hint_default_white, filter_linear_mipmap_anisotropic,	repeat_enable;
//uniform bool texture_base_use_single_map = false; // standard materials would use 3 textures (RGBA + ORMD + CXHY) but osme materials may use a single CXOY texture instead
//uniform mediump sampler2D texture_base_cxoy : 				hint_default_white, filter_linear_mipmap_anisotropic,	repeat_enable;
group_uniforms;

group_uniforms Base.Parameters;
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

uniform lowp float height_scale : hint_range(-16,16) = 1.0;
uniform lowp float height_offset : hint_range(-1,1) = 0.0;
uniform bool normal_enabled = true;
uniform lowp float normal_scale : hint_range(-16,16) = 1.0;
uniform bool no_distress = false;
group_uniforms;

group_uniforms Detail;
// This is a 2nd material that is overlaid atop Base. The two can be used to mix a tiling material like concrete, diamond plate, rock etc with a fake bevel atlas
// Note that detail layer can be overriden and disabled with a global uniform to reduce rendering cost.
// As such, you must decide which material (Base or Detail) is more important to preserve for low-end hardware
uniform bool detail_enabled = false;
group_uniforms Detail.Textures;
uniform lowp int texture_detail_uv_channel : hint_range(0,5) = 2;
uniform lowp vec2 texture_detail_uv_scale = vec2(1.0, 1.0);
uniform lowp vec2 texture_detail_uv_offset = vec2(0.0, 0.0);
uniform mediump sampler2D texture_detail_rgba : source_color, 	hint_default_white, filter_linear_mipmap,			repeat_enable;
uniform mediump sampler2D texture_detail_ormd : 				hint_default_white, filter_linear_mipmap,			repeat_enable;
uniform mediump sampler2D texture_detail_cxhy : 				hint_default_white, filter_linear_mipmap_anisotropic,repeat_enable;
group_uniforms;

group_uniforms Detail.Parameters;

uniform lowp float detail_roughness_amount : hint_range(-1.0, 1.0) = 0.5;
uniform lowp float detail_roughness_power : hint_range(0.01, 10.0, 0.01) = 1.0;

uniform lowp float detail_metallic_amount : hint_range(-1.0, 1.0) = 0.5;
uniform lowp float detail_metallic_power : hint_range(0.01, 10.0, 0.01) = 1.0;

uniform lowp float detail_occlusion_amount : hint_range(0, 2.0, 0.01) = 0.5;
//uniform lowp float detail_occlusion_max : hint_range(-1.0, 1.0) = 0.5;

uniform lowp float detail_emission_energy_min : hint_range(0.0, 16.0) = 0.0;
uniform lowp float detail_emission_energy_max : hint_range(0.0, 16.0) = 0.0;

uniform lowp float detail_data_distress_amount : hint_range(-1.0, 1.0) = -0.5; // how much does detail ORMD fourth channel affect distress masks
uniform lowp float detail_data_distress_power : hint_range(0.01, 10.0, 0.01) = 1.0;

uniform bool detail_normal_enabled = false;
uniform lowp float detail_normal_scale : hint_range(-2,2, 0.01) = 1.0;

//uniform lowp float detail_height_scale : hint_range(-16,16) = 1.0;
//uniform lowp float detail_height_offset : hint_range(-1,1) = 0.0;
//uniform lowp float detail_normal_scale : hint_range(-16,16) = 1.0;


group_uniforms Geometry;
group_uniforms Geometry.VertexColors;
uniform lowp float vertex_color_r_to_ao : hint_range(0.0, 1.0, 0.05) = 1.0;
uniform lowp float vertex_color_g_to_ao : hint_range(0.0, 1.0, 0.05) = 1.0;
uniform lowp float vertex_color_b_to_curvature : hint_range(0.0, 1.0, 0.05) = 1.0;
group_uniforms Geometry.Curvature;
uniform bool base_normal_scale_with_curvature = false;
uniform lowp float base_normal_scale_with_curvature_factor : hint_range(0.0 ,4.0) = 1.75; // I used to use 1.75 in here, but maybe 2.0 will work better (- unfa 2026-04-08)
uniform bool detail_normal_scale_with_curvature = true;
uniform lowp float detail_normal_scale_with_curvature_factor : hint_range(0.0 ,4.0) = 1.75; // I used to use 1.75 in here, but maybe 2.0 will work better (- unfa 2026-04-08)
group_uniforms;

group_uniforms Distress;
group_uniforms Distress.Textures;
uniform lowp sampler2D texture_distress_masks : hint_default_transparent, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp int texture_distress_masks_uv_channel : hint_range(0,5) = 0;
uniform lowp float texture_distress_masks_uv_scale : hint_range(0.01, 8.0) = 1.0;
uniform lowp vec2 texture_distress_masks_uv_offset = vec2(0.0, 0.0);

group_uniforms ProceduralMasks.WorldNoise;
uniform bool world_noise_enabled = true;
instance uniform bool dynamic_object = false; // enable for models that are supposed to move around to prevent textures from sliding
instance uniform lowp vec3 dynamic_object_texture_offset = vec3(0.0);
global uniform lowp sampler3D world_noise : hint_default_transparent, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp vec3 texture_world_noise_uvw_scale = vec3(0.1);
//instance uniform lowp vec3 texture_world_noise_uvw_offset = vec3(0.0);
group_uniforms ProceduralEffects.Damage;
group_uniforms ProceduralEffects.DamageMask;
uniform lowp float damage_mask_power : hint_range(0.0, 4.0) = 1.0;
uniform lowp float damage_mask_bias : hint_range(-1.0, 1.0) = 0.0;
uniform lowp float damage_mask_mesh_curvature_power : hint_range(0.0, 4.0) = 2.0;
uniform lowp float damage_mask_mesh_occlusion_power : hint_range(0.0, 4.0) = 1.5;
uniform lowp float damage_MASK_DAMAGE_effects_power  : hint_range(0.0, 4.0) = 1.0;
uniform lowp float damage_mask_distress_amount : hint_range(0.0, 4.0) = 1.0;
uniform lowp int damage_mask_distress_channel : hint_range(0, 3, 1) = 1;
uniform lowp float damage_mask_world_noise_amount : hint_range(-4.0, 4.0, 0.05) = 2.0;
uniform lowp int damage_mask_world_noise_channel : hint_range(0,2,1) = 0;

group_uniforms ProceduralEffects.Damage;
uniform lowp float damage_amount : hint_range(-1.0, 2.0) = 0.5;
//uniform lowp float damage_metallic_amount : hint_range(-2.0, 2.0) = 0.0;
group_uniforms;

group_uniforms ProceduralEffects.Wear;
uniform lowp float wear_amount : hint_range(-2.0, 2.0) = 0.5;
uniform lowp float wear_roughness_bias : hint_range(-2.0, 2.0) = 0.5;


group_uniforms ProceduralEffects.Dirt;
uniform lowp float dirt_amount : hint_range(-1.0, 2.0) = 0.5;
uniform lowp float dirt_softness : hint_range(0.0, 2.0) = 0.5;
uniform lowp vec3 dirt_color : source_color = vec3(0.18);

instance uniform lowp float dirt_amount_offset : hint_range(-2.0, 2.0) = 0.0;
instance uniform lowp vec4 dirt_color_override : source_color = vec4(0.0);


group_uniforms ProceduralEffects.Dust;
uniform lowp float dust_amount : hint_range(-1.0, 2.0) = 0.5;
uniform lowp float dust_softness : hint_range(0.0, 2.0) = 1.0;
uniform lowp vec3 dust_color : source_color = vec3(0.5);

instance uniform lowp float dust_amount_offset : hint_range(-2.0, 2.0) = 0.0;
instance uniform lowp vec4 dust_color_override : source_color = vec4(0.0);

group_uniforms UdimVariants;
uniform bool udim_variants = false;
uniform lowp int  udim_variants_active : hint_range(0,4) = 0;
uniform lowp int udim_variants_uv_channel : hint_range(0,5) = 1;
uniform lowp ivec2 udim_variants_direction = ivec2(1,0);

group_uniforms UdimVariants.Variant1;
uniform lowp vec3  	  udim_variant_1_base_color_override : source_color = vec3(1.0);
uniform lowp float	  udim_variant_1_roughness_bias : hint_range(-1,1) = 0.0;
uniform lowp float	  udim_variant_1_metallic : hint_range(0,1) = 0.0;
uniform lowp float	  udim_variant_1_normal_map_strength_override : hint_range(0,4) = 1.0;
uniform bool		  udim_variant_1_detail_enabled = true;
uniform bool		  udim_variant_1_no_distress = false;
group_uniforms;
group_uniforms UdimVariants.Variant2;
uniform lowp vec3  	  udim_variant_2_base_color_override : source_color = vec3(1.0);
uniform lowp float	  udim_variant_2_roughness_bias : hint_range(-1,1) = 0.0;
uniform lowp float	  udim_variant_2_metallic : hint_range(0,1) = 0.0;
uniform lowp float	  udim_variant_2_normal_map_strength_override : hint_range(0,4) = 1.0;
uniform bool		  udim_variant_2_detail_enabled = true;
uniform bool		  udim_variant_2_no_distress = false;
group_uniforms;
group_uniforms UdimVariants.Variant3;
uniform lowp vec3 	  udim_variant_3_base_color_override : source_color = vec3(1.0);
uniform lowp float	  udim_variant_3_roughness_bias : hint_range(-1,1) = 0.0;
uniform lowp float	  udim_variant_3_metallic : hint_range(0,1) = 0.0;
uniform lowp float	  udim_variant_3_normal_map_strength_override : hint_range(0,4) = 1.0;
uniform bool		  udim_variant_3_detail_enabled = true;
uniform bool		  udim_variant_3_no_distress = false;
group_uniforms;
group_uniforms UdimVariants.Variant4;
uniform lowp vec3	  udim_variant_4_base_color_override : source_color = vec3(1.0);
uniform lowp float	  udim_variant_4_roughness_bias : hint_range(-1,1) = 0.0;
uniform lowp float	  udim_variant_4_metallic : hint_range(0,1) = 0.0;
uniform lowp float	  udim_variant_4_normal_map_strength_override : hint_range(0,4) = 1.0;
uniform bool		  udim_variant_4_detail_enabled = true;
uniform bool		  udim_variant_4_no_distress = false;

group_uniforms;

group_uniforms InstanceVariantColorOverrides;
instance uniform lowp vec4	  instance_udim_variant_1_base_color_override : source_color = vec4(0.0);
instance uniform lowp vec4	  instance_udim_variant_2_base_color_override : source_color = vec4(0.0);
instance uniform lowp vec4	  instance_udim_variant_3_base_color_override : source_color = vec4(0.0);
instance uniform lowp vec4	  instance_udim_variant_4_base_color_override : source_color = vec4(0.0);

group_uniforms OverlayLayers;
uniform bool overlay_layers = false;
uniform lowp int  overlay_layers_active : hint_range(0,3) = 0;

group_uniforms OverlayLayers.Layer1;
uniform lowp sampler2D overlay_layer_1_rgba : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp sampler2D overlay_layer_1_ormd : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp int	  overlay_layer_1_uv_channel : hint_range(0,5) = 2;
uniform lowp float	  overlay_layer_1_alpha_range : hint_range(0.01, 2.0, 0.01) = 0.01; // for textures using alpha as SDF this should be kept as low as possible
uniform lowp float	  overlay_layer_1_alpha_bias : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform lowp vec3	  overlay_layer_1_tint : source_color = vec3(1.0);
uniform lowp float	  overlay_layer_1_roughness : hint_range(0,1) = 0.5;
uniform lowp float	  overlay_layer_1_metallic : hint_range(0,1) = 0.0;
uniform lowp float	  overlay_layer_1_normal_map_strength_override : hint_range(0,4) = 1.0;
uniform bool		  overlay_layer_1_vertex_color_mask = false;
uniform lowp int	  overlay_layer_1_vertex_color_mask_channel : hint_range(0, 3, 1) = 0;
uniform lowp float	  overlay_layer_1_vertex_color_mask_amount : hint_range(0.05, 4, 0.05) = 1.0;

group_uniforms;
group_uniforms OverlayLayers.Layer2;
uniform lowp sampler2D overlay_layer_2_rgba : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp sampler2D overlay_layer_2_ormd : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp int	  overlay_layer_2_uv_channel : hint_range(0,5) = 3;
uniform lowp float	  overlay_layer_2_alpha_range : hint_range(0.01, 2.0, 0.01) = 0.01;
uniform lowp float	  overlay_layer_2_alpha_bias : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform lowp vec3  	  overlay_layer_2_tint : source_color = vec3(1.0);
uniform lowp float	  overlay_layer_2_roughness : hint_range(0,1) = 0.5;
uniform lowp float	  overlay_layer_2_metallic : hint_range(0,1) = 0.0;
uniform bool		  overlay_layer_2_is_eraser = false;
uniform bool		  overlay_layer_2_vertex_color_mask = false;
uniform lowp int	  overlay_layer_2_vertex_color_mask_channel : hint_range(0, 3, 1) = 0;
uniform lowp float	  overlay_layer_2_vertex_color_mask_amount : hint_range(0.05, 4, 0.05) = 1.0;

group_uniforms;
group_uniforms OverlayLayers.Layer3;
uniform lowp sampler2D overlay_layer_3_rgba : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp sampler2D overlay_layer_3_ormd : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp int	  overlay_layer_3_uv_channel : hint_range(0,5) = 4;
uniform lowp float	  overlay_layer_3_alpha_range : hint_range(0.01, 2.0, 0.01) = 0.01;
uniform lowp float	  overlay_layer_3_alpha_bias : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform lowp vec3  	  overlay_layer_3_tint : source_color = vec3(1.0);
uniform lowp float	  overlay_layer_3_roughness : hint_range(0,1) = 0.5;
uniform lowp float	  overlay_layer_3_metallic : hint_range(0,1) = 0.0;
uniform bool		  overlay_layer_3_is_eraser = false;
uniform bool		  overlay_layer_3_vertex_color_mask = false;
uniform lowp int	  overlay_layer_3_vertex_color_mask_channel : hint_range(0, 3, 1) = 0;
uniform lowp float	  overlay_layer_3_vertex_color_mask_amount : hint_range(0.05, 4, 0.05) = 1.0;

group_uniforms;
group_uniforms OverlayLayers.Layer4;
uniform lowp sampler2D overlay_layer_4_rgba : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp sampler2D overlay_layer_4_ormd : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform lowp int	  overlay_layer_4_uv_channel : hint_range(0,5) = 5;
uniform lowp float	  overlay_layer_4_alpha_range : hint_range(0.01, 2.0, 0.01) = 0.01;
uniform lowp float	  overlay_layer_4_alpha_bias : hint_range(-1.0, 1.0, 0.01) = 0.0;
uniform lowp vec3	  overlay_layer_4_tint : source_color = vec3(1.0);
uniform lowp float	  overlay_layer_4_roughness : hint_range(0,1) = 0.5;
uniform lowp float	  overlay_layer_4_metallic : hint_range(0,1) = 0.0;
uniform bool		  overlay_layer_4_is_eraser = false;
uniform bool		  overlay_layer_4_vertex_color_mask = false;
uniform lowp int	  overlay_layer_4_vertex_color_mask_channel : hint_range(0, 3, 1) = 0;
uniform lowp float    overlay_layer_4_vertex_color_mask_amount : hint_range(0.05, 4, 0.05) = 1.0;
group_uniforms;

group_uniforms InstanceOverlayTintOverrides;
instance uniform lowp vec4	  instance_overlay_1_tint_override : source_color = vec4(0.0);
instance uniform lowp vec4	  instance_overlay_2_tint_override : source_color = vec4(0.0);
instance uniform lowp vec4	  instance_overlay_3_tint_override : source_color = vec4(0.0);
instance uniform lowp vec4	  instance_overlay_4_tint_override : source_color = vec4(0.0);



group_uniforms HeightMapping;
uniform bool height_mapping = false;
uniform bool deep_parallax = false;

uniform lowp int heightmap_min_layers : hint_range(1, 64) = 8;
uniform lowp int heightmap_max_layers : hint_range(1, 64) = 32;
uniform lowp ivec2 heightmap_flip = ivec2(1,1);
group_uniforms;

group_uniforms LevelOfDetail_EXPERIMENTAL;
//uniform lowp float lod_min = 0.0;
//uniform lowp float lod_max = 10.0;
//uniform lowp float lod_bias = 0.0;
instance uniform lowp float lod : hint_range(0.0, 10.0, 0.0125) = 0.0;
group_uniforms;

group_uniforms Fidelity;
global uniform lowp int min_lod = 0;
global uniform bool use_detail = true;
global uniform bool use_distress = true;
global uniform bool use_height_mapping = true;
global uniform bool use_normal_mapping = true;
global uniform bool use_world_noise = true;
global uniform bool use_minimum_complexity = false;
group_uniforms;

group_uniforms Debug;
uniform bool debug_enabled = false;
uniform bool debug_vertex_colors = false;
uniform lowp int debug_vertex_color_channel : hint_range(-1,3) = -1;
uniform bool debug_uv = false;
uniform lowp int debug_uv_channel : hint_range(0,4) = 0;
uniform bool debug_normal_map = false;
uniform bool debug_normal_map_depth = false;
uniform bool debug_normal = false;
uniform bool debug_tangent = false;
uniform bool debug_binormal = false;
uniform bool debug_world_noise = false;
uniform lowp int debug_world_noise_channel : hint_range(-1,2) = -1;
uniform bool debug_base_color = false;
uniform bool debug_metallic = false;
uniform bool debug_roughness = false;
uniform bool debug_ambient_occlusion = false;
uniform bool debug_curvature = false;
uniform bool debug_angle = false;
//uniform bool debug_height = false;
uniform bool debug_damage_mask = false;
uniform bool debug_wear_mask = false;
uniform bool debug_dirt_mask = false;
uniform bool debug_dust_mask = false;
group_uniforms;

varying mediump vec2 UV3;
varying mediump vec2 UV4;
varying mediump vec2 UV5;
varying mediump vec2 UV6;
varying mediump vec4 C2;
varying mediump vec4 C3;
varying mediump vec4 IC;


void vertex() {
	UV3 = CUSTOM0.xy;
	UV4 = CUSTOM0.zw;
	UV5 = CUSTOM1.xy;
	UV6 = CUSTOM1.zw;

	C2 = CUSTOM2;
	C3 = CUSTOM3;
	IC = INSTANCE_CUSTOM;
}


// taken from Normal Blend node in Material Maker 1.3 by RodZilla
vec3 normal_map_blend(vec3 n1, vec3 n2, float opacity) {
	vec3 nor = n2 - vec3(0.5);
	nor += (n1 - vec3(0.5) * vec3(opacity));

	return nor + vec3(0.5);
}


float sample_height_texture(vec2 uv) {
	float height = texture(texture_base_cxhy, uv)[2] + height_offset;
	return height;
}


// Remaps a normalized value to a new min-max range (and clips)
float remap(float x, float min_, float max_) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return (x * max_ - min_) + min_;
#else
	return fma(x, max_ - min_, min_);
#endif
}


void fragment() {
	// global override can clamp shader LOD to never go lower than a certain value
	lowp float current_lod = max(lod, float(min_lod));
	vec3 debug; // debug view sink
	float debug_gamma = 2.4; // crudely convert linear color to sRGB
	mediump vec2 uvs[6];

	uvs[0] = UV;
	uvs[1] = UV2; // WARNING - for static geometry UV2 is used for lightmaps by Godot!
	uvs[2] = UV3;
	uvs[3] = UV4;
	uvs[4] = UV5;
	uvs[5] = UV6;

	mediump vec2 base_uv = (uvs[texture_base_uv_channel] + texture_base_uv_offset) * texture_base_uv_scale;
	
	// potato mode
	//if (use_minimum_complexity) {
		//lowp vec4 sample_rgba = texture(texture_base_rgba, base_uv);
		//ALBEDO = sample_rgba.rgb;
		//ALPHA = sample_rgba.a;
	//}

    if (height_mapping && current_lod < 3.0 && use_height_mapping) { // Height Mapping Enabled
		vec3 view_dir = normalize(normalize(-VERTEX + EYE_OFFSET) * mat3(TANGENT * float(heightmap_flip.x), -BINORMAL * float(heightmap_flip.y), NORMAL));
		if (deep_parallax) { // Height Deep Parallax Enabled
			float num_layers = mix(float(heightmap_max_layers), float(heightmap_min_layers), abs(dot(vec3(0.0, 0.0, 1.0), view_dir)));
			float layer_depth = 1.0 / num_layers;
			float current_layer_depth = 0.0;
			vec2 p = view_dir.xy * height_scale * 0.01;
			vec2 delta = p / num_layers;
			vec2 ofs = base_uv;

			float depth = 1.0 - sample_height_texture(ofs);


			//if (detail_enabled) {
				//depth += 1.0 - texture(texture_detail_cxhy, ofs)[2];
			//}
			
			float current_depth = 0.0;
			while (current_depth < depth) {
				ofs -= delta;
				depth = 1.0 - sample_height_texture(ofs);
				current_depth += layer_depth;
			}
			
			vec2 prev_ofs = ofs + delta;
			float after_depth = depth - current_depth;
			float before_depth = (1.0 - sample_height_texture(prev_ofs)) - current_depth + layer_depth;

			float weight = after_depth / (after_depth - before_depth);
			ofs = mix(ofs, prev_ofs, weight);
			base_uv = ofs;
		} else { // Height Deep Parallax: Disabled
			vec3 view_dir = normalize(normalize(-VERTEX + EYE_OFFSET) * mat3(TANGENT * float(heightmap_flip.x), -BINORMAL * float(heightmap_flip.y), NORMAL));
			float depth = 1.0 - sample_height_texture(base_uv);
			vec2 ofs = base_uv - view_dir.xy * depth * height_scale * 0.01;
			base_uv = ofs;
		}
	}

	// sample all base material textures
	lowp vec4 sample_rgba = texture(texture_base_rgba, base_uv);
	lowp vec4 sample_ormd = texture(texture_base_ormd, base_uv);
	lowp vec4 sample_cxhy = texture(texture_base_cxhy, base_uv);

	// select UV channel
	lowp vec2 distress_masks_uv = (uvs[texture_distress_masks_uv_channel] + texture_distress_masks_uv_offset) * texture_distress_masks_uv_scale;
	
	// sample distress masks with WORLD-SPACE offset to break up repetition, but only for static meshes
	if (! dynamic_object) {
		distress_masks_uv -= (NODE_POSITION_WORLD.xy * 3.33) + (NODE_POSITION_WORLD.zz * vec2(1.77, 0.88));
	} else {
		distress_masks_uv -= dynamic_object_texture_offset.xy; // subtract to offset in teh opposite direction from the world noise to avoid corellation
	}
	lowp vec4 sample_distress_masks = texture(texture_distress_masks,  distress_masks_uv);

	lowp vec4 sample_world_noise;

	lowp vec4 sample_detail_rgba = vec4(0.5);
	lowp vec4 sample_detail_ormd = vec4(0.5);
	lowp vec4 sample_detail_cxhy = vec4(0.5);
	if (detail_enabled && use_detail) {
		lowp vec2 detail_uv = (uvs[texture_detail_uv_channel] * texture_detail_uv_scale) + texture_detail_uv_offset;
		sample_detail_rgba = texture(texture_detail_rgba, detail_uv);
		sample_detail_ormd = texture(texture_detail_ormd, detail_uv);
		sample_detail_cxhy = texture(texture_detail_cxhy, detail_uv);
	}

	if (world_noise_enabled && current_lod < 9.0 && use_world_noise) {
		lowp vec3 uvw;
		if (dynamic_object) {
			uvw = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
			uvw = vec3(UV.x, UV.y, (UV.x + UV.y)) * vec3(texture_base_uv_scale, 1.0) + dynamic_object_texture_offset;
		} else {
			// mapping in world space - taken from Godot Docs: https://docs.godotengine.org/en/4.5/tutorials/physics/large_world_coordinates.html#limitations
			uvw = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		}
		//uvw += (MODEL_MATRIX * vec4(texture_world_noise_uvw_offset, world_noise_dynamic_object ? 0.0 : -1.0)).xyz; // applying user-defined per-instance offset
		
		//lowp float texture_world_noise_uvw_scale = 1.0;
		// for testing - enabling the line below helps with balancing the noise to middle grey
		//uvw *= 100000.0;

		/*
		the following 7 samplers should be able to execute in parallel
		because none of them depends on the other
		*/

		//		sampling world noise							applying UI scale					coordinates swizzle		color
		//if (lod >= 9.0) {
			//sample_world_noise = vec4(0.5);
		//}
		if (current_lod < 9.0) {
			lowp vec4 sample_world_noise_1 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 0.02351).zxy) * 	vec4(-0.3,	1.4,	0.2,	1.0);
			sample_world_noise = sample_world_noise_1 * 5.0;
		}
		if (current_lod < 8.0) {
			lowp vec4 sample_world_noise_2 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 0.1032).yzx) * 	vec4(1.3,	-2.0,	-1.0,	1.0);
			sample_world_noise += sample_world_noise_2 * 1.0;
		}
		if (current_lod < 6.0) {
			lowp vec4 sample_world_noise_3 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 0.53).xzy) * 		vec4(1.2,	1.75,	0.5,	1.0);
			sample_world_noise += sample_world_noise_3 * 0.8;
		}
		if (current_lod < 4.0) {
			lowp vec4 sample_world_noise_4 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 1.0).xyz) * 		vec4(1.0,	-.75,	2.2,	1.0);
			lowp vec4 sample_world_noise_5 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 3.1).yxz) * 		vec4(0.7,	-1.5,	-1.0,	1.0);
			sample_world_noise += sample_world_noise_4 * sample_world_noise_5 * 4.0;
		}
		if (current_lod < 2.0) {
			lowp vec4 sample_world_noise_6 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 7.23).xzy) * 		vec4(-0.8,	0.75,	1.4,	1.0);
			lowp vec4 sample_world_noise_7 = texture(world_noise, (uvw * texture_world_noise_uvw_scale * 9.821).zyx) * 		vec4(0.9,	-0.2,	-1.5,	1.0);

			sample_world_noise += (sample_world_noise_6 * sample_world_noise_7 * 2.0) - 0.5;
		}
		if (current_lod < 9.0) {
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

	if (alpha_clip) {
		ALPHA = albedo.a * sample_rgba.a;
		ALPHA_SCISSOR_THRESHOLD = alpha_clip_threshold; // setting this value enablea alpha clip
	}

	if (emission_energy_max > 0.0) {
		EMISSION = ALBEDO * vec3(remap(sample_ormd[3], emission_energy_min, emission_energy_max));
	}

	METALLIC = remap(sample_ormd[2], metallic_min, metallic_max);
	ROUGHNESS = remap(sample_ormd[1], roughness_min, roughness_max);
	
	lowp float vertex_color_ao_component = mix(1.0, COLOR.r, vertex_color_r_to_ao) * mix(1.0, COLOR.g, vertex_color_g_to_ao);
	
	AO = clamp(remap(sample_ormd[0] * pow(vertex_color_ao_component, 1.0 / 2.4), occlusion_min, occlusion_max), 0.0, 1.0);
	
	NORMAL_MAP_DEPTH = normal_scale;
	bool DETAIL = true; // used to mask out UDIM variants that skip detail effects
	bool CLEAN = false; // used to mask out UDIM variants that skip distress effects
	
	// Applying UDIM variants
	if (udim_variants) {
		lowp vec3 	udim_variants_base_color_override[5];
		lowp float	udim_variants_roughness_bias[5];
		lowp float	udim_variants_metallic[5];
		lowp float	udim_variants_normal_map_strength_override[5];
		bool		udim_variants_detail_enabled[5];
		bool		udim_variants_no_distress[5];

		udim_variants_base_color_override[0] = ALBEDO;
		udim_variants_roughness_bias[0] = 0.0;
		udim_variants_metallic[0] = METALLIC;
		udim_variants_normal_map_strength_override[0] = NORMAL_MAP_DEPTH;
		udim_variants_detail_enabled[0] = use_detail;
		udim_variants_no_distress[0] = no_distress;
		//if (udim_variants_active >= 0) {
		udim_variants_base_color_override[1] = udim_variant_1_base_color_override;
		if (instance_udim_variant_1_base_color_override.a > 0.0){
			udim_variants_base_color_override[1] = mix(udim_variants_base_color_override[1], instance_udim_variant_1_base_color_override.rgb, instance_udim_variant_1_base_color_override.a);
		}
		udim_variants_roughness_bias[1] = udim_variant_1_roughness_bias;
		udim_variants_metallic[1] = udim_variant_1_metallic;
	 	udim_variants_normal_map_strength_override[1] = udim_variant_1_normal_map_strength_override;
		udim_variants_detail_enabled[1] = udim_variant_1_detail_enabled;
		udim_variants_no_distress[1] = udim_variant_1_no_distress;

		//}
		if (udim_variants_active >= 1) {
			udim_variants_base_color_override[2] = udim_variant_2_base_color_override;
			// if per-instance color override has alpha above 0, blend it with the material's default for that variant
			if (instance_udim_variant_2_base_color_override.a > 0.0){
				udim_variants_base_color_override[2] = mix(udim_variants_base_color_override[2], instance_udim_variant_2_base_color_override.rgb, instance_udim_variant_2_base_color_override.a);
			}
			udim_variants_roughness_bias[2] = udim_variant_2_roughness_bias;
			udim_variants_metallic[2] = udim_variant_2_metallic;
		 	udim_variants_normal_map_strength_override[2] = udim_variant_2_normal_map_strength_override;
			udim_variants_detail_enabled[2] = udim_variant_2_detail_enabled;
			udim_variants_no_distress[2] = udim_variant_2_no_distress;
		}
		if (udim_variants_active >= 2) {
			udim_variants_base_color_override[3] = udim_variant_3_base_color_override;
			// if per-instance color override has alpha above 0, blend it with the material's default for that variant
			if (instance_udim_variant_3_base_color_override.a > 0.0){
				udim_variants_base_color_override[3] = mix(udim_variants_base_color_override[3], instance_udim_variant_3_base_color_override.rgb, instance_udim_variant_3_base_color_override.a);
			}
			udim_variants_roughness_bias[3] = udim_variant_3_roughness_bias;
			udim_variants_metallic[3] = udim_variant_3_metallic;
			udim_variants_normal_map_strength_override[3] = udim_variant_3_normal_map_strength_override;
			udim_variants_detail_enabled[3] = udim_variant_3_detail_enabled;
			udim_variants_no_distress[3] = udim_variant_3_no_distress;
		}
		if (udim_variants_active >= 3) {
			udim_variants_base_color_override[4] = udim_variant_4_base_color_override;
			if (instance_udim_variant_4_base_color_override.a > 0.0){
				udim_variants_base_color_override[4] = mix(udim_variants_base_color_override[4], instance_udim_variant_4_base_color_override.rgb, instance_udim_variant_4_base_color_override.a);
			}
			udim_variants_roughness_bias[4] = udim_variant_4_roughness_bias;
			udim_variants_metallic[4] = udim_variant_4_metallic;
			udim_variants_normal_map_strength_override[4] = udim_variant_4_normal_map_strength_override;
			udim_variants_detail_enabled[4] = udim_variant_4_detail_enabled;
			udim_variants_no_distress[4] = udim_variant_4_no_distress;
		}

		lowp vec2 udim_uv = uvs[udim_variants_uv_channel];
		lowp int udim = clamp(int(ceil(length(udim_uv * vec2(udim_variants_direction)) / 1.0)) - 1, 0, 4);
		// for udims that are out of usable range we sample the variant 0 (base material) instead
		if (udim > udim_variants_active) {
			udim = 0;
		}

		ALBEDO = udim_variants_base_color_override[udim];
		ROUGHNESS += udim_variants_roughness_bias[udim];
		METALLIC = udim_variants_metallic[udim];	
		NORMAL_MAP_DEPTH *= udim_variants_normal_map_strength_override[udim];
		DETAIL = udim_variants_detail_enabled[udim];
		CLEAN = udim_variants_no_distress[udim];
		
	}

	if (detail_enabled && DETAIL) {
		METALLIC += remap(pow(sample_detail_ormd[2], detail_metallic_power), -1, 1) * detail_metallic_amount;
		ROUGHNESS += remap(pow(sample_detail_ormd[1], detail_roughness_power), -1, 1) * detail_roughness_amount;
	}
	//AO_LIGHT_AFFECT = 1.0;

	lowp float CURVATURE = sample_cxhy[0] * 2.0 - 1.0; // negative is cavity, positive is edge
	
	// HACK
	// for whatever reason in GL_Compatibility renderer, the AO channel seems to be very trashy and
	// it bleeds into albedo completely breaking the scene. This is a workaround that reduces visual impact.
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		AO = 1.0;
	#endif
	// HACK
	

	// VertexColor-encoded GEOMETRY Curvature
	CURVATURE += mix(1.0, pow(COLOR.b, 1.0) * 2.0 - 1.0, vertex_color_b_to_curvature);

	if (detail_enabled && DETAIL) {
		CURVATURE += sample_detail_cxhy[0] * 2.0 - 1.0;
		
		if(detail_emission_energy_max > 0.0) {
			EMISSION += ALBEDO * vec3(remap(sample_detail_ormd[3], detail_emission_energy_min, detail_emission_energy_max));
		}
		//AO *= min(sample_edge_effects_cxoy[0] * 2.0, 1.0); // range 0.0 - 0.5 is AO, stuff above is edge wear
	}

	//////////////////////////////////////////////////////////////////////////////////
	// NORMAL MAP
	vec3 normal_map = vec3(0.5);
	
	if (normal_enabled && use_normal_mapping) {
		normal_map = vec3(sample_cxhy[1], sample_cxhy[3], 1.0);
	}
	
	mediump vec3 nor_detail;
	// Mesh Curvature as stored in Vertex Colors is remapped to a face edge ANGLE
	// This is used to modulate the strength of fake bevels.
	// Otherwise edges joining in at non-right angles don't look seamless, especailly the concave ones
	//mediump float ANGLE = remap(COLOR.b, - base_normal_scale_with_curvature_factor, base_normal_scale_with_curvature_factor); //pow(COLOR.b, 2.4);
	mediump float ANGLE = remap(COLOR.b, -base_normal_scale_with_curvature_factor, base_normal_scale_with_curvature_factor); //pow(COLOR.b, 2.4);
	
	if (base_normal_scale_with_curvature) {
		//NORMAL_MAP_DEPTH *= ANGLE;
		//normal_map = mix(normal_map, vec3(0.5), remap(ANGLE * base_normal_scale_with_curvature_factor, -1.0, 1.0));
		normal_map = ((normal_map - vec3(0.5)) * ANGLE) + vec3(0.5);
	}
	if (detail_enabled && use_detail && DETAIL) {
		// reconstruct detail normal map from CXHY texture
		nor_detail = vec3(sample_detail_cxhy[1], sample_detail_cxhy[3], 0.0);
		if (detail_normal_scale_with_curvature){
			nor_detail = mix(nor_detail, vec3(0.5), ANGLE * detail_normal_scale_with_curvature_factor);
		}
		if (use_normal_mapping && detail_normal_enabled) {
			normal_map += mix(vec3(0.0), nor_detail - vec3(0.5), detail_normal_scale);
		}
		// apply AO from detail
		AO *= mix(1.0, sample_detail_ormd[0], detail_occlusion_amount);
	}
	
	if ((normal_enabled && use_normal_mapping) || (detail_enabled && detail_normal_enabled)) {
		NORMAL_MAP = normal_map;
	}

	//////////////////////////////////////////////////////////////////////////////////


	//// DISTRESS EFFECT MASKS
	lowp float MASK_DAMAGE = 0.0;
	lowp float MASK_WEAR = 0.0;
	lowp float MASK_DIRT = 0.0;
	lowp float MASK_DUST = 0.0;

	// EDGE MASK
	// base_material curvature
	if (use_distress && ! CLEAN) {
		MASK_DAMAGE += clamp(0.0,1.0, (sample_cxhy[0] - 0.5) * 2.0);

		// vcolor curvature
		MASK_DAMAGE += pow(clamp(COLOR[1] - 0.5, 0.001, 1.0), damage_mask_mesh_curvature_power);

		// vcolor AO
		MASK_DAMAGE -= pow(clamp(0.0, 1.0, 1.0 - COLOR[0]), damage_mask_mesh_occlusion_power);

		// detail curvature and grunge
		if (detail_enabled) {
			//MASK_DAMAGE += pow(clamp(0.0, 1.0, sample_detail_cxhy[0] * 2.0 - 1.0), damage_mask_power);
			MASK_DAMAGE += remap(pow(sample_detail_ormd[3], detail_data_distress_power), -1, 1) * detail_data_distress_amount;
		}

		// distress
		MASK_DAMAGE += remap(sample_distress_masks[damage_mask_distress_channel], -1, 1) * damage_mask_distress_amount;

		// world noise
		if (world_noise_enabled) {
			MASK_DAMAGE += remap(sample_world_noise[damage_mask_world_noise_channel], -1, 1) * damage_mask_world_noise_amount;
		}

		MASK_DAMAGE = clamp(0.0, 1.0, MASK_DAMAGE);
		MASK_DAMAGE = pow(MASK_DAMAGE, damage_mask_power);
		MASK_DAMAGE += damage_mask_bias;
		MASK_DAMAGE = smoothstep(-0.05, 1.0, MASK_DAMAGE);

		MASK_WEAR += pow(remap(CURVATURE, -1, 1), 0.5);
		MASK_WEAR *= remap(AO, 0.5, 1.0);
		MASK_WEAR *= remap(sample_distress_masks[1], 0, 1);
		MASK_WEAR *= sample_world_noise[1];
		MASK_WEAR = smoothstep(0.15, 0.75, MASK_WEAR);
		
		MASK_DIRT += 1.0 - AO;
		MASK_DIRT -= pow(1.0 - CURVATURE, 2.0) / 2.0;
		MASK_DIRT *= remap(sample_distress_masks[2], 0, 1);
		MASK_DIRT *= sample_world_noise[2];
		MASK_DIRT = smoothstep(0.5 - dirt_softness / 2.0, 0.5 + dirt_softness / 2.0, MASK_DIRT + dirt_amount + dirt_amount_offset);
		
		MASK_DUST += 1.0 - COLOR.r;
		MASK_DUST -= 0.75 - COLOR.g;
		// world-space normal pointing UP. Dust settles with gravity, slides off of sloped surfaces more
		if (! dynamic_object) { // disabled this for dynamic objects, because as they move the normal would change, causing
			MASK_DUST += dot((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0, 1, 0));
		} else {
			//MASK_DUST += dot(MODEL_NORMAL_MATRIX * NORMAL, vec3(0,1,0));
		}
		// a bit of high-frequency world-noise
		MASK_DUST *= mix(1.0, sample_world_noise[2], 0.25);
		// distress component
		MASK_DUST *= mix(1.0, sample_distress_masks[0], 0.1);
		// pointy bits are usually smoothed out and won't catch as much dust, plus dust can be easily wiped/worn off
		MASK_DUST -= mix(0.0, CURVATURE, 0.5);
		// appllying contrast/gain
		MASK_DUST = smoothstep(0.5 - dust_softness / 2.0, 0.5 + dust_softness / 2.0, MASK_DUST + dust_amount + dust_amount_offset);
		

		//preview = vec3(MASK_DAMAGE);
		//preview = sample_world_noise.rgb;
		//preview = ALBEDO;
		//use_preview = true;
	}

	// APPLYING OVERLAY LAYERS
	if ( overlay_layers ){
		// including "base layer" we're counting 5, hence the size of the arrays
		lowp vec4 sample_overlay_layers_rgba[4];
		lowp vec4 sample_overlay_layers_ormd[4];

		sample_overlay_layers_rgba[0] = texture(overlay_layer_1_rgba, uvs[overlay_layer_1_uv_channel]);
		sample_overlay_layers_ormd[0] = texture(overlay_layer_1_ormd, uvs[overlay_layer_1_uv_channel]);

		lowp float layer_1_alpha = sample_overlay_layers_rgba[0].a + overlay_layer_1_alpha_bias - MASK_DAMAGE;
		layer_1_alpha = clamp(smoothstep(0.5 - (overlay_layer_1_alpha_range / 2.0), 0.5 + (overlay_layer_1_alpha_range / 2.0), layer_1_alpha), 0, 1);
		
		lowp vec3 layer_1_color = sample_overlay_layers_rgba[0].rgb * overlay_layer_1_tint;
		if (instance_overlay_1_tint_override.a > 0.0){
				layer_1_color = mix(layer_1_color, instance_overlay_1_tint_override.rgb, instance_overlay_1_tint_override.a);
		}
		
		ALBEDO = mix(ALBEDO, layer_1_color, layer_1_alpha);
		METALLIC = mix(METALLIC, sample_overlay_layers_ormd[0].b * overlay_layer_1_metallic, layer_1_alpha);
		ROUGHNESS = mix(ROUGHNESS, sample_overlay_layers_ormd[0].g * overlay_layer_1_roughness, layer_1_alpha);

		if (overlay_layers_active >= 1) {
			sample_overlay_layers_rgba[1] = texture(overlay_layer_2_rgba, uvs[overlay_layer_2_uv_channel]);
			sample_overlay_layers_ormd[1] = texture(overlay_layer_2_ormd, uvs[overlay_layer_2_uv_channel]);

			lowp float layer_2_alpha = sample_overlay_layers_rgba[1].a + overlay_layer_2_alpha_bias - MASK_DAMAGE;
			layer_2_alpha = clamp(smoothstep(0.5 - (overlay_layer_2_alpha_range / 2.0), 0.5 + (overlay_layer_2_alpha_range / 2.0), layer_2_alpha), 0, 1);
			
			lowp vec3 layer_2_color = sample_overlay_layers_rgba[1].rgb * overlay_layer_2_tint;
			if (instance_overlay_2_tint_override.a > 0.0){
					layer_2_color = mix(layer_2_color, instance_overlay_2_tint_override.rgb, instance_overlay_2_tint_override.a);
			}
			ALBEDO = mix(ALBEDO, layer_2_color, layer_2_alpha);
		}

		if (overlay_layers_active >= 2) {
			sample_overlay_layers_rgba[2] = texture(overlay_layer_3_rgba, uvs[overlay_layer_3_uv_channel]);
			sample_overlay_layers_ormd[2] = texture(overlay_layer_3_ormd, uvs[overlay_layer_3_uv_channel]);

			lowp float layer_3_alpha = sample_overlay_layers_rgba[2].a + overlay_layer_3_alpha_bias - MASK_DAMAGE;
			layer_3_alpha = clamp(smoothstep(0.5 - (overlay_layer_3_alpha_range / 2.0), 0.5 + (overlay_layer_3_alpha_range / 2.0), layer_3_alpha), 0, 1);
			lowp vec3 layer_3_color = sample_overlay_layers_rgba[2].rgb * overlay_layer_3_tint;
			if (instance_overlay_3_tint_override.a > 0.0){
					layer_3_color = mix(layer_3_color, instance_overlay_3_tint_override.rgb, instance_overlay_3_tint_override.a);
			}
			ALBEDO = mix(ALBEDO, layer_3_color, layer_3_alpha);
		}

		if (overlay_layers_active >= 3) {
			sample_overlay_layers_rgba[3] = texture(overlay_layer_4_rgba, uvs[overlay_layer_4_uv_channel]);
			sample_overlay_layers_ormd[3] = texture(overlay_layer_4_ormd, uvs[overlay_layer_4_uv_channel]);

			lowp float layer_4_alpha = sample_overlay_layers_rgba[3].a + overlay_layer_4_alpha_bias - MASK_DAMAGE;
			layer_4_alpha = clamp(smoothstep(0.5 - (overlay_layer_4_alpha_range / 2.0), 0.5 + (overlay_layer_4_alpha_range / 2.0), layer_4_alpha), 0, 1);
			
			lowp vec3 layer_4_color = sample_overlay_layers_rgba[3].rgb * overlay_layer_4_tint;
			if (instance_overlay_4_tint_override.a > 0.0){
					layer_4_color = mix(layer_4_color, instance_overlay_4_tint_override.rgb, instance_overlay_4_tint_override.a);
			}
			ALBEDO = mix(ALBEDO, layer_4_color, layer_4_alpha);
		}
	}

	// APPLYING MASK-BASED EFFECTS

	// EDGE WEAR
	if (use_distress) {
		ROUGHNESS = clamp(ROUGHNESS + (MASK_WEAR * wear_roughness_bias) + (MASK_DIRT) + (MASK_DUST), 0.0, 1.0);
		METALLIC = clamp(METALLIC - (MASK_DIRT) -  (MASK_DUST * dust_amount * 2.0), 0.0, 1.0);
		ALBEDO = mix(ALBEDO, mix(dirt_color, dirt_color_override.rgb, dirt_color_override.a), MASK_DIRT);
		ALBEDO = mix(ALBEDO, mix(dust_color, dust_color_override.rgb, dust_color_override.a), MASK_DUST);
	}
	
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
		} else if (debug_tangent) {
			debug = vec3(TANGENT);
		// ---
		} else if (debug_binormal) {
			debug = vec3(BINORMAL);
		// ---
		} else if (debug_normal_map) {
			debug = vec3(NORMAL_MAP);
		// ---
		} else if (debug_normal_map_depth) {
			debug = vec3(NORMAL_MAP_DEPTH);
		// ---
		} else if (debug_normal) {
			debug = vec3(NORMAL);
		// ---
		} else if (debug_base_color) {
			debug = vec3(ALBEDO);
		// ---
		} else if (debug_metallic) {
			debug = vec3(METALLIC);
		// ---
		} else if (debug_roughness) {
			debug = vec3(ROUGHNESS);
		// ---
		} else if (debug_ambient_occlusion) {
			debug = vec3(AO);
		// ---
		} else if (debug_curvature) {
			debug = vec3(CURVATURE / 2.0);
		// ---
		} else if (debug_angle) {
			vec3 angle_debug = vec3(abs(ANGLE), clamp(ANGLE, 0, 1), clamp(ANGLE, 0,1));
			debug = angle_debug;
		// ---
		} else if (debug_damage_mask) {
			debug = vec3(MASK_DAMAGE);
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
			debug = pow(mix(vec3(1,0,1), vec3(0,1,0), smoothstep(0.3, 0.7, sin(TIME * 4.0 + (SCREEN_UV.y - 0.1 / (FRAGCOORD.z * 16.0)) * 16.0 ) /2.0 + 0.5)), vec3(0.5)) * 1.1;
		}
	}

	// DIRT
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
