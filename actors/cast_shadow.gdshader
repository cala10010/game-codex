shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
#include "res://world/lamplight.gdshaderinc"
// A grounded projection of the current animation frame. The heel is fixed.
// The effect is a flat contact shadow on a single walking surface.
uniform sampler2D atlas:filter_linear_mipmap;
uniform vec4 crop;
uniform vec2 footprint;
uniform bool chroma = false;
uniform bool flip = false;
uniform float power = .33;
uniform float opacity = 1.;
varying float dim;
void vertex(){
	vec2 feet = MODEL_MATRIX[3].xz;
	vec2 dir = vec2(.24,.58);
	float strength=.5;
 if(quay_orbit.w>.5){
  float sun=skylight(MODEL_MATRIX[3].xyz);
  dir+=sun*vec2(quay_orbit.y*2.34,1.26);
  strength+=.43*sun;
 }
	for(int i=0;i<light_count;i++){
		vec2 d = feet-fixtures[i].xy;
		float k = max(0.,1.-dot(d,d)/(fixtures[i].w*fixtures[i].w));
		dir += d * k*k*1.42;
		strength+=.39*k;
	}
	float height = (1.-UV.y)*footprint.y;
	vec2 axis = dir / max(.74,length(dir));
	vec2 point = vec2((UV.x-.5)*footprint.x,0.) + axis*height*clamp(length(dir)*.73,.3,.85);
	VERTEX.xz=point;
	dim = min(1.,strength)*(.34+.65*UV.y);
}
void fragment(){
	vec2 size = vec2(textureSize(atlas,0));
	vec2 uv=vec2(flip?1.-UV.x:UV.x,UV.y);
	vec2 texel=crop.xy+crop.zw*uv;
	float tile=max(1.,crop.w/(60.*max(.46,footprint.y)));
	vec4 c=textureLod(atlas,(floor(texel/tile)+.5)*tile/size,log2(tile));
	if(chroma && min(c.r,c.b)-c.g>.16)discard;
	ALBEDO=vec3(.019,.023,.08);
	ALPHA=power*opacity*dim*smoothstep(.36,.88,c.a);
}
