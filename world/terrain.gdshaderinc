// Keep the artist's four studies on one page. Sample inside the gutters, not
// across them. Align the grid in world space so adjoining meshes share texels.
uniform sampler2D terrain : source_color, filter_linear_mipmap, repeat_disable;
vec3 surface(vec2 p,vec2 quadrant,float lod) {
 vec2 t=1.-abs(mod(p,2.)-1.);
 return textureLod(terrain,(quadrant+.018+.964*t)*.5,lod).rgb;
}
float luma(vec3 c){return dot(c,vec3(.25,.62,.13));}
