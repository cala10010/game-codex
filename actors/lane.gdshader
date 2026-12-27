shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec2 start;
uniform vec2 finish;
uniform float radius;
uniform float stage;
uniform bool charge;
varying vec2 deck;

void vertex(){
	deck=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}

void fragment(){
	// Wet warning paint in stable 4 cm texels. The mesh cuts off at the rail.
	vec2 dir=finish-start;
	float span=length(dir);
	dir=span>.0001 ? dir/span : vec2(1.,0.);
	vec2 p=(floor(deck*25.)+.5)/25.-start;
	float u=dot(p,dir);
	float v=abs(dot(p,vec2(-dir.y,dir.x)));
	float dist=length(vec2(u-clamp(u,0.,span),v));
	if(dist>radius)discard;
	float heat=charge ? 1. : smoothstep(.25,.96,stage);
	vec3 paint=mix(vec3(1.,.52,.13),vec3(1.,.21,.09),heat);
	vec3 light=vec3(1.,.89,.52);
	float k=radius-dist;
	float strength=.26+.09*heat+.18*(1.-smoothstep(.0,.32,k));
	vec3 ink=paint*vec3(.89,.55,.41);
	if(k<.075){
		ink=paint;
		strength=.88;
	}else if(k<.15){
		ink=vec3(.19,.09,.09);
		strength=.54;
	}else if(k<.23 && fract((u-v)*2.4)<.47){
		ink=mix(paint,light,.4);
		strength=.76;
	}
	if(u>=0. && u<=span && v<=.31){
		float tip=mod(u+.73*v+.44,.75);
		if(tip<.15){
			ink=charge || u<=stage*span ? light : paint;
			strength=.94;
		}
	}
	if(!charge && abs(u-stage*span)<.075 && v<radius-.05){
		ink=light;
		strength=.88;
	}
	ALBEDO=ink;
	ALPHA=strength;
}
