shader_type spatial;
render_mode unshaded;
uniform sampler2D panorama:source_color,filter_linear_mipmap,repeat_enable;
uniform vec3 accent:source_color;
void fragment(){
	vec3 r=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,normalize(NORMAL));
	vec2 uv=vec2(atan(r.x,-r.z)/TAU+.5,.5-asin(clamp(r.y,-1.,1.))/PI);
	vec3 env=texture(panorama,uv).rgb;
	float gloss=pow(1.-abs(dot(VIEW,NORMAL)),3.);
	ALBEDO=mix(accent*vec3(.26,.11,.12),accent,smoothstep(-.25,.55,r.y))*(.46+env*1.21)+vec3(gloss*.8)+env*.09;
}
