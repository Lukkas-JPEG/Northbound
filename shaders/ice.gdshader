shader_type spatial;
varying vec3 pos;
float rand2(vec2 c){return fract(52.982*fract(dot(c,vec2(.06711,.005837))));}
float field(vec2 p){
	vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	return mix(mix(rand2(i),rand2(i+vec2(1,0)),f.x),mix(rand2(i+vec2(0,1)),rand2(i+1.),f.x),f.y);
}
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=pos.xz;
	p.y+=.15*p.x+sin(p.x*.36)*.53;
	float drift=field(p*vec2(.14,.51));
	float detail=field(p*vec2(.57,3.2));
	float light=smoothstep(.66,.92,drift*.71+detail*.29);
	float pool=1.-smoothstep(.03,.45,drift+.08*detail);
	vec3 tint=mix(COLOR.rgb,vec3(.17,.56,.68),pool*.73);
	ALBEDO=mix(tint,vec3(1.),light*.71)*(.76+.22*drift+.07*detail);
	ROUGHNESS=.57+.29*detail;
	SPECULAR=.37;
}
