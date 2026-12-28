# Oficina: o Breu
Refazer tudo: `python3 ferramentas/chefes/breu_tex.py` (texturas) e `GODOT=... ferramentas/chefes/breu.sh` (malha, uns 30 s), depois `--import`. Precisa de numpy, scipy, numba e OpenCV.

## Como é feito
1. **Forma** (`breu_forma.py`): cada peça é um campo de distância. Seções em superelipse com perfil ao longo do eixo, quilhas como carreiras de tubérculos (`dentes`), granulação grossa espalhada na superfície (`espalha`), dentes e espinhos em cone, talhos subtraídos. `malha()` tira a casca e `acaba()` calcula normal, sombra de contato, quina e vão. Membros e cauda saem retos (osso para -Y, dorso -Z).
2. **Montagem** (`breu.py`): põe cada peça no seu osso (cada placa é rígida; só a pleura mistura dois ossos), cria juntas de couro, olhos, a coroa (o chifre do herói, pela mesma conta de `criaturas_heroi.py`), fio de teia, cera, cerdas e musgo, e grava os atributos que o shader lê (lista no topo do arquivo).
3. **Forja** (`chefe_breu_forja.gd`): a escultura sai com 460 mil triângulos iguais; o simplificador do Godot junta os das partes lisas até o teto (meta `teto`) e cria os níveis de longe.

## Onde mexer
- Tamanho e pose da coroa: `HA`, `za` e o laço `CHIF` em `breu.py`. `BRASA` diz qual chifre ainda tem brasa.
- Comprimento da cauda: `CSEG` em `breu_forma.py`. O script lê da malha.
- Poses: tabelas `M_*` (mão) e `C_*` (cauda, em graus) no topo de `chefe_breu.gd`; tempos em `_alvos`.
- Luz: `ciano()` e `chega()` em `chefe_breu_comum.gdshaderinc` (cor e avanço); a soma `q` em `chefe_breu_casca.gdshader` (quanto acende cada parte: pele, grão, quina, veia, junta).

## Provar
- `godot --headless -s res://testes/chefe_breu_confere.gd`
- `godot --resolution 1280x720 res://testes/chefe_breu_palco.tscn -- --gruta --heroi --cenas=espera:0.5:tres:0.8,ferrao:0.6:lado:0.8 --saida=PASTA` (opções no topo do arquivo; `--passeio=200 --contar` procura pixel inválido)
