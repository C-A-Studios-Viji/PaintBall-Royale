shader_type sky;
uniform vec3 sky_top_color:source_color = vec3(.055,.24,.61);
uniform vec3 sky_horizon_color:source_color=vec3(.6,.8,1.);
uniform sampler2D clouds:repeat_enable,filter_linear_mipmap;
void sky(){
	float h=max(EYEDIR.y,0.);
	vec3 col=mix(sky_horizon_color,sky_top_color,sqrt(h));
	vec2 plane=EYEDIR.xz/(h+.12);
	float noise=texture(clouds,plane*.17+vec2(.48,.1)).r;
	float alpha=smoothstep(.47,.73,noise)*smoothstep(.11,.34,h);
	COLOR=mix(col,sky_horizon_color*1.22,alpha*.86);
}
