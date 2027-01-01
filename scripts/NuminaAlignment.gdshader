shader_type canvas_item;
uniform sampler2D original : source_color, filter_linear;
uniform float progress : hint_range(0.0,1.0) = 1.0;
uniform bool reduced=false;
void fragment() {
    vec2 uv=UV;
    float p= reduced ? 1.0 : smoothstep(.13,.83,progress);
    // The foreground remains optically anchored while distant architecture
    // comes into agreement from its load-bearing edges toward the middle.
    float distance_from_centre=abs(uv.x-.55);
    float lane=smoothstep(.21,.49,distance_from_centre);
    float upper=1.0-smoothstep(.75,.91,uv.y);
    float front= smoothstep(.0,.17, uv.y);
    float arrival=smoothstep(.03,.16,p-lane*.43-(uv.y*.16));
    float wave=sin(p*3.14159265)*upper*front;
    vec2 delta=vec2((uv.x-.55)*.019,-.014)*wave;
    vec3 from=texture(original,uv).rgb;
    vec3 to=texture(TEXTURE,uv-delta).rgb;
    float blend= mix(smoothstep(.1,.94,p),arrival,upper*.82);
    if (p>=.999) blend=1.0;
    float seam=exp(-pow((p-lane*.43-uv.y*.16-.105)*29.0,2.0))*upper*wave;
    vec3 rgb=mix(from,to,blend)+vec3(.12,.075,.022)*seam;
    COLOR=vec4(rgb,1.0);
}
