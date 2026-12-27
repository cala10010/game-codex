shader_type spatial;
render_mode unshaded, cull_disabled;
uniform int area;
uniform float sun = 1.;
uniform float drizzle = 0.;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 v){
	vec3 a=fract(vec3(v.xyx)*vec3(.1031,.1030,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float value(vec2 p){
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void fragment(){
	vec2 p=floor(world.xz*23.)/23.;
	float rock = value(p*1.2) * .72 + value(p*4.3)*.28;
	float edge=rock + .12*value(p*10.);
	float forest = value(p*.31+vec2(3.,.4));
	vec3 c;
	if(area==2){
		float water=value(p*vec2(.74,5.2)+vec2(TIME*.39,.1))+ .41*value(vec2(1.44,11.)*p-vec2(TIME*.62,0.));
		c=mix(vec3(.015,.139,.19),vec3(.063,.55,.54),water*.75);
		if(water>1.02)c+=vec3(.21,.34,.33);
		if(water>1.14)c+=vec3(.32,.28,.19);
	}else{
		vec3 dirt=mix(vec3(.30,.22,.19),vec3(.58,.45,.29),floor(edge*5.)*.2);
		vec3 grass=mix(vec3(.043,.209,.195),vec3(.26,.49,.26),floor(edge*6.)*.166);
		grass+=vec3(.07,.03,-.013)*forest;
		float road = area==0 ? -5.86-sin(p.x*.44)*.96 : (area==1 ? 6.25+cos(p.x*.53)*1.18 : .89+cos(p.x*.67)*.52);
		float d=abs(p.y-road);
		if(area!=3){
			float path=min(abs(p.x-10.34),abs(p.x+10.65));
			d = min(d,path*1.44+.16);
		}
		float width=area==3 ? 1.61:1.01;
		float s= d + (edge-.5)*1.62;
		c=mix(dirt,grass,smoothstep(width,width+.34,s));
		if (s>width && value(p*vec2(8.7,4.5))>.73) c+=vec3(.101,.111,.022);
		if (s<width+.047 && edge>.77) c=mix(c,vec3(.62,.62,.50),.51);
		if (area==3) c=mix(c*vec3(1.3,.92,.76),vec3(.88,.65,.27),forest*.23);
		if (area!=3 && forest<.36 && s>width) c=mix(c,vec3(.04,.19,.25),.25*drizzle);
		if(area==4) {
			vec2 q = abs(p-vec2(0.,1.8));
			float rim=max(q.x/11.75,q.y/6.78);
			c=mix(mix(vec3(.22,.35,.23),vec3(.40,.45,.25),floor(rock*3.)*.333),grass,smoothstep(.91,1.05,rim));
			c=mix(c,dirt*.88,smoothstep(1.,1.08,rim)*(1.-smoothstep(1.11,1.26,rim)));
			c*=.86+.30*forest;
		}
		// Slow moving canopy shadows preserve the size of the pixel clusters.
		float shade=value(p*.66+vec2(sin(TIME*.23)*.071,0.))+.42*value(p*1.66);
		c*=mix(.76,1.15,smoothstep(.51,.72,shade));
		c+=vec3(.12,.13,.01)*smoothstep(.89,1.,shade)*sun;
	}
	ALBEDO=c*mix(vec3(.57,.7,.91),vec3(1.03,1.,.96),sun);
}
