# Entrega: Campo de Sol e Gruta das Teias (terra2)
As duas terras carregam e rodam sem erro, montam, soltam e montam de novo sem vazar objetos. `clima.gd`, `mata.gd` e `mapa*.gd` não foram alterados.
## Arquivos novos
- `scripts/terra_campo.gd`, `scripts/clima_campo.gd`, `scripts/terra_gruta.gd`, `scripts/clima_gruta.gd` (e `.uid`)
- `shaders/campo_*`, `shaders/gruta_*` (`.gdshader`, `.gdshaderinc` e `.uid`)
- `assets/terras/campo/*.res` (cabecas, formas, plantas, semeadura, relevo: 23 MB) e `assets/terras/gruta/*.res` (formas, plantas, semeadura, relevo: 14 MB)
- `assets/texturas/campo_*` e `assets/texturas/gruta_*` com os `.import` (cerca de 6,5 MB cada terra)
- `ferramentas/terras/campo_*` e `gruta_*` (oficina); `testes/terra_palco2.gd/.tscn`
- Dependem de arquivos da mata: `assets/mata/plantas.res`, texturas `mata_*`, `clima_ruido.png`, shaders `mata_*`, `clima_ar`, `clima_lente`.
## Uso além do contrato
- `Mapa.troca(...)` antes de criar as classes. Só há 3 flores: `flor(i)` ignora i >= 3 e `clima.flores()` lê 3 valores.
- Campo: `clima.gaviao(pos: Vector2, raio, forca)` todo quadro enquanto passa (raio = meia envergadura, 24 fica bom; `forca` 0 desliga). É sombra de verdade e já esfria a imagem; não precisa somar `ameaca`.
- Gruta: `terra.rompe_teia(i)` (0,6 s) e `terra.inteiras(lista: Array[bool])`, na ordem de `MapaTerras.teias()`. `terra.teias[i].inteira` diz o estado. A ameaça mingua os cristais: `TerraGruta` lê `j.ameaca`, `ClimaGruta` usa `ameaca()`.
- `alto()` não faz nada nas duas terras.
- Oficina: `campo_exporta.gd -- campo|gruta`, depois os `.py` da terra (texturas, formas, plantas, semeia) e `campo_assar.gd -- campo|gruta`.
- Palco: `testes/terra_palco2.tscn -- --terra=campo|gruta --cams=tudo --saida=PASTA --prog= --ameaca= --qualidade= [--remonta]`.
