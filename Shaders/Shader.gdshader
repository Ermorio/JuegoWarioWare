shader_type canvas_item;

uniform sampler2D pantalla: hint_screen_texture, filter_linear_mipmap;

uniform float distorsion: hint_range(0, 1) = 0;
uniform float borroso: hint_range(0, 1) = 0;
uniform float filtro: hint_range(0, 1) = 0;
uniform float velocidadColor: hint_range(0.0, 2.0) = 0.3;

vec3 hsv2rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void fragment() {
	vec2 uv = SCREEN_UV;

	// Distorsión
	uv.x += sin(uv.y * 20.0 + TIME * 2.0) * 0.015 * distorsion;
	uv.y += cos(uv.x * 15.0 + TIME * 1.5) * 0.01 * distorsion;

	// Borroso
	vec3 col = textureLod(pantalla, uv, borroso * 3.0).rgb;

	// Filtro de color que cambia con el tiempo
	vec3 tinte = hsv2rgb(vec3(fract(TIME * velocidadColor), 0.8, 1.0));
	col = mix(col, col * tinte, filtro * 0.6);

	COLOR = vec4(col, 1.0);
}