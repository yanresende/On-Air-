shader_type canvas_item;
// A névoa cobre tudo, menos em volta de quem joga nesta tela.

uniform vec2 centros[4];
uniform int quantos = 0;
uniform float raio = 64.0;
uniform float forca = 0.0;

varying vec2 lugar;

void vertex() {
	lugar = VERTEX;
}

void fragment() {
	// Três anéis, para combinar com o desenho em pixels.
	float coberto = 1.0;
	for (int i = 0; i < quantos; i++) {
		float longe = distance(floor(lugar), centros[i]);
		float aqui = longe < raio ? 0.0 : (longe < raio + 10.0 ? 0.35 : (longe < raio + 20.0 ? 0.7 : 1.0));
		coberto = min(coberto, aqui);
	}
	COLOR = vec4(COLOR.rgb, COLOR.a * coberto * forca);
}
