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
// Canonical regional sprites use artist-measured source-UV joint regions,
// independent of cropped battle/field rectangles and screen-facing flips.
uniform int regional_style = 0;
uniform bool regional_back = false;
uniform bool regional_enabled = true;
uniform int regional_mode = 0; // idle/strike/recoil/focus/guard/bind/victory/collapse/travel
float zone(vec2 p,vec2 center,vec2 limits){
 return 1.0-smoothstep(0.55,1.0,length((p-center)/limits));
}
vec2 rotation(vec2 p,float angle){
 float c=cos(angle),s=sin(angle);
 return vec2(c*p.x-s*p.y,s*p.x+c*p.y);
}
// Inverse sampling of a hinged part; the taper remains inside that same
// material and prevents stretching of the unweighted central silhouette.
vec2 hinge(vec2 p,vec2 joint,vec2 center,vec2 limits,float angle){
 return mix(p,joint+rotation(p-joint,-angle),zone(p,center,limits));
}
vec2 regional_pose(vec2 uv){
 // Keyling's tail and facial aperture mirror between independently drawn
 // views. The texture is never mirrored, only its anatomical coordinates.
 vec2 p=vec2(regional_back?1.0-uv.x:uv.x,uv.y);
 vec2 a=p;
 float power=max(0.0,drive);
 float recoil=max(0.0,-drive);
 float b=sin(phase*2.2);
 float guard=regional_mode==4?power:0.0;
 float strike=regional_mode==1?power:0.0;
 float focus=regional_mode==3||regional_mode==5?power:0.0;
 float victory=regional_mode==6?power:0.0;
 float collapse=regional_mode==7?power:0.0;
 float travel=regional_mode==8?1.0:0.0;
 float walk=sin(phase*9.0);
 if(regional_style==1||regional_style==2){
  // Umbrellit/Rainward: separately hinged front and shoulder umbrella
  // ribs close around a guard. The face remains stable beneath the canopy.
  float y=regional_style==1?.48:.27;
  float crest=regional_style==1?.33:.09;
  a=hinge(a,vec2(.50,y),vec2(.27,y+.02),vec2(.24,.24),-.055*b-(guard*.23+collapse*.12)+strike*.12);
  a=hinge(a,vec2(.56,y+.04),vec2(.76,y+.07),vec2(.25,.30),.045*sin(phase*2.0+.7)+guard*.23+collapse*.12-strike*.12);
  a=hinge(a,vec2(.47,y+.07),vec2(.47,crest+.01),vec2(.23,.18),.055*sin(phase*2.7+.9)+focus*.12+victory*.08-recoil*.13);
  // Alternating paws have their own opposing step phase. Contact is fixed
  // while standing, not lifted by the shared silhouette.
  a=hinge(a,vec2(.32,.75),vec2(.30,.88),vec2(.15,.17),(travel*.16*walk+strike*.08)*(1.0-guard));
  a=hinge(a,vec2(.69,.74),vec2(.71,.88),vec2(.15,.17),(-travel*.16*walk-strike*.08)*(1.0-guard));
 }else if(regional_style==3||regional_style==4){
  // Keyling/Locksmith: the brass winding tail turns at its real articulated
  // root; the key bit remains one contiguous metal piece with no rubber
  // stretching. The face plate and two visible claw joints have separate arcs.
  // Rigid key teeth and shaft: the mask has full weight distally and
  // tapers only at the basal hinge, rather than distorting the bit itself.
  vec2 tail_joint=vec2(.73,.67);
  float key_weight=smoothstep(.61,.74,p.x)*(1.0-smoothstep(.56,.75,p.y));
  float key_angle=.033*sin(phase*2.1+.8)-strike*.19-guard*.12-focus*.14+recoil*.08+victory*.08;
  a=mix(a,tail_joint+rotation(a-tail_joint,-key_angle),key_weight);
  a=hinge(a,vec2(.31,.58),vec2(.26,.43),vec2(.23,.23),-.035*b-strike*.12+recoil*.09);
  a=hinge(a,vec2(.32,.77),vec2(.23,.90),vec2(.21,.15),travel*.23*walk-strike*.15+guard*.09);
  a=hinge(a,vec2(.63,.76),vec2(.70,.89),vec2(.22,.15),-travel*.20*walk+strike*.20-guard*.10);
  if(regional_style==4){a=hinge(a,vec2(.30,.23),vec2(.24,.105),vec2(.23,.16),.095*sin(phase*2.5)+focus*.20+victory*.12);}
 }else if(regional_style==5){
  // Pagelet: the leading curled paper crest, real right page and forward
  // foot move independently, retaining the painted lines and glowing face.
  a=hinge(a,vec2(.50,.59),vec2(.53,.36),vec2(.25,.27),.085*sin(phase*2.9)-strike*.23+guard*.18+focus*.12);
  a=hinge(a,vec2(.57,.69),vec2(.80,.75),vec2(.24,.23),.095*sin(phase*3.0+1.3)+strike*.27-guard*.21+victory*.12);
  a=hinge(a,vec2(.29,.80),vec2(.21,.86),vec2(.17,.14),travel*.26*walk-strike*.12);
 }else if(regional_style==6){
  // Redactor: jaw and both fibrous shoulder membranes open in different
  // directions, then recoil from the active strike. Feet remain distinct.
  a=hinge(a,vec2(.39,.30),vec2(.29,.20),vec2(.23,.21),-.07*b-strike*.23+guard*.15+recoil*.14);
  a=hinge(a,vec2(.47,.42),vec2(.32,.41),vec2(.22,.25),.07*sin(phase*2.8+.4)+strike*.20-guard*.15);
  a=hinge(a,vec2(.57,.50),vec2(.74,.47),vec2(.23,.31),.07*sin(phase*2.5+1.7)+strike*.23-guard*.23);
  a=hinge(a,vec2(.27,.74),vec2(.22,.87),vec2(.12,.17),travel*.19*walk+strike*.12);
  a=hinge(a,vec2(.70,.72),vec2(.75,.86),vec2(.14,.19),-travel*.20*walk-strike*.13);
 }else if(regional_style==7||regional_style==8){
  // Knurl/Möbiform: the central architectural surround is stone, not
  // flexible cloth. Only the curved inner ribbon and distinct legs articulate.
  float cy=regional_style==7?.57:.42;
  a=hinge(a,vec2(.55,cy+.02),vec2(.69,cy+.02),vec2(.23,.20),.035*b+strike*.12-guard*.10+focus*.09-recoil*.08);
  a=hinge(a,vec2(.34,.78),vec2(.25,.91),vec2(.17,.13),travel*.17*walk-strike*.10+recoil*.10);
  a=hinge(a,vec2(.68,.77),vec2(.76,.91),vec2(.16,.13),-travel*.17*walk+strike*.09-recoil*.10);
 }else if(regional_style==9){
  // The Applause: independent resonant chambers unfold from an axial stem.
  // The separate upper/lower lobes alternate rather than scaling the body.
  a=hinge(a,vec2(.46,.35),vec2(.28,.30),vec2(.22,.26),-.075*sin(phase*2.3)-strike*.22+guard*.16-focus*.12);
  a=hinge(a,vec2(.54,.35),vec2(.72,.30),vec2(.22,.26),.075*sin(phase*2.3+.9)+strike*.22-guard*.16+focus*.12);
  a=hinge(a,vec2(.47,.55),vec2(.26,.65),vec2(.22,.24),-.068*sin(phase*2.3+1.8)-strike*.26+guard*.15-collapse*.14);
  a=hinge(a,vec2(.54,.55),vec2(.74,.65),vec2(.22,.24),.068*sin(phase*2.3+2.7)+strike*.26-guard*.15+collapse*.14);
  a=hinge(a,vec2(.50,.22),vec2(.51,.10),vec2(.16,.15),.06*sin(phase*3.0)+focus*.16+victory*.12);
 }
 return vec2(regional_back?1.0-a.x:a.x,a.y);
}
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
	vec2 p=(UV-uv_rect.xy)/max(uv_rect.zw,vec2(0.0001));
	vec2 q=p;
	float edge=smoothstep(0.0,0.055,p.x)*smoothstep(0.0,0.055,1.0-p.x)*smoothstep(0.0,0.045,p.y)*smoothstep(0.0,0.045,1.0-p.y);
	if(regional_style>0){
  if(regional_enabled){q=(regional_pose(UV)-uv_rect.xy)/max(uv_rect.zw,vec2(0.0001));}
 }else if(family==1){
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
