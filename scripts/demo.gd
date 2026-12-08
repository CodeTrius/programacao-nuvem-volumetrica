extends Node3D
## Demonstracao editavel: orbita com mouse + painel com sliders e salvar configuracoes.

const ARQUIVO_CONFIG: String = "user://nuvem_config.json"

@onready var nuvem: Node3D = $Nuvem3D
@onready var camera: Camera3D = $Camera3D

var angulo_horizontal: float = 0.12
var angulo_vertical: float = 0.16
var distancia: float = 44.0
var centro: Vector3 = Vector3(0.0, 0.2, 0.0)
var painel: PanelContainer
var status: Label
var controles: Dictionary = {}

const CAMPOS: Array = [
    ["Largura", "largura", 8.0, 80.0],
    ["Altura", "altura", 4.0, 45.0],
    ["Profundidade", "profundidade", 5.0, 55.0],
    ["Torre", "altura_torre", 0.0, 1.0],
    ["Base plana", "base_plana", 0.0, 1.0],
    ["Irregularidade", "irregularidade", 0.0, 1.0],
    ["Erosao", "erosao", 0.0, 1.0],
    ["Bordas suaves", "suavidade", 0.02, 0.7],
    ["Escala ruido", "escala_ruido", 0.5, 8.0],
    ["Densidade", "densidade", 0.01, 2.0],
    ["Tempestade", "tempestade", 0.0, 1.0],
    ["Veloc. vento", "velocidade_vento", 0.0, 1.0]
]

func _ready() -> void:
    _carregar()
    _criar_interface()
    _atualizar_camera()

func _input(event: InputEvent) -> void:
    if not is_instance_valid(painel):
        return
    if event is InputEventMouseButton:
        if painel.get_global_rect().has_point(event.position):
            return
        if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
            distancia = maxf(2.8, distancia * 0.88)
            _atualizar_camera()
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
            distancia = minf(115.0, distancia * 1.12)
            _atualizar_camera()
    elif event is InputEventMouseMotion:
        if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
            if painel.get_global_rect().has_point(event.position):
                return
            angulo_horizontal -= event.relative.x * 0.007
            angulo_vertical = clampf(angulo_vertical + event.relative.y * 0.007, -1.37, 1.37)
            _atualizar_camera()
    elif event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_R:
            angulo_horizontal = 0.12
            angulo_vertical = 0.16
            distancia = 44.0
            _atualizar_camera()

func _atualizar_camera() -> void:
    var direcao: Vector3 = Vector3(
        sin(angulo_horizontal) * cos(angulo_vertical),
        sin(angulo_vertical),
        cos(angulo_horizontal) * cos(angulo_vertical)
    )
    camera.position = centro + direcao * distancia
    camera.look_at(centro, Vector3.UP)

func _criar_interface() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    painel = PanelContainer.new()
    painel.position = Vector2(16, 16)
    painel.custom_minimum_size = Vector2(350, 0)
    painel.mouse_filter = Control.MOUSE_FILTER_STOP
    layer.add_child(painel)

    var margem := MarginContainer.new()
    margem.add_theme_constant_override("margin_left", 12)
    margem.add_theme_constant_override("margin_top", 12)
    margem.add_theme_constant_override("margin_right", 12)
    margem.add_theme_constant_override("margin_bottom", 12)
    painel.add_child(margem)

    var coluna := VBoxContainer.new()
    coluna.add_theme_constant_override("separation", 5)
    margem.add_child(coluna)

    var titulo := Label.new()
    titulo.text = "NUVEM 3D  |  EDITOR"
    titulo.add_theme_font_size_override("font_size", 20)
    coluna.add_child(titulo)

    var subtitulo := Label.new()
    subtitulo.text = "Mouse: arrastar = girar  |  roda = zoom  |  R = reset"
    subtitulo.add_theme_font_size_override("font_size", 11)
    coluna.add_child(subtitulo)

    coluna.add_child(HSeparator.new())
    for item in CAMPOS:
        _criar_controle(coluna, item[0], item[1], item[2], item[3])

    coluna.add_child(HSeparator.new())
    var presets := HBoxContainer.new()
    coluna.add_child(presets)
    for nome in ["Cumulus", "Tempestade", "Suave"]:
        var botao := Button.new()
        botao.text = nome
        botao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        presets.add_child(botao)
        botao.pressed.connect(_aplicar_preset.bind(nome))

    var botoes := HBoxContainer.new()
    coluna.add_child(botoes)
    var salvar := Button.new()
    salvar.text = "Salvar configuracao"
    salvar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    botoes.add_child(salvar)
    salvar.pressed.connect(_salvar)
    var restaurar := Button.new()
    restaurar.text = "Recarregar"
    restaurar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    botoes.add_child(restaurar)
    restaurar.pressed.connect(_recarregar)

    status = Label.new()
    status.text = "Volume real 3D • renderer Forward+"
    status.add_theme_font_size_override("font_size", 11)
    coluna.add_child(status)

