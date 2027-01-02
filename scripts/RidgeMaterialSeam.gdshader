shader_type canvas_item;
render_mode unshaded;
// Original matching painterly asset changes along a physical diagonal seam.
// At progress 1 native field swap frees the shader: no ongoing GPU work.
uniform sampler2D changed : filter_linear,repeat_disable;
uniform float progress : hint_range(0.0,1.0)=0.0;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
 vec4 old=texture(TEXTURE,UV);
 vec4 newer=texture(changed,UV);
 float boundary=1.08-progress*1.18;
 float irregular=UV.x+sin(UV.y*16.0)*.032+sin(UV.y*53.0+UV.x*9.0)*.013;
 float amount=smoothstep(boundary-.045,boundary+.045,irregular);
 if(progress<=.001)amount=0.0;
 if(progress>=.999)amount=1.0;
 vec4 p=mix(old,newer,amount);
 float line=max(0.0,1.0-abs(irregular-boundary)/.037)*sin(progress*3.14159);
 p.rgb=mix(p.rgb,vec3(.78,.61,.34),line*.46*p.a);
 COLOR=p*tint;
}
