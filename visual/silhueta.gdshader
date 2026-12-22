shader_type canvas_item;
// O próprio sprite do objeto, em azul claro e translúcido, com o contorno tracejado.

uniform vec4 cor : source_color = vec4(0.494, 0.941, 1.0, 1.0);

void fragment() {
	vec4 original = texture(TEXTURE, UV);
	vec2 ponto = floor(UV / TEXTURE_PIXEL_SIZE);
	float vizinhos = 1.0;
	for (int i = 0; i < 4; i++) {
		vec2 lado = vec2(float(i == 0) - float(i == 1), float(i == 2) - float(i == 3));
		vec2 uv = UV + lado * TEXTURE_PIXEL_SIZE;
		bool fora = any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)));
		vizinhos = min(vizinhos, fora ? 0.0 : texture(TEXTURE, uv).a);
	}
	float borda = 1.0 - step(0.5, vizinhos);
	float traco = step(mod(ponto.x + ponto.y, 6.0), 3.5);
	// Um pouco do desenho aparece, para reconhecer o objeto.
	float claro = dot(original.rgb, vec3(0.3, 0.59, 0.11));
	vec3 dentro = cor.rgb * mix(0.65, 1.05, claro);
	COLOR = vec4(mix(dentro, cor.rgb, borda), step(0.5, original.a) * mix(0.55, 0.55 + 0.45 * traco, borda));
}
