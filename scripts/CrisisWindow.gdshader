shader_type canvas_item;
uniform float progress : hint_range(0.0,1.0) = 1.0;
uniform bool reduced = false;
void fragment() {
    vec2 uv = UV;
    // The actual painted observation window occupies these coordinates.
    float window_mask = smoothstep(0.205,0.224,uv.x) * (1.0-smoothstep(0.955,0.979,uv.x)) *
        smoothstep(0.02,0.06,uv.y) * (1.0-smoothstep(0.545,0.59,uv.y));
    float right = smoothstep(0.625,0.65,uv.x);
    float reveal = smoothstep(0.18,0.76,progress);
    float edge = mix(0.99,0.625,reveal);
    float tremor = reduced ? 0.0 : sin(uv.y*43.0+progress*19.0)*0.008*sin(progress*3.14159);
    float opened = smoothstep(edge-0.008,edge+0.012,uv.x+tremor);
    // A mirrored copy of the geometrical reading occupies the right-hand
    // window until the independently observed destination splits from it.
    vec2 baseline = vec2(clamp(1.25-uv.x,0.235,0.624),uv.y);
    vec4 original = texture(TEXTURE,uv);
    vec4 before = texture(TEXTURE,baseline);
    vec3 result = mix(original.rgb,mix(before.rgb*vec3(0.92,0.96,1.0),original.rgb,opened),window_mask*right);
    float seam = exp(-abs(uv.x-edge+tremor)*115.0)*window_mask*right*sin(reveal*3.14159);
    result += vec3(.46,.27,.07)*seam*.7;
    float rain = fract(uv.x*127.0+uv.y*.7);
    float streak = smoothstep(.972,1.0,rain)*smoothstep(.35,.8,fract(uv.y*7.0-progress*2.0+uv.x*11.0));
    if (!reduced) result += vec3(.08,.14,.17)*streak*opened*window_mask*right*.14;
    COLOR = vec4(result,original.a);
}
