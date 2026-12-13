shader_type spatial;
render_mode cull_disabled;
uniform sampler2D ink:filter_linear_mipmap,repeat_disable;
uniform vec3 pigment:source_color;
uniform float flow=1.;
void fragment(){
	vec2 coord=UV;
	coord.y+=max(coord.y-.58,0.)*(1.-flow)*1.8;
	vec3 mask=texture(ink,coord).rgb;
	if(mask.b<.49 || coord.y>1.)discard;
	float edge=smoothstep(.46,.9,mask.b);
	float light=clamp(dot(mask.rg-.5,vec2(-1.,1.)),0.,1.);
	ALBEDO=pigment*mix(.51,1.,edge)+vec3(.78)*pow(light,1.8);
	NORMAL_MAP=vec3(mask.r,1.-mask.g,.96);
	EMISSION=pigment*.26;
	ROUGHNESS=.14;
	SPECULAR=.85;
}
