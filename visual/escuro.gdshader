shader_type canvas_item;
// Escurece tudo, menos os retângulos claros e os círculos de luz. Coordenadas em pixels da sala.

const int MAIS_LUZES = 16;
uniform vec2 tamanho = vec2(960.0, 540.0);
uniform vec4 claros[4];
uniform int quantos_claros = 0;
// x, y, raio.
uniform vec3 luzes[MAIS_LUZES];
uniform int quantas_luzes = 0;
uniform float escuridao = 0.84;
uniform vec3 cor = vec3(0.03, 0.02, 0.08);

void fragment() {
	vec2 lugar = floor(UV * tamanho);
	float quanto = escuridao;
	for (int i = 0; i < quantos_claros; i++) {
		vec4 area = claros[i];
		if (lugar.x >= area.x && lugar.y >= area.y && lugar.x < area.x + area.z && lugar.y < area.y + area.w) {
			quanto = 0.0;
		}
	}
	for (int i = 0; i < quantas_luzes; i++) {
		float distancia = distance(lugar, luzes[i].xy);
		// Em degraus, para combinar com os pixels.
		float parte = clamp((distancia - luzes[i].z * 0.55) / (luzes[i].z * 0.45), 0.0, 1.0);
		quanto = min(quanto, escuridao * floor(parte * 4.0 + 0.999) / 4.0);
	}
	COLOR = vec4(cor, quanto);
}
