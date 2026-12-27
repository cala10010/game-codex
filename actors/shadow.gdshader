shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment(){
 ALBEDO=vec3(.001,.004,.017);
 ALPHA=.79*smoothstep(.49,.12,length(UV-.5));
}
