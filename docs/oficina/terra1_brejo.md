# Entrega parcial: O Brejo
Estado: monta, desmonta e monta de novo sem erro; usa só o contrato (mesma interface de Mata e Clima). Copa em andamento na mesma pasta (os arquivos já carregam).

## Arquivos novos
- `scripts/terra_brejo_copa.gd` (class TerraBrejoCopa extends Mata): base das duas terras.
- `scripts/terra_brejo.gd` (class TerraBrejo).
- `scripts/clima_brejo_copa.gd` (class ClimaBrejoCopa extends Clima; `clima.gd` NÃO foi mexido), `scripts/clima_brejo.gd` (class ClimaBrejo).
- `shaders/brejo_*.gdshader`, `shaders/brejo_{onda,ceu,casca}.gdshaderinc`.
- `assets/terras/brejo/{formas,plantas,semeadura,relevo}.res`; `assets/texturas/brejo_*` (com `.import`).
- `ferramentas/terras/bc_*.{py,gd}`, `ferramentas/terras/brejo_*.py`.
- `testes/terra_palco1.gd/.tscn`.
Nada antigo foi alterado. Reaproveita `assets/mata/plantas.res` e texturas `mata_*`, `clima_*`.

## Como usar
```
Mapa.troca(Mapa.BREJO)
var clima := ClimaBrejo.new(); add_child(clima); clima.montar(cam); clima.qualidade(q)
var terra := TerraBrejo.new(); add_child(terra); terra.montar(q)
terra.flor(i, abertura, vida); terra.mostrar(j, dt); clima.progresso(acesas / 3.0); clima.mostrar(j, dt)
terra.onda(pos, forca)   # 0.2 asa rasante, 1 mergulho do herói, 4 a 6 salto do Sapo (até 12 anéis vivos; chamadas coladas são ignoradas)
```
- `clima.flores([a, b, c])` aceita 3 valores. Ao trocar de terra: `terra.queue_free(); clima.queue_free()` e montar a outra.
- A água já faz sozinha o sopro das asas embaixo do herói (usa `j.h.pos`); vitórias-régias, aguapés e ninfeias balançam com os anéis.
- Oficina: `bc_exporta.gd -- brejo`, `brejo_texturas.py`, `brejo_formas.py`, `brejo_plantas.py`, `brejo_semeia.py`, `bc_assar.gd -- brejo`, `--import`.
