shader_type spatial;
uniform sampler2D stone:repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec3 tone:source_color;
uniform float wet=0.;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=world.xz;
	float r=length(p);
	float v=texture(stone,p/6.4).r;
	float tile=texture(stone,p/30.).r;
	vec3 base=tone*(v+.16)*(.87+tile*.21);
	float lane=abs(abs(p.x)-9.2);
	if(lane<1.85 || abs(p.y)>24.)base*=vec3(.59,.67,.76);
	if(r<8.)base*=1.14;
	if(abs(r-7.72)<.04 || abs(r-7.37)<.045 || abs(lane-1.86)<.042)base=vec3(.87,.87,.82);
	if(abs(r-7.54)<.096)base=vec3(.06,.14,.22);
	if(abs(p.x)<.058 && mod(abs(p.y),1.7)<.82 && r>8.)base=vec3(.94,.95,.98);
	if(abs(p.y)<.083 && r>8.)base=vec3(1.,.48,.03);
	float shade=smoothstep(.0,3.2,length(vec2((abs(p.x)-4.15)*1.2,p.y)));
	base*=.57+.43*shade;
	ALBEDO=base*(1.-wet*.32);
	ROUGHNESS=mix(.74,.13+v*.22,wet);
}