func _criar_controle(pai: VBoxContainer, rotulo: String, nome: String, minimo: float, maximo: float) -> void:
    var linha := HBoxContainer.new()
    pai.add_child(linha)

    var label := Label.new()
    label.text = rotulo
    label.custom_minimum_size.x = 126.0
    linha.add_child(label)

    var slider := HSlider.new()
    slider.min_value = minimo
    slider.max_value = maximo
    slider.step = 0.01
    slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    linha.add_child(slider)

    var valor := Label.new()
    valor.custom_minimum_size.x = 45.0
    linha.add_child(valor)

    slider.set_value_no_signal(float(nuvem.get(nome)))
    valor.text = "%.2f" % slider.value
    slider.value_changed.connect(_valor_alterado.bind(nome, valor))
    controles[nome] = [slider, valor]

func _valor_alterado(valor: float, nome: String, saida: Label) -> void:
    nuvem.set(nome, valor)
    saida.text = "%.2f" % valor
    status.text = "Modificado (clique Salvar configuracao)"

func _atualizar_sliders() -> void:
    for nome in controles:
        var slider: HSlider = controles[nome][0]
        var label: Label = controles[nome][1]
        var valor: float = float(nuvem.get(nome))
        slider.set_value_no_signal(valor)
        label.text = "%.2f" % valor

func _aplicar_preset(nome: String) -> void:
    match nome:
        "Cumulus":
            nuvem.set("altura_torre", 0.70)
            nuvem.set("base_plana", 0.72)
            nuvem.set("densidade", 0.72)
            nuvem.set("tempestade", 0.06)
            nuvem.set("erosao", 0.34)
            nuvem.set("suavidade", 0.20)
        "Tempestade":
            nuvem.set("altura_torre", 0.95)
            nuvem.set("base_plana", 0.84)
            nuvem.set("densidade", 1.36)
            nuvem.set("tempestade", 0.89)
            nuvem.set("erosao", 0.18)
            nuvem.set("suavidade", 0.14)
        "Suave":
            nuvem.set("altura_torre", 0.48)
            nuvem.set("base_plana", 0.42)
            nuvem.set("densidade", 0.40)
            nuvem.set("tempestade", 0.0)
            nuvem.set("erosao", 0.57)
            nuvem.set("suavidade", 0.39)
    _atualizar_sliders()
    status.text = "Preset: %s (ainda nao salvo)" % nome

func _salvar() -> void:
    var dados: Dictionary = {}
    for item in CAMPOS:
        dados[item[1]] = nuvem.get(item[1])
    var arquivo := FileAccess.open(ARQUIVO_CONFIG, FileAccess.WRITE)
    if arquivo == null:
        status.text = "Erro ao salvar configuracao"
        return
    arquivo.store_string(JSON.stringify(dados, "  "))
    arquivo.close()
    status.text = "Configuracao salva para a proxima execucao"

func _carregar() -> void:
    if not FileAccess.file_exists(ARQUIVO_CONFIG):
        return
    var arquivo := FileAccess.open(ARQUIVO_CONFIG, FileAccess.READ)
    if arquivo == null:
        return
    var dados = JSON.parse_string(arquivo.get_as_text())
    if not dados is Dictionary:
        return
    for item in CAMPOS:
        var propriedade: String = item[1]
        if dados.has(propriedade):
            var valor: Variant = dados[propriedade]
            if (valor is float or valor is int) and is_finite(float(valor)):
                nuvem.set(propriedade, clampf(float(valor), float(item[2]), float(item[3])))

func _recarregar() -> void:
    _carregar()
    _atualizar_sliders()
    status.text = "Configuracao carregada"
