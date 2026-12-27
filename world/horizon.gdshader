shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D panorama : source_color, filter_linear_mipmap, repeat_disable;
uniform float clear_air = .88;
uniform bool orbital=false;
void fragment(){
	// Treat distant scenery as a separate focal plane. Sampling across
	// neighboring columns removes the thin alternating bands in the atlas.
	vec2 dx = vec2(1.05 / float(textureSize(panorama,0).x), 0.);
	vec3 mid = textureLod(panorama, UV, clear_air).rgb;
	vec3 side = textureLod(panorama, UV - dx, clear_air).rgb + textureLod(panorama, UV + dx, clear_air).rgb;
	vec3 c = mid * .50 + side * .25;
	c=mix(c, vec3(.21,.30,.43), .034);
	if(orbital)c=mix(c,vec3(.035,.066,.117),smoothstep(.332,.486,UV.y));
	ALBEDO = c * COLOR.rgb;
}
