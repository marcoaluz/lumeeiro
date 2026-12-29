# As carapaças dos quatro besouros

Cada estilo do jogo é um besouro com corpo próprio. As peças vieram do Meshy (240 créditos) e foram cortadas para vestir o corpo que já existia: patas, abdome, lanterna, olhos e animação são os de sempre.

## Caminho
1. `python ferramentas/couracas_meshy.py` pede as formas e as texturas. **Gasta crédito.** A chave vem do `.env`. Os GLB ficam em `D:/DEV/lumeeiro/couracas-meshy`.
2. `python ferramentas/couracas_corta.py` separa cada GLB em peito, élitro e chifre, ajusta ao corpo, tira o fundo chato (`oco`) e grava as 24 texturas `assets/texturas/couraca_*`. Não gasta nada: pode repetir à vontade.
3. `godot --headless -s ferramentas/couracas_forja.gd` grava `assets/malhas/couracas.res`.
4. Texturas novas entram com `compress/mode=2`, `high_quality=true` e `mipmaps/generate=true`.

## No jogo
- `scripts/heroi_couraca.gd` só carrega um besouro quando ele é escolhido. A tabela `PELE` tem a cara de cada um: brilho, metal, brasa, ganho de cor.
- `cresce` faz a carapaça nascer da raiz para a ponta. As peças velhas recolhem na mesma medida (`_cobre`, em `heroi_modelo.gd`).
- `ponta` diz onde fica a ponta do chifre, para o cristal do Raio de Sol nascer no lugar certo.
- A força que cada um acumula (`h.garra`, de 0 a 1) acende a brasa entre as placas: dá para ver no corpo quando está cheia.

## Conferir
- Fotos: `testes/povo_palco.tscn`, câmeras `gfrente` e `gtras`.
- No jogo: `--robo --terra=2 --chefe --estilo=ariete` (ou `muralha`, `vendaval`, `farol`). Com `--cena=muda --muda=2 --estilo=farol` a carapaça nasce no estouro da casca.
- Regra: `testes/golpes_teste.gd`, e `testes/dureza_teste.gd` com `estilo=`.
