shader_type spatial;
uniform float sky_visibility = 1.;
uniform sampler2D plate : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 span = vec2(1.5,1.);
uniform vec4 mount : source_color = vec4(.81,.78,.68,1.);
varying vec3 face;
varying vec2 print_uv;
void vertex() {
	face = NORMAL;
	print_uv = vec2(.5+VERTEX.x/span.x,.5-VERTEX.y/span.y);
}
void fragment() {
	AO = sky_visibility;
	vec2 edge = (.5-abs(print_uv-.5))*span;
	float rim = min(edge.x,edge.y);
	vec2 image_size = vec2(textureSize(plate,0));
	vec2 aperture = span-vec2(.14)*min(span.x,span.y);
	vec2 picture = image_size*min(aperture.x/image_size.x,aperture.y/image_size.y);
	vec2 at = (print_uv-.5)*span/picture+.5;
	vec2 margin = (.5-abs(at-.5))*picture;
	float inside = smoothstep(0.,max(.0003,fwidth(rim)),min(margin.x,margin.y));
	float gilt = smoothstep(.006,.011,rim)*(1.-smoothstep(.016,.022,rim));
	vec3 frame = mix(vec3(.044,.027,.017),vec3(.46,.30,.12),gilt);
	bool front = face.z > .9;
	float paper = front ? smoothstep(.027,.034,rim) : 0.;
	vec3 print_color = texture(plate,clamp(at,.0,1.)).rgb;
	ALBEDO = mix(frame,mix(mount.rgb,print_color,inside),paper);
	EMISSION = print_color*inside*paper*.12;
	METALLIC = (1.-paper)*.45;
	ROUGHNESS = mix(.32,.78,paper);
}
