shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D sheet : source_color, filter_nearest;
uniform float flash=0.;
uniform float vanish=0.;
uniform bool release=false;
void fragment(){
	vec4 s=textureLod(sheet,UV,0.);
	if(s.a<.58)discard;
	vec2 p=floor(UV*vec2(textureSize(sheet,0))/6.);
	float v=fract(dot(p,vec2(.07143,.618033)));
	if(vanish>0. && v<vanish)discard;
	vec3 body=mix(s.rgb*COLOR.rgb,vec3(.98,.95,.83),flash);
	vec3 edge=release ? vec3(.26,.96,1.) : vec3(1.,.65,.19);
	ALBEDO=vanish>0. && v-vanish<.13 ? edge : body;
}
