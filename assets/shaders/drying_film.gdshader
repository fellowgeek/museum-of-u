shader_type spatial;
render_mode cull_disabled;
uniform sampler2D emulsion : source_color, filter_linear_mipmap, repeat_enable;
instance uniform float sample_offset;
void fragment() {
	float frame = fract(UV.y*5.0);
	float edge = min(UV.x,1.0-UV.x);
	float perforation = abs(fract(UV.y*20.0)-.5);
	if (edge > .034 && edge < .11 && perforation < .26) { discard; }
	vec2 crop = vec2(UV.x*.52+sample_offset, frame*.52+floor(UV.y*5.0)*.083);
	float density = texture(emulsion,crop).g;
	float mask = smoothstep(.14,.17,edge)*smoothstep(.025,.055,min(frame,1.0-frame));
	ALBEDO = mix(vec3(.12,.054,.023),mix(vec3(.055,.021,.010),vec3(.58,.27,.090),1.0-density),mask);
	ROUGHNESS = .27;
}
