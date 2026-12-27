shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform float intensity = .8;
uniform vec3 hue = vec3(1.,.68,.32);
void fragment(){
 vec2 v=floor(UV*vec2(230.,104.))/vec2(230.,104.);
 float lateral=abs(v.y-.5)/(.037+.39*v.x);
 float cone=1.-smoothstep(.5,1.,lateral);
 float shaft=pow(max(1.-v.x,0.),1.44);
 float fog=.96+.06*sin(19.*v.x-5.*v.y+TIME*1.1);
 ALBEDO=hue;
 ALPHA=cone*shaft*fog*intensity;
}
