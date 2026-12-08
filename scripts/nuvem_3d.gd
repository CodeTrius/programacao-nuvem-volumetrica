@tool
extends Node3D
## Nuvem 3D procedural e parametrica para o renderer Forward+ do Godot 4.
## Ajuste as propriedades no Inspector, sem alterar o shader.

@export_group("Dimensoes (unidades Godot)")
@export_range(8.0, 80.0, 0.5) var largura: float = 28.0:
    set(valor):
        largura = valor
        _atualizar()
@export_range(4.0, 45.0, 0.5) var altura: float = 17.0:
    set(valor):
        altura = valor
        _atualizar()
@export_range(5.0, 55.0, 0.5) var profundidade: float = 15.0:
    set(valor):
        profundidade = valor
        _atualizar()

@export_group("Formato e textura")
@export_range(0.0, 1.0, 0.01) var altura_torre: float = 0.70:
    set(valor):
        altura_torre = valor
        _atualizar()
@export_range(0.0, 1.0, 0.01) var base_plana: float = 0.72:
    set(valor):
        base_plana = valor
        _atualizar()
@export_range(0.0, 1.0, 0.01) var irregularidade: float = 0.54:
    set(valor):
        irregularidade = valor
        _atualizar()
@export_range(0.0, 1.0, 0.01) var erosao: float = 0.34:
    set(valor):
        erosao = valor
        _atualizar()
@export_range(0.02, 0.7, 0.01) var suavidade: float = 0.20:
    set(valor):
        suavidade = valor
        _atualizar()
@export_range(0.5, 8.0, 0.05) var escala_ruido: float = 2.35:
    set(valor):
        escala_ruido = valor
        _atualizar()

@export_group("Atmosfera")
@export_range(0.01, 2.0, 0.01) var densidade: float = 0.72:
    set(valor):
        densidade = valor
        _atualizar()
@export_range(0.0, 1.0, 0.01) var tempestade: float = 0.06:
    set(valor):
        tempestade = valor
        _atualizar()
@export_range(0.0, 1.0, 0.005) var velocidade_vento: float = 0.012:
    set(valor):
        velocidade_vento = valor
        _atualizar()
@export var direcao_vento: Vector3 = Vector3(1.0, 0.0, 0.18):
    set(valor):
        direcao_vento = valor
        _atualizar()
@export var cor_nuvem: Color = Color(0.96, 0.976, 1.0, 1.0):
    set(valor):
        cor_nuvem = valor
        _atualizar()

func _ready() -> void:
    # Material individual para permitir varias nuvens sem controles compartilhados.
    if not Engine.is_editor_hint():
        var volume: FogVolume = get_node_or_null("FogVolume") as FogVolume
        if volume != null and volume.material != null:
            volume.material = volume.material.duplicate(true)
    _atualizar()

func _atualizar() -> void:
    if not is_node_ready():
        return
    var volume: FogVolume = get_node_or_null("FogVolume") as FogVolume
    if volume == null:
        return
    volume.size = Vector3(largura, altura, profundidade)
    var material: ShaderMaterial = volume.material as ShaderMaterial
    if material == null:
        return
    material.set_shader_parameter("densidade", densidade)
    material.set_shader_parameter("escala_ruido", escala_ruido)
    material.set_shader_parameter("erosao", erosao)
    material.set_shader_parameter("irregularidade", irregularidade)
    material.set_shader_parameter("suavidade", suavidade)
    material.set_shader_parameter("altura_torre", altura_torre)
    material.set_shader_parameter("base_plana", base_plana)
    material.set_shader_parameter("tempestade", tempestade)
    material.set_shader_parameter("velocidade_vento", velocidade_vento)
    material.set_shader_parameter("direcao_vento", direcao_vento)
    material.set_shader_parameter("cor_nuvem", cor_nuvem)
