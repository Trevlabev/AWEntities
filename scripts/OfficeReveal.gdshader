shader_type canvas_item;
uniform sampler2D closed_wall : source_color, filter_linear;
uniform float progress : hint_range(0.0,1.0)=0.0;
uniform bool reduced=false;
void fragment(){
 vec2 uv=UV;
 vec4 before=texture(closed_wall,uv);
 vec4 after=texture(TEXTURE,uv);
 // Expand the fracture from the center of the actual opening, then settle
 // exactly on the original illustrated reveal, not a procedural substitute.
 float t=smoothstep(.19,.82,progress);
 float x=(uv.x-.655)+(uv.y-.45)*.095;
 float width=mix(.0,.36,t);
 float wav=reduced?0.0:sin(uv.y*28.0+progress*6.0)*.005*sin(t*3.14159);
 float aperture=1.0-smoothstep(width-.007,width+.007,abs(x+wav));
 float settle=smoothstep(.78,1.0,progress);
 float blend=max(aperture*smoothstep(.16,.27,progress),settle);
 float seam=exp(-abs(abs(x+wav)-width)*150.0)*sin(t*3.14159)*smoothstep(.02,.16,uv.y)*(1.0-smoothstep(.68,.86,uv.y));
 vec3 color=mix(before.rgb,after.rgb,blend)+vec3(.22,.12,.035)*seam;
 COLOR=vec4(color,1.0);
}
