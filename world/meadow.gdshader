shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://world/terrain.gdshaderinc"
#include "res://world/rain.gdshaderinc"
#include "res://world/lamplight.gdshaderinc"
uniform int area;
uniform float wake=0.;
uniform sampler2D shore:source_color,filter_linear_mipmap,repeat_disable;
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
		float drift=TIME*.41;
		float swell=value(vec2(p.x*.55+drift,p.y*1.18-drift*.39));
		float water=value(p*vec2(1.25,7.2)+vec2(-drift,swell*.96))+ .44*value(vec2(2.84,14.6)*p+vec2(drift,.2));
		c=mix(vec3(.021,.125,.161),vec3(.088,.379,.385),swell*.67+.27*water);
		float shade=1.-smoothstep(.05,1.54,abs(abs(p.x-.43-.93*sin(p.y*.68))-1.41));
		if(area==2 && p.y>9.1){
			c*=1.-.37*shade;
			c*=1.-.47*(1.-smoothstep(.78,1.92,abs(p.y-15.83)));
			c*=.89+.12*sin(p.x*2.+p.y+drift);
			c+=vec3(.04,.18,.21)*smoothstep(.53,.96,water)*(1.-shade);
		}
		if(water>1.09)c+=vec3(.17,.26,.24)*smoothstep(1.09,1.28,water);
		if(water>1.24)c+=vec3(.19,.19,.11);
		if(area==8){
			vec2 d=p+vec2(0.,11.06);
			float shade=1.-smoothstep(.36,1.1,abs(d.y));
			c*=.55+.5*shade;
			c+=vec3(.027,.123,.14)*value(p*vec2(1.8,8.)+vec2(.26*TIME,0.));
			for(int i=0;i<3;i++){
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
	if(area==9){
		vec2 uv=(p-vec2(-18.42,9.95))/vec2(36.84,12.05);
		uv.y+=.091*exp(-pow(abs(p.x)*.3,2.))*sin(uv.y*3.14);
		c=textureLod(shore,uv,.38).rgb*vec3(.84,.92,1.1);
		float shade=value(p*.39+vec2(sin(TIME*.24)*.12,.09));
		c*=mix(vec3(.65,.84,1.),vec3(1.13,1.08,.97),smoothstep(.29,.8,shade));
		c+=vec3(.06,.03,.019)*smoothstep(.75,1.03,shade)*sun;
		c+=vec3(.042,.062,.08)*(1.-sun)+vec3(.02,.048,.022);
		// Runoff only collects in low patches. Let the two bridge lights break
		// across their own pools instead of adding a full-screen gloss.
		float landing=abs(abs(p.x+.44)-2.78);
		c*=1.-.34*(1.-smoothstep(.1,.66,landing))*(1.-smoothstep(1.26,1.64,abs(p.y-15.61)));
		float puddles=drizzle*smoothstep(.46,.77,forest*.82+rock*.18);
		float shimmer=value(p*vec2(1.19,9.1)+vec2(.08*TIME,.21*TIME));
		vec2 from_lamp=vec2(abs(abs(p.x+.44)-2.58),p.y-14.21);
		float band=1.-smoothstep(.12,.8,from_lamp.x+abs(shimmer-.5)*.6);
		float glimmer=band*(1.-smoothstep(.1,3.9,abs(from_lamp.y)))*smoothstep(0.,.53,from_lamp.y);
		c=mix(c,c*vec3(.61,.73,.88)+vec3(.069,.124,.15)*shimmer,puddles);
		c+=vec3(1.,.67,.25)*glimmer*smoothstep(.45,.83,shimmer)*(.1+.39*drizzle);
	} else if(area==2 && p.y>9.1 && abs(p.x)<2.) {
		// Ripples spread from the downstream piles as someone crosses.
		float current=value(p*vec2(4.,9.)+vec2(0.,-TIME*.93));
		float radius=length((p-vec2(-.44,17.08))*vec2(.83,1.));
		float crest=fract(radius*2.6-TIME*1.31+.37*current);
		c+=vec3(.12,.3,.28)*wake*current*smoothstep(.79,.98,crest)*(1.-smoothstep(.23,1.57,radius));
		c*=.54+.46*smoothstep(1.3,1.97,abs(p.y-15.61));
		float shiver=value(p*vec2(3.,11.)+vec2(.14*TIME,.33*TIME));
		float ripples=smoothstep(.51,.83,shiver)*(1.-smoothstep(.15,1.05,abs(p.x+.44+.24*(shiver-.5))));
		c+=vec3(.42,.23,.065)*ripples*exp(-abs(p.y-17.21)*.54);
	}
	bool water=area==2 || area==8;
	float exposed=1.;
	if(area==9){
		float canopy=min(length(p-vec2(-7.29,14.12)),length(p-vec2(6.85,12.21))+.39);
		exposed=smoothstep(1.78,2.14,canopy);
	}
	if(area==7 && p.y< -13.7 && p.x>1.)exposed=0.;
	float drops=rainfall(p,drizzle*exposed,water);
	c+=vec3(.24,.38,.41)*drops*(water?1.12:.73);
	ALBEDO=bounce(world)*(.11+.43*c)+c*mix(vec3(.57,.7,.91),vec3(1.03,1.,.96),sun);
}
