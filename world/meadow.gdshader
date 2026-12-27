shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://world/terrain.gdshaderinc"
#include "res://world/lamplight.gdshaderinc"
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
	vec2 p=(floor(world.xz*vec2(38.,24.))+.5)/vec2(38.,24.);
	float rock = value(p*1.2) * .72 + value(p*4.3)*.28;
	float edge=rock + .12*value(p*10.);
	float forest = value(p*.31+vec2(3.,.4));
	vec3 c;
	if(area==2 || area==8){
		float water=value(p*vec2(.74,5.2)+vec2(TIME*.39,.1))+ .41*value(vec2(1.44,11.)*p-vec2(TIME*.62,0.));
		c=mix(vec3(.015,.139,.19),vec3(.106,.47,.46),water*.75);
		if(water>1.11)c+=vec3(.21,.34,.33);
		if(water>1.24)c+=vec3(.32,.28,.19);
		if(area==8){
			vec2 d=p+vec2(0.,11.06);
			float shade=1.-smoothstep(.36,1.1,abs(d.y));
			c*=.55+.5*shade;
			c+=vec3(.027,.123,.14)*value(p*vec2(1.8,8.)+vec2(.26*TIME,0.));
			for(int i=0;i<3;i++){
				float phase=TIME*(.54+.11*float(i))+float(i)*2.1;
				vec2 swim=d-vec2(2.08*sin(phase),.43*cos(phase*2.+float(i)));
				float fish=length(swim*vec2(5.9,14.));
				if(fish<1.)c=mix(c,vec3(.95,.52,.18),.79);
				if(fish<.45)c+=vec3(.18,.25,.21);
				float r=length((d+vec2(2.47,.42))*vec2(1.,1.37));
				if(abs(r-fract(TIME*.6+.333*float(i))*.76)<.03)c+=vec3(.28,.47,.44)*max(0.,1.-r*1.4);
			}
		}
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
		float path_mask=1.-smoothstep(width-.04,width+.41,s);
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
			path_mask=smoothstep(.96,1.06,rim)*(1.-smoothstep(1.10,1.24,rim));
		}
		if(area==5 || area==6){
			float low=sin(p.x*.144)*2.5+cos(p.x*.235)*.9-3.4;
			float d1=abs(p.y-(area==5 ? -18.+sin(p.x*.18)*1.9 : 17.+cos(p.x*.13)*2.5));
			float d2=min(abs(p.x+38.),abs(p.x-29.));
			if(abs(p.y)<18.)d1=min(d1,d2*.79);
			path_mask=1.-smoothstep(.95,1.55,d1+(edge-.5)*1.25);
			vec3 ember=mix(vec3(.216,.27,.149),vec3(.512,.419,.175),floor(edge*6.)/6.);
			vec3 fungus=mix(vec3(.061,.195,.21),vec3(.157,.36,.31),floor(edge*5.)/5.);
			vec3 stone=mix(vec3(.169,.158,.207),vec3(.372,.30,.27),floor(edge*5.)/5.);
			float b1=smoothstep(1.,21.,p.x+6.*(forest-.5));
			c=area==5 ? mix(fungus,stone,smoothstep(12.,23.,abs(p.x)+(forest-.5)*7.)) : mix(ember,stone,b1);
			c=mix(c,grass,.55*(1.-smoothstep(3.,6.,abs(p.y-low))));
			c=mix(c,dirt*1.13,1.-smoothstep(1.,1.52,d1+(edge-.5)*1.25));
			if(forest>.62 && edge>.6 && area==6 && p.x<10.) c+=vec3(.18,.06,.012);
			if(area==5 && abs(p.x)<16. && forest>.52 && edge>.651)c+=vec3(.004,.077,.115);
		}
		if(area==7){
			float bank=min(abs(abs(p.x)-8.45),abs(p.y+9.01)+.42);
			bank=min(bank,abs(p.y+13.24)+.33);
			path_mask=1.-smoothstep(.68,1.27,bank+(edge-.5)*1.32);
			c=mix(grass*vec3(.76,.94,1.11),dirt,path_mask);
		}
		vec2 uv=p/vec2(6.42,6.36)+vec2(.11,.35)+.09*vec2(sin(.62*p.y),sin(.51*p.x));
		vec3 leaves=surface(uv,vec2(0.,1.),1.82);
		vec3 stones=surface(uv*1.17,vec2(1.),1.55);
		float shade_leaf=clamp(1.+(luma(leaves)-.36)*1.44,.66,1.33);
		vec3 turf=mix(c,leaves*vec3(.63,.93,1.14)+vec3(.0,.01,.075),area>=4 && area<7?.14:.4);
		vec3 path=mix(c,stones*vec3(.94,.99,1.06),.76);
		c=mix(turf*shade_leaf,path,path_mask);
		// Slow moving canopy shadows preserve the size of the pixel clusters.
		float shade=value(p*.66+vec2(sin(TIME*.23)*.071,0.))+.42*value(p*1.66);
		c*=mix(vec3(.62,.77,.91),vec3(1.09,1.05,.93),smoothstep(.44,.9,shade));
		c+=vec3(.09,.068,.011)*smoothstep(.79,1.16,shade)*sun;
	}
	ALBEDO=bounce(world)*(.11+.43*c)+c*mix(vec3(.57,.7,.91),vec3(1.03,1.,.96),sun);
}
