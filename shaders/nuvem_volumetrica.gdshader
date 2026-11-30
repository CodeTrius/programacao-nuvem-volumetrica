shader_type fog;

// Nuvem inteiramente volumetrica (sem billboard nem fundo 2D).
// UVW eh a coordenada 3D normalizada do volume.

uniform sampler3D ruido_3d : filter_linear, repeat_enable;
uniform float densidade : hint_range(0.01, 2.0) = 0.62;
uniform float escala_ruido : hint_range(0.5, 8.0) = 2.35;
uniform float erosao : hint_range(0.0, 1.0) = 0.26;
uniform float irregularidade : hint_range(0.0, 1.0) = 0.42;
uniform float suavidade : hint_range(0.02, 0.7) = 0.22;
uniform float altura_torre : hint_range(0.0, 1.0) = 0.60;
uniform float base_plana : hint_range(0.0, 1.0) = 0.72;
uniform float tempestade : hint_range(0.0, 1.0) = 0.08;
uniform float velocidade_vento : hint_range(0.0, 1.0) = 0.025;
uniform vec3 direcao_vento = vec3(1.0, 0.0, 0.18);
uniform vec4 cor_nuvem : source_color = vec4(0.96, 0.976, 1.0, 1.0);

float bolha(vec3 p, vec3 centro, vec3 raio) {
    float d = length((p - centro) / raio);
    return 1.0 - smoothstep(0.72, 1.06, d);
}

void fog() {
    vec3 p = UVW * 2.0 - vec3(1.0);

    // Conjunto de lobos, base ampla e torre central de uma nuvem cumulus.
    float massa = 0.0;
    massa = max(massa, bolha(p, vec3( 0.00,-0.18, 0.00), vec3(0.77,0.47,0.67)));
    massa = max(massa, bolha(p, vec3(-0.49,-0.09, 0.08), vec3(0.52,0.44,0.49)));
    massa = max(massa, bolha(p, vec3( 0.46,-0.06,-0.10), vec3(0.53,0.46,0.49)));
    massa = max(massa, bolha(p, vec3(-0.20, 0.12,-0.25), vec3(0.47,0.50,0.40)));
    massa = max(massa, bolha(p, vec3( 0.25, 0.21, 0.16), vec3(0.47,0.48,0.48)));
    massa = max(massa, bolha(p, vec3(-0.22, 0.06, 0.39), vec3(0.46,0.42,0.41)));

    float torre = 0.0;
    torre = max(torre, bolha(p, vec3(0.00,0.34,-0.07), vec3(0.36,0.54,0.33)));
    torre = max(torre, bolha(p, vec3(0.15,0.61,-0.10), vec3(0.29,0.36,0.29)));
    torre = max(torre, bolha(p, vec3(-0.14,0.50,0.13), vec3(0.31,0.37,0.28)));
    massa = max(massa, torre * altura_torre * 1.4);

    // Erosao/fractal em 3 escalas: protege o volume contra uma silhueta lisa.
    vec3 deslocamento = direcao_vento * TIME * velocidade_vento;
    vec3 uv = UVW * escala_ruido + deslocamento;
    float a = texture(ruido_3d, uv).r;
    float b = texture(ruido_3d, uv * 2.17 + vec3(0.33,0.17,0.51)).r;
    float c = texture(ruido_3d, uv * 4.23 + vec3(0.57,0.07,0.31)).r;
    float turbulencia = (a - 0.5) * 0.75 + (b - 0.5) * 0.3 + (c - 0.5) * 0.13;

    float borda = massa + irregularidade * turbulencia;
    borda -= erosao * (1.0 - a) * 0.25;
    float nuvem = smoothstep(0.05, 0.05 + suavidade * 2.0 + 0.16, borda);

    // Cumulus: base relativamente plana, centro opaco, topo irregular.
    float limite_inferior = mix(-0.96, -0.50, base_plana);
    float mascara_base = smoothstep(limite_inferior - 0.10, limite_inferior + 0.15, p.y);
    nuvem *= mascara_base;

    // Cinza frio na base, branco nas areas altas; luz principal vem do sol.
    float topo = smoothstep(-0.55, 0.72, p.y);
    vec3 sombra = vec3(0.48, 0.57, 0.69);
    vec3 cor = cor_nuvem.rgb * mix(vec3(0.77,0.82,0.90), vec3(1.0), topo);
    cor = mix(cor, sombra, tempestade * (1.0 - topo) * 0.8);

    ALBEDO = cor;
    DENSITY = densidade * nuvem * (0.72 + 0.32 * a);
    EMISSION = cor * 0.018 * nuvem;
}
