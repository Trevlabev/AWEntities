shader_type canvas_item;
render_mode unshaded;
uniform sampler2D region_mask : filter_nearest, repeat_disable;
uniform sampler2D detail_mask : filter_nearest, repeat_disable;
uniform sampler2D accessory_layer : filter_nearest, repeat_disable;
uniform bool has_accessory = false;
uniform vec4 from_skin;
uniform vec4 to_skin;
uniform vec4 from_hair;
uniform vec4 to_hair;
uniform vec4 from_jacket;
uniform vec4 to_jacket;
uniform vec4 from_shirt;
uniform vec4 to_shirt;
uniform vec4 from_eyes;
uniform vec4 to_eyes;
varying vec4 vertex_tint;
void vertex() { vertex_tint = COLOR; }
vec3 grade(vec3 c,vec3 from,vec3 to) {
 float f=dot(from,vec3(0.299,0.587,0.114));
 float t=dot(to,vec3(0.299,0.587,0.114));
 float contrast=clamp(sqrt((t+0.18)/(f+0.18)),0.83,1.20);
 return clamp(to+(c-from)*contrast,0.0,1.0);
}
void fragment() {
 vec4 src=texture(TEXTURE,UV);
 vec3 m=texture(region_mask,UV).rgb;
 vec3 d=texture(detail_mask,UV).rgb;
 vec3 base=src.rgb;
 vec3 delta=m.r*(grade(base,from_skin.rgb,to_skin.rgb)-base)
           +m.g*(grade(base,from_hair.rgb,to_hair.rgb)-base)
           +m.b*(grade(base,from_jacket.rgb,to_jacket.rgb)-base)
           +d.r*(grade(base,from_eyes.rgb,to_eyes.rgb)-base)
           +d.g*(grade(base,from_shirt.rgb,to_shirt.rgb)-base);
 vec4 out_color=vec4(clamp(base+delta/max(1.0,m.r+m.g+m.b+d.r+d.g),0.0,1.0),src.a);
 if (has_accessory) {
  vec4 decoration=texture(accessory_layer,UV);
  out_color.rgb=mix(out_color.rgb,decoration.rgb,decoration.a);
  out_color.a=max(out_color.a,decoration.a);
 }
 COLOR=out_color*vertex_tint;
}
