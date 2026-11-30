shader_type canvas_item;

uniform bool hollow = false;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	vec3 c = pixel.rgb;
	if (c.r > c.g * 2.5 && c.b > c.g * 1.5) {
		pixel.rgb = mix(vec3(0.11, 0.10, 0.24), vec3(0.53, 0.43, 0.82), c.r * c.r);
	}
	if (hollow) {
		float luminance = dot(pixel.rgb, vec3(0.299, 0.587, 0.114));
		pixel.rgb = mix(vec3(0.055, 0.068, 0.12), vec3(0.65, 0.80, 0.83), luminance);
	}
	COLOR = pixel * tint;
}
