shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, fog_disabled;
uniform sampler2D ridge : source_color, filter_linear_mipmap, repeat_enable;
varying vec3 camera_offset;
void vertex() {
	camera_offset = CAMERA_POSITION_WORLD - NODE_POSITION_WORLD;
	bool in_lounge = camera_offset.y > -3.7 && length(camera_offset.xz) <= 43.0;
	POSITION = in_lounge ? PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.) : vec4(2.,2.,2.,1.);
}
void fragment() {
	float altitude = smoothstep(-3.7,-1.2,camera_offset.y);
	vec3 ray = normalize((INV_VIEW_MATRIX * vec4(-VIEW,0.0)).xyz);
	vec2 uv = vec2(atan(ray.z,ray.x)/TAU + .51, acos(clamp(ray.y,-1.0,1.0))/PI);
	ALBEDO = texture(ridge,uv).rgb;
	ALPHA = altitude;
}
