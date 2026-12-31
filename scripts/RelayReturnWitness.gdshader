shader_type canvas_item;
uniform float progress : hint_range(0.0, 1.0) = 1.0;
uniform bool reduced = false;
float boxmask(vec2 uv, vec2 lo, vec2 hi, float feather) {
    vec2 a = smoothstep(lo,lo+vec2(feather),uv);
    vec2 b = 1.0-smoothstep(hi-vec2(feather),hi,uv);
    return a.x*a.y*b.x*b.y;
}
void fragment() {
    vec2 uv=UV;
    // The original painterly plate depicts the physical receiver, its
    // unplugged cable and two independently occupied backgrounds.
    float far_window=boxmask(uv,vec2(.665,.005),vec2(.884,.257),.025);
    float quarry=boxmask(uv,vec2(.035,.162),vec2(.269,.54),.04);
    float emergence=smoothstep(.15,.68,progress);
    // Slow localized realignment, confined within the far window. Never shake
    // the foreground, gauge, text or camera. Reduced motion is fully settled.
    vec2 sample_uv=uv;
    if(!reduced) {
        float bending=sin(progress*3.14159)*.018;
        sample_uv.x+=far_window*bending;
        sample_uv.y-=far_window*bending*.35;
    }
    vec3 rgb=texture(TEXTURE,sample_uv).rgb;
    rgb*=mix(1.0,mix(.47,1.0,emergence),far_window);
    float rain_mask=far_window+quarry;
    if(!reduced) {
        float streak=smoothstep(.985,1.0,fract(uv.x*191.0+uv.y*.7));
        float flow=smoothstep(.40,.78,fract(uv.y*10.0-progress*5.0+uv.x*11.0));
        rgb+=vec3(.095,.13,.17)*streak*flow*rain_mask*.38;
        float lamp=boxmask(uv,vec2(.704,.298),vec2(.754,.354),.021);
        float pulse=sin(progress*3.14159)*(.35+.15*sin(progress*6.28318*2.0));
        rgb+=vec3(.15,.078,.018)*lamp*pulse;
        // The existing cast shadow remains fixed: only the damp floor near
        // the quarry catches the advancing reflection.
        float wet=boxmask(uv,vec2(.13,.45),vec2(.41,.71),.075);
        rgb+=vec3(.018,.033,.049)*wet*emergence;
    }
    COLOR=vec4(rgb,1.0);
}
