# Entrega: O Brejo e A Copa
Nenhum arquivo antigo foi alterado (`clima.gd` e `mata.gd` intactos: herdei deles). Tudo abaixo é novo.

## Arquivos
- `scripts/terra_brejo_copa.gd` (TerraBrejoCopa extends Mata), `scripts/clima_brejo_copa.gd` (ClimaBrejoCopa extends Clima): base das duas.
- `scripts/terra_brejo.gd`, `scripts/clima_brejo.gd`, `scripts/terra_copa.gd`, `scripts/clima_copa.gd`.
- `shaders/brejo_*` (agua, casca, tora, chao, planta, vitoria, ninfeia, fatuo, ceu; .gdshaderinc: onda, ceu, casca), `shaders/copa_*` (nuvens, ceu, chao, folha, lunar, mae; .gdshaderinc: ceu).
- `assets/terras/brejo/*.res` (27,7 MB), `assets/terras/copa/*.res` (11,4 MB); `assets/texturas/brejo_*` e `copa_*` com `.import` (cerca de 9 MB ao todo).
- `ferramentas/terras/bc_*.py|gd`, `brejo_*.py`, `copa_*.py` (`copa_ve.py` = prévia do céu e das nuvens sem abrir o Godot).
- `testes/terra_palco1.gd/.tscn` (argumentos no topo).
Reaproveita `assets/mata/plantas.res`, texturas `mata_*` e `clima_*`. Rode `--import` depois de copiar (class_name novos).

## Uso (igual nas duas terras)
```
Mapa.troca(Mapa.BREJO)                      # ou Mapa.COPA; sempre antes de montar
var clima := ClimaBrejo.new(); add_child(clima); clima.montar(cam); clima.qualidade(q)
var terra := TerraBrejo.new(); add_child(terra); terra.montar(q)
terra.flor(i, abertura, vida); terra.mostrar(j, dt); clima.progresso(acesas / 3.0); clima.mostrar(j, dt)
```
`TerraBrejo`/`TerraCopa` são Mata e `ClimaBrejo`/`ClimaCopa` são Clima: variáveis tipadas continuam valendo. Trocar de terra: `queue_free()` nos dois e montar os outros. `clima.flores([a, b, c])` aceita 3 valores.
- **Brejo:** `terra.onda(pos, forca)`: 0,2 asa rasante; 1 mergulho do herói; 4 a 6 salto do Sapo. Até 12 anéis; chamadas coladas são ignoradas. O sopro das asas sob o herói é automático.
- **Copa, terra:** `terra.flor_mae(v)`: 0 botão .. 1 aberta. Quem anima é quem chama (6 a 10 s fica bonito). Ao passar de 0,35 uma onda de ouro corre a 46 u/s por ilhas e nuvens.
- **Copa, clima:** `clima.amanhecer(v)`: sol em `Clima.SOL_AZ`, de -3 a 7,5 graus; `clima.relampago(pos, forca)`: 1 = perto e forte (só x e z contam); os de longe acontecem sozinhos (`clima.raios_sozinhos = false` cala); `clima.lua_dir()`: vetor unitário do mundo para a lua (disco de 12 graus, a 21 graus de altura).
- Enquadramento do fim: câmera em `Mapa.ARENA - SOL_AZ * 34`, uns 12 acima do chão da coroa, olhando para `ARENA + SOL_AZ * 40` na mesma altura, fov 62: Flor-Mãe na frente, sol atrás.
