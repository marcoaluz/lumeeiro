# Entrega: a Tecelã e a Mariposa Imperatriz
## Arquivos novos
- Scripts: `scripts/chefe_aranha.gd`, `scripts/chefe_mariposa.gd`
- Shaders: `shaders/chefe_aranha_comum.gdshaderinc` (usado pelos dois), `chefe_aranha_{pele,pelo,olho,vidro,gaiola,enxame,fio,fita}.gdshader`, `shaders/chefe_mariposa_forma.gdshaderinc`, `chefe_mariposa_{asa,pele,antena,tromba,po,arco}.gdshader`. A Mariposa usa também `chefe_aranha_pelo` e `chefe_aranha_olho`.
- Malhas: `assets/malhas/chefe_aranha.res` (6 MB, 225 mil triângulos com o pelo de perto e o de longe; só um aparece por vez), `assets/malhas/chefe_mariposa.res` (3,6 MB, 130 mil)
- Texturas: `assets/texturas/chefe_aranha_vidro.png`, `chefe_mariposa_{a,ad,t,td}.webp` (0,9 MB ao todo na Mariposa) e os `.import`
- Oficina: `ferramentas/chefes/{pelo,aranha,mariposa,mariposa_asas}.py`, `ferramentas/chefes/forja2.sh`, `ferramentas/chefe_forja2.gd`. Refazer: `python3 ferramentas/chefes/mariposa_asas.py`, depois `GODOT=... ferramentas/chefes/forja2.sh aranha mariposa`, depois `--import`.
- Testes: `testes/chefes_palco2.gd/.tscn` (fotos; opções no topo do arquivo), `testes/chefes_confere2.gd` (CPU e ossos, sem tela)
## Alterado
- `scripts/chefe_modelo.gd`: `aranha` e `mariposa` em `BICHOS` (vale também para `preparar`).
