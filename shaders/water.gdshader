shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec3 deep : source_color = vec3(.04,.26,.45);
uniform vec3 shelf : source_color = vec3(.09,.76,.78);
uniform vec3 sun : source_color = vec3(1.);
uniform float storm;
uniform float dark;
uniform bool head;
uniform vec2 beam;
uniform float aurora;
uniform vec3 boat;
uniform vec2 heading;
uniform vec2 lights[8];
varying vec3 world;
float hash(vec2 p){return fract(52.982*fract(dot(p,vec2(.06711,.005837))));}
float noise(vec2 p){
	vec2 f=fract(p);p=floor(p);f=f*f*(3.-2.*f);
	return mix(mix(hash(p),hash(p+vec2(1,0)),f.x),mix(hash(p+vec2(0,1)),hash(p+1.),f.x),f.y);
}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float d=texture(depth_tex,SCREEN_UV).r;
	vec4 floorpos=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,d,1.);
	float depth=max(0.,VERTEX.z-floorpos.z/floorpos.w);
	vec2 p=world.xz;
	float t=TIME*(.46+storm);
	float swell=noise(p*.17+vec2(t*.12,0.));
	float ripple=noise(p*vec2(.72,4.7)+vec2(swell,t))+noise(p*vec2(.38,2.4)-t*.6)*.45;
	float edge=depth+.33*ripple;
	float shallow=exp(-edge*.29);
	float band=floor(7.*(shallow+swell*.22+ripple*.085))/7.;
	vec3 c=mix(deep,shelf,band*band);
	float glint=smoothstep(1.16,1.27,ripple);
	float path=exp(-abs(p.x-boat.x-7.+swell*6.)*.26);
	c+=sun*(glint*(.09+path*.72)+.034*path*ripple);
	c+=shelf*.1*step(1.06,ripple);
	float froth=1.-smoothstep(.34,.53,edge);
	vec2 v=p-boat.xy;
	float aft=-dot(v,heading)*sign(boat.z);
	float side=abs(dot(v,vec2(heading.y,-heading.x)));
	float wake=abs(side-1.4-max(aft+1.,0.)*.31);
	froth+=min(1.,abs(boat.z)*.21)*smoothstep(-4.,-1.,aft)*(1.-smoothstep(2.,13.,aft))*(1.-smoothstep(.12,.53,wake)+step(3.,aft)*(1.-smoothstep(0.,2.3,side)))*ripple;
	c=mix(c,sun*.6+shelf*.45,clamp(froth,0.,1.));
	for(int i=0;i<8;i++){
		vec2 r=p-lights[i];
		c+=vec3(1.,.39,.075)*dark*step(-.3,r.y)*exp(-abs(r.x+ripple*1.6-1.)*1.65-abs(r.y)*.25)*ripple*ripple;
	}
	vec2 ray=p-vec2(16.,-9.);
	float beamlight=smoothstep(.963,.996,dot(normalize(ray),beam))*smoothstep(3.,13.,length(ray))*(1.-smoothstep(18.,39.,length(ray)));
	float front=head?smoothstep(.92,.994,dot(normalize(v),heading))*(1.-smoothstep(6.,16.,length(v))):0.;
	c+=vec3(1.,.72,.35)*(.06+dark)*ripple*(.24*beamlight+.19*front);
	c+=aurora*vec3(.04,.35,.24)*pow(.5+.5*sin(p.x*.3+swell*4.+t*.3),4.)*ripple;
	ALBEDO=c;
	ALPHA=mix(.48,1.,smoothstep(0.,2.8,depth));
}
