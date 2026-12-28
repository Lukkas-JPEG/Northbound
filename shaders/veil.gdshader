shader_type canvas_item;
uniform float snow;
uniform vec2 sos;
uniform float blink;
uniform float fog;
uniform float night;
uniform float gold;
uniform float north;
uniform float aurora;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
float rnd(vec2 c){return fract(52.982*fract(dot(c,vec2(.06711,.005837))));}
float cloud(vec2 p){
	vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	return mix(mix(rnd(i),rnd(i+vec2(1,0)),f.x),mix(rnd(i+vec2(0,1)),rnd(i+1.),f.x),f.y);
}
void fragment(){
	vec2 p=SCREEN_UV;
	vec3 c=texture(scene,p).rgb;
	float rim=pow(length((p-.5)*1.41),2.);
	float haze=cloud(p*vec2(3.,6.)-vec2(TIME*.093,0.));
	float x=p.x+p.y*.34;
	float streak=cloud(vec2(x*8.+TIME*.087,1.))*.66+cloud(vec2(x*31.+TIME*.13,5.))*.34;
	float shine=pow(max(0.,1.-p.y),2.)*streak;
	vec3 air=mix(vec3(.78,.91,.94),vec3(.28,.39,.64),night);
	air=mix(air,vec3(.98,.69,.42),gold*.74);
	float mist=(.15+north*.26+fog*.59)*shine+fog*(rim*.51+.15*haze);
	c=mix(c,air,clamp(mist,0.,.79));
	c=mix(c,vec3(dot(c,vec3(.25,.59,.16)))*vec3(.87,1.02,1.06),north*.15+fog*.32);
	c+=shine*gold*vec3(.18,.073,.014);
	c+=aurora*vec3(.055,.38,.29)*shine;
	vec2 drift=p*vec2(55.,38.)-TIME*vec2(5.+fog*27.,9.);
	vec2 cell=floor(drift);
	vec2 local=fract(drift)-.5;
	local.x-=local.y*(fog*1.9+.21);
	float flake=1.-smoothstep(.015,.105,length(local*vec2(.9,1.26)));
	c=mix(c,vec3(.93,.99,1.),flake*step(1.-snow*.35,rnd(cell))*.59);
	c*=1.-.146*rim;
	c+=(rnd(FRAGCOORD.xy)-.5)*.018;
	float range=length((p-sos)*vec2(1.78,1.));
	c=mix(c,vec3(1.,.062,.033),blink*(.77*exp(-range*135.)+.18*exp(-range*29.)));
	COLOR=vec4(c,1.);
}
