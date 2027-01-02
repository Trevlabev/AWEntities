shader_type canvas_item;
render_mode unshaded;
// Three distinct material substitutions on the same canonical bank: a
// mineral seam moves in from one side, water rises, and a central fracture
// expands in place. The final authored textures replace the shader entirely.
uniform sampler2D transformed : filter_linear,repeat_disable;
uniform float progress : hint_range(0.0,1.0)=0.0;
uniform int mode=0;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
 vec4 base=texture(TEXTURE,UV);
 vec4 changed=texture(transformed,UV);
 float irregular=sin(UV.y*41.0+UV.x*12.0)*.013+sin(UV.x*74.0)*.009;
 float distance_to_front;
 if(mode==0){
  distance_to_front=UV.x+UV.y*.13+irregular-(1.22-progress*1.34);
 }else if(mode==1){
  distance_to_front=UV.y+sin(UV.x*35.0+progress*4.0)*.012-(1.06-progress*1.14);
 }else{
  float spread=abs(UV.x-.52)*1.60+abs(UV.y-.44)*.28+irregular;
  distance_to_front=progress*1.03-spread;
 }
 float amount=smoothstep(-.045,.045,distance_to_front);
 if(progress<=.001)amount=0.0;
 if(progress>=.999)amount=1.0;
 vec4 result=mix(base,changed,amount);
 float edge=max(0.0,1.0-abs(distance_to_front)/.027)*sin(progress*3.14159);
 vec3 material_edge=mode==0?vec3(.71,.51,.25):mode==1?vec3(.53,.68,.66):vec3(.57,.48,.37);
 result.rgb=mix(result.rgb,material_edge,edge*.22*result.a);
 COLOR=result*tint;
}
