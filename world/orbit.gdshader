shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D atlas:source_color,filter_linear_mipmap,repeat_disable;
global uniform vec4 quay_orbit;
void fragment(){
	vec2 size=vec2(textureSize(atlas,0));
	vec2 uv=(floor(UV*size/4.)+.5)*4./size;
	vec4 c=textureLod(atlas,uv,2.);
	float key=min(c.r,c.b)-c.g;
	if(key>.18 || c.a<.55)discard;
	c.rb-=min(c.rb,vec2(max(key-.075,0.))*.84);
	vec3 far_color=mix(vec3(.046,.109,.205),vec3(.18,.28,.43),quay_orbit.x);
	ALBEDO=mix(c.rgb*vec3(.81,.92,1.),far_color,.28);
	// Warm portholes stay legible even in the planet's shadow.
	float porthole=smoothstep(.58,.88,c.r)*smoothstep(.18,.6,c.g);
	ALBEDO+=vec3(.34,.18,.067)*porthole;
}
