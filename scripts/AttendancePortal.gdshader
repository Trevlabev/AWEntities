shader_type canvas_item;
render_mode unshaded;
uniform float aperture : hint_range(0.0,1.0)=0.0;
uniform float phase=0.0;
uniform bool reduced_motion=false;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
    vec2 uv=UV;
    float p=clamp(aperture,0.,1.);
    float time=reduced_motion?0.0:phase;
    // Reveal the actual painted architecture from the spatial discontinuity,
    // not by stretching the image as the old schematic portal did.
    float open_width=mix(0.002,0.57,p);
    float seam=abs(uv.x-0.5);
    float edge=exp(-pow((seam-open_width)/0.014,2.0));
    float visible=1.0-smoothstep(open_width-0.010,open_width+0.016,seam);
    float inner=smoothstep(0.18,0.29,uv.x)*(1.0-smoothstep(0.70,0.82,uv.x))*smoothstep(0.15,0.23,uv.y);
    vec2 bend=vec2(sin(time*1.5+uv.y*24.)*.002,0.0)*inner*(reduced_motion?0.0:1.0);
    vec4 t=texture(TEXTURE,clamp(uv+bend,vec2(0.0),vec2(1.0)));
    float grain=fract(sin(floor(uv.x*137.0)*43.13)*43758.5453);
    float streak=pow(max(0.0,sin((uv.y*31.0-time*2.8+grain*7.0))),18.0);
    float rain=inner*streak*smoothstep(.8,.98,grain)*(reduced_motion?0.0:0.10);
    vec3 color=mix(t.rgb,vec3(.96,.66,.32),edge*.22*p);
    color+=vec3(.32,.37,.42)*rain;
    COLOR=vec4(color,t.a*visible*smoothstep(0.0,0.08,p))*tint;
}
