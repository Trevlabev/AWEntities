shader_type canvas_item;
render_mode unshaded;
// Presentation of disagreements between observed states. Never reads game state.
uniform int effect = 0;
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float phase : hint_range(0.0,1.0) = 0.0;
uniform bool reduced_motion = false;
varying vec4 vertex_tint;
void vertex(){vertex_tint = COLOR;}
const vec3 teal = vec3(0.37, 0.72, 0.76);
const vec3 brass = vec3(0.80, 0.65, 0.34);
void fragment(){
    vec2 uv = UV;
    float t = reduced_motion ? 0.0 : TIME;
    float amp = reduced_motion ? 0.0 : strength;
    vec4 tint = vertex_tint;
    vec4 tex = texture(TEXTURE,uv);
    if (effect == 0) {
        // Localized spatial discontinuity: neither side is a false copy.
        // Preserve original painted architecture, separate only a narrow join.
        float seam_x = 0.535;
        float band = exp(-pow((uv.x-seam_x)/0.040,2.0));
        float upper = smoothstep(0.12,0.19,uv.y)*(1.0-smoothstep(0.52,0.60,uv.y));
        float y_shift = sin(t*0.74 + uv.y*5.0)*0.007;
        vec2 shifted=vec2(clamp(uv.x + sign(uv.x-seam_x)*amp*0.007*band,0.0,1.0),clamp(uv.y+amp*y_shift*band*upper,0.0,1.0));
        vec4 layer=texture(TEXTURE,shifted);
        float line=exp(-pow((uv.x-seam_x)/0.0038,2.0))*upper;
        float distant_glow = exp(-pow((uv.x-seam_x-0.008)/0.012,2.0))*upper;
        layer.rgb=mix(layer.rgb,brass,amp*line*0.23);
        layer.rgb=mix(layer.rgb,teal,amp*distant_glow*0.09);
        // The two coherent domains retain a stable seam, rather than full-screen distortion.
        COLOR=layer*tint;
    } else if (effect == 1) {
        // A temporal edge-copy of the same verified paper; no duplicated date or name.
        vec2 offset = vec2(0.012,-0.008)*amp;
        vec2 q = clamp(uv+offset,vec2(0.0),vec2(1.0));
        vec4 ghost = texture(TEXTURE,q);
        float outer = max(ghost.a-tex.a,0.0)*0.44*amp;
        COLOR=vec4(mix(tex.rgb,teal,outer),max(tex.a,outer))*tint;
    } else if (effect == 2) {
        // Two observed relational states align. Brief rim illumination of existing geometry.
        vec2 px=TEXTURE_PIXEL_SIZE*2.0;
        float edge=max(tex.a-min(min(texture(TEXTURE,uv+vec2(px.x,0)).a,texture(TEXTURE,uv-vec2(px.x,0)).a),min(texture(TEXTURE,uv+vec2(0,px.y)).a,texture(TEXTURE,uv-vec2(0,px.y)).a)),0.0);
        float travel=exp(-pow((uv.y-phase)/0.11,2.0));
        tex.rgb=mix(tex.rgb,brass,amp*(edge*0.50+travel*0.13));
        COLOR=tex*tint;
    } else {
        // An architectural threshold opens from its vertical join; opacity only,
        // no flashing, shake or replacement image. Curtain is still owned by scene.
        float halfwidth = mix(0.0,0.57,phase);
        float distance_to_seam = abs(uv.x-0.5);
        float opaque = smoothstep(halfwidth-0.022,halfwidth+0.014,distance_to_seam);
        float edge = exp(-pow((distance_to_seam-halfwidth)/0.009,2.0));
        vec3 shade = mix(tint.rgb,brass,edge*0.22);
        COLOR=vec4(shade,tint.a*opaque*(1.0-smoothstep(0.95,1.0,phase)));
    }
}
