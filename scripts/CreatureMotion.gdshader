shader_type canvas_item;
render_mode unshaded;
// Original artwork is sampled in its actual atlas region. The articulated
// movement is authored by morphology, anchored to the stable core.
uniform vec4 uv_rect = vec4(0.0,0.0,1.0,1.0);
uniform int family = 0;
uniform float appendage_start = 0.6;
uniform float phase = 0.0;
uniform float drive = 0.0; // 0 idle, positive anticipation/strike, negative recoil
uniform float facing = 1.0;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
	vec2 p=(UV-uv_rect.xy)/max(uv_rect.zw,vec2(0.0001));
	vec2 q=p;
	float edge=smoothstep(0.0,0.055,p.x)*smoothstep(0.0,0.055,1.0-p.x)*smoothstep(0.0,0.045,p.y)*smoothstep(0.0,0.045,1.0-p.y);
	if(family==1){
		// Art: upper mask and horn silhouette remain stable while the draped
		// cloth and tail curl, with left/right asymmetrical lag.
		float cloth=smoothstep(appendage_start,0.92,p.y);
		q.x-=cloth*(sin(phase*2.1-p.y*8.0+p.x*3.6)*0.037+drive*facing*0.046)*edge;
		q.y-=cloth*sin(phase*2.1+p.x*8.0-p.y*3.0)*0.023*edge;
	}else if(family==2){
		// Patterned: the spiral shell is rigid; separate tentacle regions
		// ripple along their lengths with phase offsets and responsive tension.
		float limbs=smoothstep(appendage_start,min(appendage_start+0.22,0.97),p.y);
		float wave=sin(phase*3.1+p.x*13.0-p.y*9.0);
		q.x-=limbs*(wave*0.034+drive*facing*0.052)*edge;
		q.y-=limbs*(cos(phase*2.6+p.x*13.0-p.y*5.0)*0.032+max(drive,0.0)*0.016)*edge;
	}else if(family==3){
		// Threshold: the crystalline center remains fixed; separate outer
		// planes hinge and fold. Top projections lag behind the body.
		float side=sign(p.x-0.5);
		float wing=smoothstep(0.13,0.43,abs(p.x-0.5))*smoothstep(0.16,0.40,p.y);
		float fold=sin(phase*2.6+side*0.42)*0.061+drive*0.077;
		q.x+=side*wing*fold*edge;
		q.y-=wing*cos(phase*2.6+side*0.42)*0.034*edge;
		float crest=(1.0-smoothstep(0.05,0.26,p.y))*smoothstep(0.06,0.31,abs(p.x-0.5));
		q.x-=crest*(sin(phase*1.8)*0.025+drive*facing*0.035)*edge;
	}else if(family==4){
		// Negative-light flame bends independently above the rigid wax shell.
		float flame=1.0-smoothstep(0.07,appendage_start,p.y);
		q.x-=flame*(sin(phase*2.4+p.y*10.0)*0.036+drive*facing*0.052)*edge;
		q.y-=flame*sin(phase*2.0+p.x*7.0)*0.013*edge;
		float legs=smoothstep(.65,.9,p.y)*(1.0-smoothstep(.9,.98,p.y));
		q.x-=legs*sin(phase*2.2+p.x*12.0)*0.011*edge;
	}
	else if(family==5){
		// Gravity: the central stone stays rigid while levitating fragments circulate.
		float outside=smoothstep(0.17,0.42,length(p-vec2(0.5,0.55)));
		q.x-=outside*(sin(phase*1.7+p.y*7.0)*.024+drive*facing*.027)*edge;
		q.y-=outside*cos(phase*1.7+p.x*5.0)*.04*edge;
	}else if(family==6){
		// Bristlet shifts the quills and paws, not the head or eyes.
		float paws=smoothstep(.67,.91,p.y);
		q.x-=paws*(sin(phase*6.0+p.x*12.0)*.018+drive*facing*.044)*edge;
		q.y-=paws*sin(phase*6.0+p.x*12.0)*.016*edge;
		float bristles=(1.0-smoothstep(.08,.46,p.y))*smoothstep(.35,.75,p.x);
		q.x-=bristles*sin(phase*2.4+p.y*9.0)*.025*edge;
	}else if(family==7){
		// The repeat echo leads the actual motion.
		float tail=(1.0-smoothstep(.20,.70,p.y))*smoothstep(.28,.7,p.x);
		q.x-=tail*(sin(phase*3.0+p.y*11.0)*.05+drive*facing*.035)*edge;
		q.y-=tail*cos(phase*3.0+p.x*8.0)*.025*edge;
	}else if(family==8){
		// The two surfaces articulate out of phase without moving the core.
		float plates=smoothstep(.14,.45,abs(p.x-.5));
		q.x-=plates*(sin(phase*2.2+sign(p.x-.5)*2.2)*.032+drive*facing*.045)*edge;
		q.y-=plates*cos(phase*2.2+p.x*8.0)*.026*edge;
	}else if(family==9){
		// Threshold family: keep the timber arch and brass core rigid.
		// The key-tail winds independently; the planted jointed feet and
		// hands shift just enough to show tension rather than a floating bob.
		float tail=smoothstep(.70,.94,p.x)*(1.0-smoothstep(.42,.76,p.y));
		q.x-=tail*(sin(phase*2.0+p.y*7.0)*.025+drive*facing*.036)*edge;
		q.y-=tail*cos(phase*2.0+p.y*7.0)*.021*edge;
		float joints=smoothstep(appendage_start,.91,p.y)*smoothstep(.13,.38,abs(p.x-.5));
		q.x-=joints*(sin(phase*1.8+p.x*11.0)*.012+drive*facing*.016)*edge;
	}
	if(q.x<0.0||q.y<0.0||q.x>1.0||q.y>1.0){COLOR=vec4(0.0);}
	else{COLOR=texture(TEXTURE,uv_rect.xy+q*uv_rect.zw)*tint;}
}
