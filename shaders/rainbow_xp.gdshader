shader_type canvas_item;

uniform float xp: hint_range(0.0, 1.0) = 1.0;
uniform float speed: hint_range(0.0, 10.0) = 0.25;


vec3 hsv2rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void fragment() {
	COLOR.rgb *= hsv2rgb(vec3(UV.x*xp - TIME*speed, 1.0, 1.0));
}
