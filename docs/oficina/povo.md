# Oficina do povo: evolução do herói, Pisco, estátua, colônia e ovo
Tudo sai de campos de distância (SDF) em Python, na mesma base do herói (`criaturas_base.py`), depois é simplificado e assado em `.res` com níveis de detalhe. Precisa de `pip install numpy scipy scikit-image numba meshoptimizer opencv-python pillow`.

## Refazer
```
cd ferramentas/povo
python3 texturas.py gravura sinais      # assets/texturas/heroi_gravura.png e estatua_sinais.png
python3 heroi_forma.py                  # 1 min. Vista de barro em /tmp/forma.png (cheia) e /tmp/forma0.png (de nascença)
python3 vagalume.py                     # 8 s.   /tmp/pisco.png
python3 estatua.py                      # 80 s.  /tmp/est.png. Rascunho: estatua.py .016 90000 (não grava)
python3 povo.py                         # 20 s.  /tmp/povo.png e /tmp/fil.png
cabeca.sh <projeto> -s ferramentas/povo/assar.gd -- heroi_forma vagalume_pisco estatua_ambar povo_colonia
```
Depois `--headless --import`. A vista de barro (`forja.ve`) mostra a forma sem abrir o Godot: use antes de fotografar.

## Como cada peça funciona
- **Evolução:** cada vértice de `forma_*` guarda em CUSTOM0 quanto falta para voltar à forma de nascença (escondida na casca) e a hora de crescer; em CUSTOM1, a normal de lá. `heroi_forma.gdshader` só mistura. O chifre velho é cortado no shader quando o novo aparece. As gravuras vêm de `heroi_gravura.png` (distância à linha): R élitro, G dorso, B arabesco, A faixas das patas.
- **Troca de casca:** `heroi_casco.gdshader` quebra a própria malha do herói em células e as joga longe; não há malha de cacos.
- **Pisco:** peças com nós, como o herói. A lanterna marcha quatro camadas para dentro do vidro (veias, células e nuvens).
- **Estátua:** o herói com chifre, elmo e ombreiras da forma cheia, posado e fundido num bloco só. A luz do peito e a da lanterna já vêm medidas: `estatua.py` anda de cada vértice até a luz e conta quanto âmbar há no caminho. Mudou a pose ou o lugar da luz? Refaça, e copie `peito` e `lanterna` (impressos no fim) para `estatua.gd`.
- **Povo:** uma malha por tipo; os pivôs vão em CUSTOM0/1 e a pose sai de `povo_corpo.gdshader`. Para um parente novo, acrescente uma linha em `TIPOS` e um chifre em `chifres()`, e o tamanho em `BesouroPovo.TAM`.

## Fotografar
```
foto.sh <projeto> 1280x720 "--fixed-fps 60 res://testes/povo_palco.tscn" -- --saida=PASTA --cenas="nome:heroi:paira:frente:1;nome:pisco:olha:rosto;nome:estatua:1/1:est;nome:familia:olha:frontal;nome:ovo:0.4:frontal"
```
As opções estão no topo de `testes/povo_palco.gd`.

## Cuidados
- No Godot a face da frente gira no sentido do relógio; `forja.grava` já inverte o índice. Malha fechada feita com `grade()` pode sair do avesso: passe por `.fora()`.
- Cor pintada no vértice (Pisco) é sRGB e vira linear no shader.
