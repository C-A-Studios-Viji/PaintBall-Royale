shader_type spatial;
uniform sampler2D facade:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform float dusk=0.;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec3 n=mat3(INV_VIEW_MATRIX)*NORMAL;
	vec2 coord=vec2(abs(n.x)>.5?world.z:world.x,-world.y);
	vec3 col=texture(facade,coord/vec2(22.,56.)).rgb;
	float sky=smoothstep(4.,68.,world.y);
	float window=smoothstep(.08,.28,col.r-col.b);
	ALBEDO=col*mix(.52,1.1,sky);
	EMISSION=vec3(.1,.24,.36)*sky*(1.-dusk)+window*vec3(1.,.56,.23)*dusk;
	ROUGHNESS=.3;
}
