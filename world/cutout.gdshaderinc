uniform sampler2D page : source_color, filter_linear_mipmap;
uniform sampler2D relief_map : filter_linear, repeat_disable;
uniform bool relief_enabled=false;
uniform bool boardwalk=false;
uniform float tile = 1.;
uniform bool clean_alpha = false;
uniform bool span_clip = false;
uniform float animate = 0.;
uniform vec2 anchor;
uniform vec2 extent;
#include "res://world/lamplight.gdshaderinc"
varying vec3 point;
void vertex(){
	// Keep the foot baseline on the deck. Correct only the painted vertical
	// axis of upright cards, leaving floor decals and the survey pass alone.
	vec3 up=normalize(MODEL_MATRIX[1].xyz);
	if(abs(up.y-.848)<.005 && CAMERA_POSITION_WORLD.y<30.){
		vec3 vertical=INV_VIEW_MATRIX[1].xyz;
		VERTEX+=(inverse(mat3(MODEL_MATRIX))*(vertical-up))*length(MODEL_MATRIX[1].xyz)*VERTEX.y;
	}
	point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	if (span_clip && abs(point.x)>7.13)discard;
	vec2 dims = vec2(textureSize(page, 0));
	vec2 uv = UV * dims;
	vec2 local = (uv - anchor) / max(vec2(1.), extent);
	// Undo the painted vanishing point before projecting the deck in 3D.
	if(boardwalk){
		float half_span=mix(783.,842.,local.y);
		uv.x=886.+(local.x*2.-1.)*half_span;
		uv.y=246.+local.y*139.;
	}
	// Vegetation only sways at the tips. Keep the roots fixed.
	if (animate > 0.) {
		uv.x += extent.x * animate * pow(clamp(1. - local.y, 0., 1.), 2.)
			* sin(TIME*1.86 + local.y*2.1 + local.x*.7);
	} else if (animate < 0.) {
		// Machine wings beat symmetrically around the thorax.
		uv.y += extent.y * sin(TIME*23.) * .089 * smoothstep(.07, .45, abs(local.x-.5));
	}
	float lod = max(0., log2(tile) + .04);
	vec2 pad=min(vec2(tile*.65),extent*.48);
	vec2 coord = clamp((floor(uv/tile)+.5)*tile,anchor+pad,anchor+extent-pad)/dims;
	if(boardwalk)coord=(floor(uv/tile)+.5)*tile/dims;
	vec4 texel = textureLod(page, coord, lod);
	vec3 c = texel.rgb;
	if (clean_alpha) {
		if (texel.a < .62) discard;
	} else {
	float spill = min(c.r, c.b) - c.g;
	if (spill > .18 || (c.r > .62 && c.b > .65 && c.g < .39)) discard;
	c.rb -= vec2(max(0., spill - .055)) * .88;
	c.b = min(c.b, max(c.g, c.r) + .31);
	}
	ALBEDO = round(c*42.) / 42. * COLOR.rgb;

if(boardwalk){
		float rim=min(local.y,1.-local.y);
		ALBEDO*=.73+.27*smoothstep(0.,.13,rim);
	}
#ifdef FADE_SPRITE
	// Cut a soft capsule no larger than the walk sprite. A distant
	// survey camera still sees solid architecture on its own pass.
	vec2 relative=(VIEW_MATRIX*vec4(point-anchor_feet,0.)).xy;
	relative.y-=clamp(relative.y,.18,1.29);
	float radius=length(relative*vec2(1.13,1.));
	float local_fade=smoothstep(.38,.93,radius);
	ALPHA=CAMERA_POSITION_WORLD.y>30. ? 1. : mix(opacity,1.,plan_view ? 0. : local_fade);
#endif
	vec3 light=bounce(point);
	if(relief_enabled){
		// XY is the painted facade plane. The face-on component cancels so
		// flat texels keep the original values and painted highlights.
		vec3 normal=normalize(texture(relief_map,coord).rgb*2.-1.);
		vec3 delta=normal-vec3(0.,0.,1.);
		float sun=quay_orbit.x*quay_orbit.w;
		vec3 ray=normalize(vec3(-quay_orbit.y*2.,.62,.73));
		vec3 relief=dot(delta,ray)*sunbeam()*sun*.59;
		for(int i=0;i<light_count;i++){
			vec4 f=fixtures[i];
			vec3 v=(f.xzy-point)/f.w;
			float fall=max(0.,1.-dot(v,v));
			vec3 dir=normalize(vec3(v.xy,max(.17,v.z)));
			relief+=hues[i]*fall*fall*dot(delta,dir)*.65;
		}
		float mask=1.-smoothstep(.55,.94,max(c.r,max(c.g,c.b)));
		ALBEDO*=1.+clamp(relief,vec3(-.41),vec3(.48))*mask;
	}
	ALBEDO=ALBEDO*(vec3(.954,.975,1.)+.19*light)+.045*light;
}
