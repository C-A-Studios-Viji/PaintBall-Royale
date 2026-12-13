shader_type spatial;
render_mode unshaded,depth_draw_never;
void fragment(){
	vec2 p=abs(UV*2.-1.);
	float r=pow(pow(p.x,4.)+pow(p.y,4.),.25);
	ALBEDO=vec3(.012,.026,.055);
	ALPHA=(1.-smoothstep(.49,1.,r))*.57;
}
