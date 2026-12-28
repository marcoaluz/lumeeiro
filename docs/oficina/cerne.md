# O Cerne: como foi feito e como refazer
O oco da Árvore-Mãe. A verdade do espaço é `Mapa.CERNE` (`scripts/mapa_terras.gd`, `_cerne()`); a arte só veste aqueles volumes. Mudou o mapa? Refaça tudo na ordem abaixo, senão a colisão descola do que se vê.

## Refazer
```
godot --headless --path . -s ferramentas/terras/campo_exporta.gd -- cerne   # construido/cerne: altura, obstáculos
cd ferramentas/terras
python3 cerne_texturas.py [lenho] [arena]      # assets/texturas/cerne_lenho_*, cerne_arena
python3 cerne_formas.py [formas] [plantas]     # parede, fibras, costelas, galerias, varais; e os moldes
python3 cerne_semeia.py                        # splat do chão e onde vai cada peça (precisa das formas)
cd ../.. && godot --headless --path . -s ferramentas/terras/campo_assar.gd -- cerne [formas plantas semeadura relevo]
godot --headless --path . --import
godot --headless --path . -s testes/cerne_teste.gd     # tem de dar RESULTADO: OK
```
## Quem faz o quê
- `cerne_lugar.py`: decide os lugares. `raio_parede(azimute, altura)` é a parede de `Mapa.altura` lida de lado (até 150; acima ela se fecha devagar até sumir no escuro). `ALVOS` = onde cada fio de luar toca o chão; a seteira sai do cruzamento do raio com a parede. `CASAS` = as casinhas (parede, costelas, fibras), sorteadas em volta de cada lampião.
- `cerne_formas.py`: `forma_parede` (16 gomos, fibras gigantes e nós), `feixe` (fibra ou costela: cordões torcidos), `galeria` (tronco roído e oco), `casa(0..3)`, `lampiao_grande`, `gaiola`, `piche`, `orelhao`, `ambar`, `casca`. Desvio máximo da colisão: 0,36 até a altura 66; acima, onde ninguém chega, a madeira se solta mais.
- As casinhas são ocas de verdade: a malha da parede leva em UV2 a posição de cada ponto em relação à porta mais perto e o shader fura ali (`cerne_lenho.gdshaderinc`). Por isso mudar `CASAS` pede refazer `formas` e `semeadura` juntas.
- Texturas: `cerne_lenho_rel.webp` e `cerne_arena.webp` = inclinação (RG), altura (B) e **canais de seiva no alfa** (de 0,10 a 1: o importador apagaria a cor onde o alfa é zero). `cerne_splat.png` = resina preta, serragem, oclusão, micélio.
## A luz
- `seiva_em(p)` em `cerne_comum.gdshaderinc`: a frente nasce no centro da arena (0), corre o chão (até 0,2) e sobe (até 1).
- A resina preta não tem brilho especular: a lanterna do herói tem tamanho e estouraria a superfície lisa inteira. O molhado é pintado em `breu_brilho()`.
- `TerraCerne.seiva_v` e `ClimaCerne.breu_v` são estáticas: é por elas que terra e clima se enxergam. Zeram ao montar e ao sair da árvore.
## Fotografar
`testes/terra_palco2.tscn -- --terra=cerne --cams=tudo --saida=PASTA [--acesas] [--seiva=1] [--apagao=1] [--gk=0.6 --gb=1] [--livre=px,py,pz,ox,oy,oz com --cams=livre]`
Câmeras: inicio, voo, olhos0..2 (altura dos olhos do herói), fibra, vila0..2, casa0..2, arena, gaiola, ambar0.., galeria0.., dentro0.., costela0.., cascas0..2, subida, mapa, flor0..2, aberta0..2.
