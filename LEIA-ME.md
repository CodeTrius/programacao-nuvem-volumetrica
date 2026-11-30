# Nuvem 3D volumétrica editável — Godot 4

Projeto Godot 4.3+ para visualizar e alterar uma nuvem **volumétrica**, ou seja, com densidade no espaço, não apenas uma imagem em um plano. Nuvens desse tipo podem ser vistas de qualquer direção e a câmera pode entrar no volume.

## Abrir

1. Extraia a pasta do ZIP.
2. Abra o **Godot 4** e selecione **Importar** > `project.godot` dentro desta pasta.
3. Confira que o projeto utiliza **Forward+** (não Mobile nem Compatibility).
4. Abra `demo.tscn` e pressione **F6** (cena atual) ou **F5** (projeto).
5. Arraste com botão esquerdo para girar em torno da nuvem, role para se aproximar, e tecle **R** para reiniciar a câmera.
6. Modifique os sliders. Clique **Salvar configuração** para persistir as mudanças entre execuções do projeto de demonstração.

## Importar no seu jogo

- Copie `nuvem_3d.tscn`, `scripts/nuvem_3d.gd` e `shaders/nuvem_volumetrica.gdshader` para o projeto Godot, mantendo as referências de caminhos ou corrigindo-as na importação.
- Instancie `nuvem_3d.tscn` onde quiser e modifique as propriedades em **Inspector**. O script `@tool` mostra alterações no editor (desde que haja um `WorldEnvironment` com fog volumétrico ligado).
- No `WorldEnvironment` do seu jogo, ative `volumetric_fog_enabled = true`, defina `volumetric_fog_density = 0.0` se não desejar névoa global, e ajuste `volumetric_fog_length` para incluir a nuvem.
- Use um `DirectionalLight3D` para iluminação. Múltiplas nuvens são possíveis duplicando a cena.

## O que você pode editar

- Largura, altura, profundidade e posição da nuvem.
- Altura da torre, base achatada, irregularidade e erosão do contorno.
- Ruído 3D, densidade, suavidade das bordas, cor, efeito de tempestade e velocidade/direção do vento.
- Presets Cumulus, Tempestade e Suave na demonstração.

Os controles modificam o **campo de densidade**. Não se trata de uma malha de vértices esculpível; para editar vértices individualmente é necessário um mesh separado. `assets/nuvem_malha_base.glb` e `assets/nuvem_malha_base.obj` são malhas auxiliares de referência para Blender, **não controlam** a nuvem volumétrica no Godot.

## Arquivos principais

- `demo.tscn`: cena de demonstração, céu, luz, câmera e interface de edição.
- `nuvem_3d.tscn`: cena reutilizável do volume.
- `shaders/nuvem_volumetrica.gdshader`: formato com múltiplos lobos e ruído 3D.
- `scripts/nuvem_3d.gd`: script `@tool` para editar no Inspector.
- `scripts/demo.gd`: interface, movimento da câmera e persistência local.
- `assets/nuvem_malha_base.glb`: malha 3D de referência editável no Blender.

## Limitações

- Requer Godot **Forward+** e GPU que suporte Vulkan. Não renderiza os volumes no modo Compatibility/Mobile.
- O nível de detalhe depende dos *froxels* da névoa volumétrica e da distância da câmera. Ao aumentar o campo de visão / tamanho da cena, detalhes finos podem desaparecer.
- É um sistema de volume local para nuvens próximas/médias, e não um simulador físico de meteorologia ou um sistema de nuvens de planeta inteiro.
- O protótipo foi criado sem executar Godot neste ambiente; se a versão local exibir mensagens de erro ou variações de iluminação, verifique primeiro o modo de renderização e as propriedades expostas.

Documentação oficial:
- https://docs.godotengine.org/en/4.4/tutorials/3d/volumetric_fog.html
- https://docs.godotengine.org/en/4.4/tutorials/shaders/shader_reference/fog_shader.html
