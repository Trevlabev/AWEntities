shader_type canvas_item;
render_mode unshaded;
// Only the authored metallic seams and glass emit. Stone stays materially
// consistent. Values are presentation projections, never puzzle state.
uniform float phase : hint_range(0.0, 2.0) = 0.0;
uniform float motion : hint_range(0.0, 1.0) = 1.0;
uniform float offset_phase = 0.0;
uniform float gold_variant : hint_range(0.0, 1.0) = 0.0;
varying vec4 item_tint;
void vertex() { item_tint = COLOR; }
void fragment() {
    vec4 base = texture(TEXTURE, UV);
    float amber = smoothstep(0.055, 0.24, base.r - base.b) *
        smoothstep(0.26, 0.78, base.r) * smoothstep(0.02, 0.20, base.g - base.b);
    float cyan = smoothstep(0.04, 0.23, base.g - base.r) *
        smoothstep(0.30, 0.79, base.g) * smoothstep(0.05, 0.2, base.b - base.r);
    float lit = min(phase, 1.0);
    float settled = max(phase - 1.0, 0.0);
    float pulse = 0.88 + motion * 0.12 * sin(TIME * 1.45 + offset_phase - UV.y * 4.0);
    float intensity = lit * mix(pulse, 0.48, settled);
    vec3 material = base.rgb * (1.0 - (amber + cyan) * 0.36 * (1.0 - lit));
    material += amber * intensity * vec3(0.35, 0.20, 0.05);
    material += cyan * intensity * mix(vec3(0.06, 0.23, 0.28), vec3(0.26, 0.16, 0.03), gold_variant);
    float halo = 1.0 - smoothstep(0.20, 0.7, base.a);
    float alpha = base.a * mix(1.0, mix(0.36, 1.0, lit), halo);
    COLOR = vec4(clamp(material, vec3(0.0), vec3(1.0)), alpha) * item_tint;
}
