shader_type canvas_item;
// Rotate only the original painted reel faces, retaining the casing, perspective,
// screws, housing and silhouette. The user-provided source sheet is unchanged.
varying vec4 tint;
void vertex(){ tint=COLOR; }
vec2 rotate_face(vec2 uv, vec2 center, vec2 radius, float angle) {
 vec2 local=(uv-center)/radius;
 float r=length(local);
 float w=1.0-smoothstep(0.78,0.99,r);
 float c=cos(angle),s=sin(angle);
 vec2 rotated=mat2(vec2(c,s),vec2(-s,c))*local;
 return mix(uv,center+rotated*radius,w);
}
void fragment() {
 vec2 p=rotate_face(UV,vec2(0.476,0.286),vec2(0.122,0.098),TIME*4.0);
 p=rotate_face(p,vec2(0.748,0.244),vec2(0.113,0.098),TIME*3.2);
 COLOR=texture(TEXTURE,p)*tint;
}
