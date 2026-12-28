shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://world/terrain.gdshaderinc"
#include "res://world/lamplight.gdshaderinc"
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=floor((wp.xz-vec2(150.,0.))*62.)/62.;
	vec3 boards=surface(p/vec2(7.35,6.7),vec2(1.,0.),1.44);
	float aisle=1.-smoothstep(.88,.94,abs(p.x));
	vec3 weave=surface(p*vec2(.75,.61),vec2(0.,1.),2.);
	vec3 c=mix(boards*vec3(.49,.51,.62),vec3(.14,.022,.037)+weave*.13,aisle);
	float braid=abs(abs(p.x)-.81);
	if(braid<.018 || (braid<.057 && mod(p.y*9.,2.)<.67)) c=vec3(.52,.24,.073);
	float x=p.x+quay_orbit.y*(p.y+4.)*1.32;
	float shaft=1.-smoothstep(.74,1.51,abs(x));
	shaft*=smoothstep(.035,.21,abs(x))*(1.-smoothstep(-1.,4.,p.y));
	c+=sunbeam()*shaft*quay_orbit.x*(.16+.7*boards);
	c*=1.-smoothstep(3.3,6.3,abs(p.x))*.85;
	ALBEDO=c+vec3(.015,.021,.04)+bounce(wp)*(.12+c*.64);
}
