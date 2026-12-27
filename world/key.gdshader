shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D page : source_color, filter_linear_mipmap;
uniform float tile = 1.;
void fragment() {
	vec2 dims = vec2(textureSize(page, 0));
	vec2 p = (floor(UV * dims / tile) + .5) * tile / dims;
	vec3 c = textureLod(page, p, max(0., log2(tile) - 1.)).rgb;
	if (min(c.r, c.b) - c.g > .19 || (c.r > .52 && c.b > .57 && c.g < .35)) discard;
	c.b = min(c.b, max(c.g, c.r) + .26);
	ALBEDO = round(c*34.) / 34. * COLOR.rgb;
}
