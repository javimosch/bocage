shader_type spatial;
render_mode cull_disabled;
// For bocage models (.glb): albedo from the vertex colour, and wind from TEXCOORD_0.
// UV.x = how far a vertex sways (0 at the root, 1 at the tips), UV.y = a random number per shape (so neighbours do not sway in step).
// Give a model's material this shader (or copy the two lines you need into your own).

uniform float wind_strength = 0.35;   // metres of sway at weight 1
uniform float wind_speed = 1.3;
uniform vec2 wind_dir = vec2(1.0, 0.35);
uniform float roughness = 0.92;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = sin(TIME * wind_speed + dot(wp.xz, normalize(wind_dir)) * 0.45) * 0.6 + sin(TIME * wind_speed * 2.3 + UV.y * 6.2831) * 0.4;
	float sway = UV.x * UV.x * wind_strength * gust;
	VERTEX.x += wind_dir.x * sway;
	VERTEX.z += wind_dir.y * sway;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = roughness;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
