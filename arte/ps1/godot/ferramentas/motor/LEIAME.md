# Motor enxuto

`web_enxuto.zip` é o Godot 4.6-stable para navegador, sem as partes que este jogo não usa (física 2D/3D, navegação, realidade virtual, botões e janelas avançados, formatos de arquivo extras). Baixa em 5,2 MB no lugar de 9,6 MB.

- O projeto já aponta para ele em `export_presets.cfg` (`custom_template/release`).
- Para refazer: baixe o código do Godot 4.6-stable e o emsdk 4.0.20 e rode `GODOT=... EMSDK=... bash faz.sh size thin`. O zip sai em `bin/`.
- **Peças que não existem aqui:** `SubViewportContainer`, `Label3D`/`RichTextLabel` e outros controles avançados, corpos de física, `NavigationAgent`. Se o jogo passar a usar alguma, tire o corte em `faz.sh` e refaça.

Godot Engine: licença MIT, © Juan Linietsky, Ariel Manzur e colaboradores. https://godotengine.org/license
