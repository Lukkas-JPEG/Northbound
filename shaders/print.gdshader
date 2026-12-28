shader_type canvas_item;
uniform float grain=.7;
void fragment(){
	vec3 c=texture(TEXTURE,UV).rgb;
	float h=fract(52.982*fract(dot(floor(UV/TEXTURE_PIXEL_SIZE),vec2(.06711,.005837))));
	COLOR=vec4(mix(c,floor(c*63.+h)/63.,grain),1.);
}
