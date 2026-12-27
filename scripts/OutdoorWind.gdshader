shader_type canvas_item;
render_mode unshaded;
uniform float amplitude=2.0;
uniform float phase=0.0;
void vertex(){
 float canopy=pow(clamp(1.0-UV.y,0.0,1.0),2.3);
 float bend=sin(TIME*1.22+phase+UV.y*2.0)+sin(TIME*.59+phase*.56)*.48;
 VERTEX.x+=amplitude*canopy*bend;
 VERTEX.y+=amplitude*canopy*.19*cos(TIME*1.22+phase);
}
