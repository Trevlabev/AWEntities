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
uniform bool portrait_layout = false;
uniform vec2 cell_pixels = vec2(128.0,192.0);
uniform int face_shape = 0;
uniform int hair_volume = 0;
uniform int body_shape = 0;
varying vec4 vertex_tint;
// One bounded horizontal warp for artwork, masks and accessories. Anchor feet and
// the upper head; a banded taper keeps adjacent atlas cells isolated.
float band(float v,float start,float peak_a,float peak_b,float end) {
 return smoothstep(start,peak_a,v)*(1.0-smoothstep(peak_b,end,v));
}
float variant(int option,float slender,float broad) {
 return option==1 ? slender : (option==2 ? broad : 0.0);
}
vec2 shaped_uv(vec2 uv,vec2 pixel_size) {
 if (face_shape==0 && hair_volume==0 && body_shape==0) return uv;
 vec2 cell=portrait_layout ? vec2(1.0) : cell_pixels*pixel_size;
 vec2 grid=uv/cell;
 vec2 local=portrait_layout ? uv : fract(grid);
 float face=portrait_layout ? band(local.y,0.34,0.50,0.66,0.76) : band(local.y,0.22,0.31,0.38,0.46);
 float hair=portrait_layout ? band(local.y,0.0,0.10,0.27,0.46) : band(local.y,0.02,0.12,0.23,0.30);
 float body=portrait_layout ? smoothstep(0.66,0.93,local.y) : band(local.y,0.40,0.52,0.66,0.88);
 float width=1.0+face*variant(face_shape,-0.09,0.09)+hair*variant(hair_volume,-0.12,0.12)+body*variant(body_shape,-0.13,0.16);
 float sculpted=0.5+(local.x-0.5)/width;
 // Keep portrait frame edges fixed rather than stretching cropped jacket edges.
 local.x=portrait_layout ? mix(sculpted,local.x,smoothstep(0.26,0.49,abs(local.x-0.5))) : sculpted;
 local.x=clamp(local.x,pixel_size.x/cell.x*0.5,1.0-pixel_size.x/cell.x*0.5);
 return portrait_layout ? local : (floor(grid)+local)*cell;
}
void vertex() { vertex_tint = COLOR; }
vec3 grade(vec3 c,vec3 from,vec3 to) {
 float f=dot(from,vec3(0.299,0.587,0.114));
 float t=dot(to,vec3(0.299,0.587,0.114));
 float contrast=clamp(sqrt((t+0.18)/(f+0.18)),0.83,1.20);
 return clamp(to+(c-from)*contrast,0.0,1.0);
}
void fragment() {
 vec2 sample_uv=shaped_uv(UV,TEXTURE_PIXEL_SIZE);
 vec4 src=texture(TEXTURE,sample_uv);
 vec3 m=texture(region_mask,sample_uv).rgb;
 vec3 d=texture(detail_mask,sample_uv).rgb;
 vec3 base=src.rgb;
 vec3 delta=m.r*(grade(base,from_skin.rgb,to_skin.rgb)-base)
           +m.g*(grade(base,from_hair.rgb,to_hair.rgb)-base)
           +m.b*(grade(base,from_jacket.rgb,to_jacket.rgb)-base)
           +d.r*(grade(base,from_eyes.rgb,to_eyes.rgb)-base)
           +d.g*(grade(base,from_shirt.rgb,to_shirt.rgb)-base);
 vec4 out_color=vec4(clamp(base+delta/max(1.0,m.r+m.g+m.b+d.r+d.g),0.0,1.0),src.a);
 if (has_accessory) {
  vec4 decoration=texture(accessory_layer,sample_uv);
  out_color.rgb=mix(out_color.rgb,decoration.rgb,decoration.a);
  out_color.a=max(out_color.a,decoration.a);
 }
 COLOR=out_color*vertex_tint;
}
