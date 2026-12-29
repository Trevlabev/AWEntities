shader_type canvas_item;
render_mode unshaded;
uniform int family = 0;
uniform float disintegration : hint_range(0.0,1.0) = 0.0;
uniform float articulation : hint_range(0.0,1.0) = 0.0;
uniform float choreography = 0.0;
uniform vec4 energy : source_color = vec4(0.7,0.9,0.8,1.0);
varying vec4 vertex_tint;
float hash21(vec2 q) { return fract(sin(dot(q,vec2(127.1,311.7)))*43758.5453); }
vec2 rot(vec2 v, float a) { float c=cos(a);float s=sin(a);return mat2(vec2(c,s),vec2(-s,c))*v; }
void vertex(){ vertex_tint=COLOR; }
void fragment() {
	vec2 uv=UV;
	vec2 p=uv;
	float amount=articulation;
	float f;
	vec4 echo=vec4(0.0);
	if(family==0){
		// Informational identity: independently displaced horizontal bands and
		// a second, offset visual memory, with continuous underlying anatomy.
		float band=floor(uv.y*18.0);
		float displacement=sin(band*1.713+choreography*3.4)*.11*amount;
		p.x+=displacement;
		p.y+=(sin(uv.x*16.0+choreography)*.023)*amount;
		vec2 echo_uv=vec2(p.x-.065*amount,p.y+.028*amount);
		if(echo_uv.x>=0.0 && echo_uv.x<=1.0 && echo_uv.y>=0.0 && echo_uv.y<=1.0) echo=texture(TEXTURE,echo_uv);
		f=.13+.73*fract(band*.618+floor(uv.x*12.0)*.137);
		f=mix(f,distance(uv,vec2(.5))*1.4,.28);
	}else if(family==1){
		// Shell and recursive anatomy: rings rotate at different phase offsets;
		// outer extremities flex as the radial organization changes.
		vec2 pivot=vec2(.40,.48);
		vec2 q=uv-pivot;float radius=length(q);
		float ring=floor(radius*15.0);
		float swing=(sin(ring*1.35+choreography*2.7)*.36+.19)*amount;
		q=rot(q,swing*exp(-radius*1.9));
		q*=1.0+sin(ring*2.1+choreography*4.0)*.12*amount;
		p=pivot+q;
		p.y+=smoothstep(.46,.94,uv.x)*sin(uv.x*21.0+choreography*3.8)*.065*amount;
		vec2 lattice=vec2(uv.x+uv.y*.577,uv.y*1.155)*19.0;
		vec2 tile=floor(lattice)+step(1.0,fract(lattice.x)+fract(lattice.y));
		f=.12+.74*hash21(tile);f=mix(f,distance(uv,vec2(.5))*1.4,.24);
	}else if(family==3){
		// Art: original brush-contours unfurl from independently bending strips.
		float strip=floor(uv.y*21.0);
		p.x+=sin(strip*.87+choreography*4.0)*amount*.07;
		p.y+=sin(uv.x*12.0+choreography*2.0)*amount*.025;
		f=.12+.72*fract(strip*.618+floor(uv.x*9.0)*.137);
	}else if(family==4){
		// Mold: tendrils spread from the grounding root, with deliberate growth bands.
		vec2 q=uv-vec2(.5,.88);
		float branch=sin(atan(q.y,q.x)*5.0+choreography*2.0);
		p.x+=branch*amount*.045*(1.0-uv.y);
		p.y+=sin(uv.x*14.0+choreography)*amount*.03;
		f=clamp(.16+.66*uv.y+.12*branch,0.08,.92);
	}else if(family==5){
		// Darkness: silhouette is swallowed from the edges, then returns.
		float wave=sin(uv.y*11.0+choreography*2.0+uv.x*9.0);
		p.x+=wave*amount*.065;
		p.y+=sin(uv.x*8.0+choreography)*amount*.04;
		f=clamp(.88-length(uv-vec2(.52,.52))*1.02+.08*wave,.08,.92);
	}else if(family==6){
		// Light: an expanding diffraction ring is bounded to the actual sprite.
		vec2 q=uv-vec2(.48,.45);float r=length(q);
		p=vec2(.48,.45)+rot(q,sin(r*12.0-choreography*2.0)*amount*.18);
		f=clamp(.1+r*1.22+.08*sin(atan(q.y,q.x)*8.0),.08,.92);
	}else if(family==7){
		// Altered: interlocking physical parts shift along small mechanical axes.
		vec2 tile=floor(uv*9.0);
		p+=vec2(sin(tile.y*2.1+choreography*2.0),cos(tile.x*1.6+choreography*2.0))*amount*.065;
		f=.10+.79*hash21(tile);
	}else{
		// Astral: separate diagonal planes fold around distinct local pivots.
		float seam=floor((uv.x+uv.y*.9)*12.0);
		float ridge=fract(seam*.381);
		vec2 local_pivot=vec2(clamp((seam+.5)/12.0-.37,.13,.87),.5);
		vec2 q=uv-local_pivot;
		p=local_pivot+rot(q,(ridge-.5)*.7*amount);
		p+=vec2(sin(seam*2.3+choreography)*.085,cos(seam*1.9+choreography)*.045)*amount;
		f=.08+.8*fract(seam*.381+floor(uv.y*7.0)*.17);
	}
	vec4 base=vec4(0.0);
	if(p.x>=0.0 && p.x<=1.0 && p.y>=0.0 && p.y<=1.0) base=texture(TEXTURE,p)*vertex_tint;
	float echo_alpha=echo.a*amount*.28*(1.0-base.a);
	base.rgb=mix(base.rgb,mix(echo.rgb,energy.rgb,.42),echo_alpha);
	base.a=max(base.a,echo_alpha*vertex_tint.a);
	float kept=1.0-smoothstep(f-.035,f+.035,disintegration);
	float edge=(1.0-smoothstep(.01,.08,abs(f-disintegration)))*smoothstep(.01,.1,disintegration)*(1.0-smoothstep(.9,1.0,disintegration));
	COLOR=vec4(mix(base.rgb,energy.rgb,edge*.9),base.a*max(kept,edge*.52));
}
