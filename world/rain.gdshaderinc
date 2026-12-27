// Ground-space splashes, visible only where a surface is actually drawn.
// Every cell changes its landing spot between showers without texture noise.
uniform float rain_clock=0.;
float rainfall(vec2 p,float wetness,bool water){
	if(wetness<.01)return 0.;
	vec2 field=p/1.26;
	vec2 cell=floor(field);
	float shift=fract(dot(cell,vec2(.618,.3471)));
	float time=rain_clock*1.35+shift*11.7;
	float age=fract(time);
	float seed=dot(cell,vec2(7.71,12.731))+floor(time)*47.39;
	vec3 random=fract(sin(vec3(seed,seed+2.1,seed+6.9))*vec3(232.7,128.31,311.6));
	if(random.z>.34*wetness || age>.86)return 0.;
	vec2 d=fract(field)-.22-.56*random.xy;
	float r=length(d);
	float front=(water?.243:.128)*age;
	float ring=1.-smoothstep(.008,.024,abs(r-front));
	float broken=smoothstep(-.47,.33,sin(42.*d.x+random.x*22.)+.31*sin(47.*d.y));
	float impact=(1.-smoothstep(.01,.038,r))*(1.-smoothstep(.05,.24,age));
	return (.43*impact+ring*(.34+.66*broken))*(1.-smoothstep(.09,.86,age));
}
