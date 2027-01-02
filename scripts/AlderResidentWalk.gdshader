shader_type canvas_item;
render_mode unshaded;
// Original illustrated sprite pixels. Plant the standing foot, articulate
// each leg and swing the corresponding arm, never bounce the full body.
uniform float stride : hint_range(0.0,1.0)=0.0;
uniform float phase=0.0;
uniform float travel_axis : hint_range(0.0,1.0)=1.0;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
 vec2 uv=UV;
 float angle=phase*6.283185307;
 float step_wave=sin(angle);
 float left=1.0-smoothstep(0.46,0.54,uv.x);
 float right=1.0-left;
 float left_lift=max(0.0,step_wave);
 float right_lift=max(0.0,-step_wave);
 float leg=smoothstep(0.60,0.93,uv.y);
 float dx=step_wave*(left-right)*0.030*leg*stride*travel_axis;
 float dy=(left*left_lift+right*right_lift)*0.035*leg*stride;
 // Upper arms swing against the legs; face, hair, torso are fixed.
 float arm_side=(1.0-smoothstep(0.20,0.37,uv.x))-smoothstep(0.63,0.80,uv.x);
 float arm_y=smoothstep(0.34,0.59,uv.y)*(1.0-smoothstep(0.65,0.72,uv.y));
 dx-=step_wave*arm_side*arm_y*0.018*stride*travel_axis;
 dy+=step_wave*arm_side*arm_y*0.012*stride;
 uv-=vec2(dx,-dy);
 vec4 base=texture(TEXTURE,clamp(uv,vec2(0.001),vec2(0.999)));
 if(uv.x<0.0||uv.x>1.0||uv.y<0.0||uv.y>1.0)base=vec4(0.0);
 COLOR=base*tint;
}
