shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D sheet_tex : source_color, filter_linear_mipmap;
uniform vec2 resolution;
uniform float cell;
uniform bool keyed;
uniform vec4 iris;
uniform bool left;
uniform bool blink;
uniform bool tinted;

// Draw at most three cells across. The whites never exceed the map pixel density.
vec3 eye(vec3 base, vec2 d, bool near_eye) {
	if (left) d.x = -d.x;
	vec3 dark = vec3(.107, .055, .126);
	vec3 shine = tinted ? vec3(1., .67, .13) : vec3(1., .94, .77);
	if (blink) {
		if (d.y == 0. && d.x >= -1. && d.x <= (near_eye ? 1. : 0.)) return dark;
		if (d.y == -1. && abs(d.x) < 1.1) return mix(base, vec3(.97,.55,.41), .64);
	} else {
		if (d.y == -1. && d.x >= -1. && d.x <= (near_eye ? 1. : 0.)) return dark;
		if (d.y == 0. && d.x == 0.) return dark;
		if (d.y == 0. && d.x == -1.) return shine;
	}
	return base;
}

// The outline and the fill share the same source grid, even when the camera zooms.
bool present(vec4 p) {
	return p.a >= .58 && (!keyed || min(p.r, p.b) - p.g <= .19);
}

void fragment() {
	vec2 texel = (floor(UV * resolution / cell) + .5) * cell / resolution;
	vec2 dx = vec2(cell / resolution.x, 0.);
	vec2 dy = vec2(0., cell / resolution.y);
	float lod = max(0., log2(cell) - 1.32);
	vec4 p = textureLod(sheet_tex, texel, lod);
	vec3 ink = vec3(.078, .055, .135);
	if (!present(p)) {
		if (!(present(textureLod(sheet_tex, texel + dx, lod))
			|| present(textureLod(sheet_tex, texel - dx, lod))
			|| present(textureLod(sheet_tex, texel + dy, lod))
			|| present(textureLod(sheet_tex, texel - dy, lod)))) discard;
		ALBEDO = ink;
	} else {
		vec3 c = p.rgb;
		if (keyed) c.b = min(c.b, max(c.r, c.g) + .21);
		c = clamp((c - .395) * 1.29 + .395, ink * .63, vec3(1.));
		vec2 tile = floor(UV * resolution / cell);
		c = eye(c, tile - floor(iris.xy / cell), true);
		if (iris.z >= 0.) c = eye(c, tile - floor(iris.zw / cell), false);
		ALBEDO = round(c * 24.) / 24. * COLOR.rgb;
	}
}
