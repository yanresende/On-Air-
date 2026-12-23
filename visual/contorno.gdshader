shader_type canvas_item;
// Pinta só o contorno do desenho, por fora. Quem desenha deixa uma folga em volta da textura.

uniform vec4 cor : source_color = vec4(1.0);
const int LARGURA = 2;

void fragment() {
	float perto = 0.0;
	float dentro = 0.0;
	for (int y = -LARGURA; y <= LARGURA; y++) {
		for (int x = -LARGURA; x <= LARGURA; x++) {
			vec2 uv = UV + vec2(float(x), float(y)) * TEXTURE_PIXEL_SIZE;
			// Os cantos ficam cortados, e fora da textura não há nada.
			if (abs(x) + abs(y) <= LARGURA + 1 && uv.x >= 0.0 && uv.y >= 0.0 && uv.x < 1.0 && uv.y < 1.0) {
				float alfa = textureLod(TEXTURE, uv, 0.0).a;
				perto = max(perto, alfa);
				if (x == 0 && y == 0) {
					dentro = alfa;
				}
			}
		}
	}
	COLOR = vec4(cor.rgb, perto >= 0.5 && dentro < 0.5 ? cor.a : 0.0);
}
