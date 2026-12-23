shader_type canvas_item;
// O próprio sprite do objeto, em azul claro e translúcido, com um contorno branco por fora.
// Quem desenha deixa uma folga de 1 pixel em volta da textura.

uniform vec4 cor : source_color = vec4(0.494, 0.941, 1.0, 1.0);

void fragment() {
	float perto = 0.0;
	vec4 original = vec4(0.0);
	for (int i = 0; i < 5; i++) {
		vec2 lado = vec2(float(i == 0) - float(i == 1), float(i == 2) - float(i == 3));
		vec2 uv = UV + lado * TEXTURE_PIXEL_SIZE;
		if (uv.x >= 0.0 && uv.y >= 0.0 && uv.x < 1.0 && uv.y < 1.0) {
			vec4 ponto = textureLod(TEXTURE, uv, 0.0);
			perto = max(perto, ponto.a);
			if (i == 4) {
				original = ponto;
			}
		}
	}
	if (original.a >= 0.5) {
		// Um pouco do desenho aparece, para reconhecer o objeto.
		float claro = dot(original.rgb, vec3(0.3, 0.59, 0.11));
		COLOR = vec4(cor.rgb * mix(0.65, 1.05, claro), 0.5);
	} else {
		COLOR = vec4(1.0, 1.0, 1.0, step(0.5, perto) * 0.95);
	}
}
