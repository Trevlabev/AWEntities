shader_type canvas_item;
render_mode unshaded;
uniform int family = 0;
uniform float disintegration : hint_range(0.0,1.0) = 0.0;
uniform vec4 energy : source_color = vec4(0.7,0.9,0.8,1.0);
float hash21(vec2 q) { return fract(sin(dot(q,vec2(127.1,311.7)))*43758.5453); }
void fragment() {
	vec4 base = COLOR;
	vec2 uv = UV;
	float f;
	if (family == 0) {
		// Voice fragments separate and rejoin as offset groups of waves.
		float band = floor(uv.y * 28.0);
		f = 0.13 + 0.73 * fract(band * 0.618 + floor(uv.x*12.0)*0.137);
		f = mix(f, distance(uv,vec2(0.5))*1.4,0.28);
	} else if (family == 1) {
		// Deliberate triangular cells, then a coherent central pattern.
		vec2 lattice = vec2(uv.x + uv.y * 0.577, uv.y * 1.155) * 19.0;
		vec2 tile = floor(lattice) + step(1.0,fract(lattice.x)+fract(lattice.y));
		f = 0.12 + 0.74 * hash21(tile);
		f = mix(f,distance(uv,vec2(0.5))*1.4,0.24);
	} else {
		// Diagonal slices behave like planes rotating out of alignment.
		float seam = floor((uv.x + uv.y * 0.9) * 18.0);
		f = 0.08 + 0.8 * fract(seam*0.381 + floor(uv.y*7.0)*0.17);
	}
	float kept = 1.0 - smoothstep(f-0.035,f+0.035,disintegration);
	float edge = (1.0 - smoothstep(0.01,0.08,abs(f-disintegration))) * smoothstep(0.01,0.1,disintegration) * (1.0-smoothstep(0.9,1.0,disintegration));
	COLOR = vec4(mix(base.rgb,energy.rgb,edge * 0.9),base.a * max(kept,edge*0.52));
}
