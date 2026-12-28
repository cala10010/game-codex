shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D sheet_tex : source_color, filter_linear_mipmap;
uniform vec2 resolution;
uniform float cell;
uniform bool keyed;
uniform vec4 iris;
uniform bool raw_eyes = false;
uniform bool left;
uniform bool blink;
uniform bool tinted;
uniform vec4 region;
uniform float lift = 0.;
uniform float nod = 0.;
uniform float lamp = 0.;

// Draw at most three cells across. The whites never exceed the map pixel density.
vec3 eye(vec3 base, vec2 d, bool near_eye) {
	if (raw_eyes) return base;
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
	return p.a >= .66 && (!keyed || min(p.r, p.b) - p.g <= .15);
}

#include "res://world/lamplight.gdshaderinc"
varying vec3 point;
void vertex(){point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment() {
	vec2 pxy = UV * resolution;
	vec2 local = (pxy - region.xy) / region.zw;
	float chest = 1. - smoothstep(.30, .55, local.y);
	pxy.y += cell * (lift * chest + nod * (1. - smoothstep(.22, .34, local.y)));
	vec2 tile = floor(pxy / cell);
	vec2 texel = (tile + .5) * cell / resolution;
	vec2 inset=min(texel*resolution-region.xy,region.xy+region.zw-texel*resolution);
	if(min(inset.x,inset.y)<cell*.45)discard;
	vec2 dx = vec2(cell / resolution.x, 0.);
	vec2 dy = vec2(0., cell / resolution.y);
	float lod = max(0., log2(cell) - .69);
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
		// Suppress key spill on the exterior only. Keep the original eye and hair palette.
		bool edge=!present(textureLod(sheet_tex,texel+dx,lod)) || !present(textureLod(sheet_tex,texel-dx,lod))
			|| !present(textureLod(sheet_tex,texel+dy,lod)) || !present(textureLod(sheet_tex,texel-dy,lod));
		if(keyed){
			c.b=min(c.b,max(c.r,c.g)+.21);
			if(edge)c.rb-=vec2(max(0.,min(c.r,c.b)-c.g-.024)*.85);
		}
		if(edge)c=mix(c,ink,.26);
		c = clamp((c - .395) * 1.12 + .395, ink * .63, vec3(1.));
		c = eye(c, tile - floor(iris.xy / cell), true);
		if (iris.z >= 0.) c = eye(c, tile - floor(iris.zw / cell), false);
		if (lamp > 0.) {
			vec2 delta = (texel * resolution - vec2(365., 519.)) / 135.;
			c += lamp * vec3(.58, .34, .075) * max(0., 1. - length(delta));
		}
		ALBEDO = round(c * 24.) / 24. * COLOR.rgb;
	}
	vec3 light=bounce(point);
	// A little skylight in the midtones keeps dark cloth legible beside lit props.
	ALBEDO+=vec3(.045,.062,.082)*sqrt(max(ALBEDO,vec3(0.)))*(1.-clamp(ALBEDO,vec3(0.),vec3(1.)));
	ALBEDO=ALBEDO*(vec3(.972,.986,1.)+.16*light)+.034*light;
}
