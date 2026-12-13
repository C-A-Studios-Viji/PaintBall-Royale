shader_type spatial;
render_mode unshaded;
uniform sampler2D panorama : source_color,filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.);
void fragment(){
	vec3 r=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,normalize(NORMAL));
	vec2 uv=vec2(atan(r.x,-r.z)/TAU+.5,.5-asin(clamp(r.y,-1.,1.))/PI);
	vec3 env=texture(panorama,uv).rgb;
	ALBEDO=tint*(env*.95+vec3(.03,.04,.06));
}
