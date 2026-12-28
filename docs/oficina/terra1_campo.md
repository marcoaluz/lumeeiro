# Entrega: O Campo de Sol (terra2)
Estado: carrega e roda sem erro; monta, solta e monta de novo sem vazar.
## Arquivos novos
- `scripts/terra_campo.gd` (class TerraCampo), `scripts/clima_campo.gd` (class ClimaCampo extends Clima; `clima.gd` não foi alterado)
- `shaders/campo_*` (comum, luz, chao, capim, petala, miudo, talo, folha, fiapo, barro, tora, borboleta, lampiao, brasa, clarao, ceu, nevoa, gaviao, semente)
- `assets/terras/campo/*.res` (cabecas, formas, plantas, semeadura, relevo), `assets/texturas/campo_*` (petalas, relva_cor, relva_rel, ceu, splat, gaviao) e os `.import`
- `ferramentas/terras/campo_*` (oficina), `testes/terra_palco2.gd/.tscn`
- Usa também `assets/mata/plantas.res` e as texturas `mata_*` e `clima_ruido.png`.
## Como usar
- `Mapa.troca(Mapa.CAMPO)` antes de criar. `TerraCampo` tem a interface de `Mata`: `montar(q)`, `mostrar(j, dt)`, `flor(i, abertura, vida)` com i 0..2, `ja(b)`, `alto(b)` (não faz nada), `qualidade(q)`.
- `ClimaCampo` tem a interface de `Clima`: `montar(cam)`, `mostrar`, `progresso`, `ameaca`, `amanhecer`, `flores([3 valores])`, `foco`, `ja`, `acima`, `clarao`, `qualidade`, `foto`, `brilho_tela`.
- Gavião: `clima.gaviao(pos: Vector2, raio: float, forca: float)` todo quadro enquanto ele passa; `raio` = meia envergadura (24 fica bom); a ave olha para onde `pos` anda; `forca` 0 desliga. É sombra de verdade: cai em chão, plantas, herói, chefe e bruma, e esfria a imagem sozinha (não precisa de `ameaca`).
- Refazer malhas: `campo_exporta.gd -- campo`, `campo_formas.py`, `campo_plantas.py`, `campo_semeia.py`, `campo_assar.gd -- campo`. Texturas: `campo_texturas.py`.
