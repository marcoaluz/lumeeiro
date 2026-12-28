# Entrega: bichos, efeitos, sementes e trilha de pólen
Copie de novo tudo da lista: `bicho_terras.gd`, `efeitos_terras.gd`, `bichos_terras.res`, `bichos_terras.py`, `bicho_asa.gdshader` e `terras_marca.gdshader` mudaram depois da última cópia que está em `lumeeiro`.

## Arquivos
**Alterados (pouco, o antigo não muda de aparência)**
- `scripts/bicho_modelo.gd`: constante `TERRAS` e uma linha em `criar()`, que passa os tipos novos para `BichoTerras`.
- `scripts/efeitos.gd`: cria `terras` (EfeitosTerras) em `montar()`, repassa nomes que não conhece em `solta()`, pula os tiros novos no laço antigo, ganha `marcas()` e o aquecimento dos novos.
- `scripts/semente_modelo.gd`: propriedade `tipo`; `lume` segue o caminho de sempre.

**Novos**
- `scripts/`: `bicho_terras.gd`, `efeitos_terras.gd`, `semente_terras.gd`, `polen_trilha.gd`
- `shaders/`: `bicho_rig.gdshaderinc`, `bicho_corpo`, `bicho_pelo`, `bicho_asa`, `bicho_fio`; `terras_fx.gdshaderinc`, `terras_coroa`, `terras_anel`, `terras_part`, `terras_som`, `terras_raio`, `terras_teia`, `terras_vagalumes`, `terras_projetil`, `terras_nuvem`, `terras_marca`, `terras_cortina`; `semente_terras`, `semente_sol`, `semente_cauda` (os demais `.gdshader`)
- `assets/malhas/bichos_terras.res` (9 MB: seis bichos, novelo, casulo, estrela, grão de pólen); `assets/texturas/bicho_asa_libelula.png`, `bicho_asa_leque.png` (2,3 MB)
- `ferramentas/terras/`: `bichos_base.py`, `bichos_terras.py`, `bichos_texturas.py`, `bichos_assar.gd`
- `testes/`: `bichos_palco.gd`, `bichos_palco.tscn`, `bichos_custo.gd`

Para refazer as malhas: `python3 ferramentas/terras/bichos_terras.py` e depois `cabeca.sh <projeto> -s ferramentas/terras/bichos_assar.gd`. Os `construido/bichos_terras.*` são só passagem: não vão no projeto.

## Como se usa
- **Altura:** `pos` é o centro do corpo. Pousado, ponha `pos.y = Mapa.altura + BichoTerras.PES[tipo]` (libélula 1,3; barata 0,28; gafanhoto 0,93; abelha 0,85; aranhinha 0,52).
- **Aranhinha:** solta o fio sozinha em `pula` e `ataca`. Se `e.ancora` (Vector3) existir, fica pendurada nesse ponto. O modo manso é relido quando muda o `id`.
- **`marcas`:** `k` 0 = apareceu, 1 = cai agora. O anel tracejado fino é até onde pega (`r`); o anel grosso vem de fora e encosta nele na hora do golpe. Até 24 por vez.
- **Forças de `solta`:** `respingo` tem coroa de raio perto de 3 x força (sapo: 3 a 4); `gotejo` 1, chamado a cada 0,08 s ou mais; `coaxo` = raio em unidades, e o anel leva 0,55 s + 0,018 s por unidade para chegar lá; `terra` 1 a 3; `teia_gruda` e `teia_rompe` usam `dir` como normal; `vagalumes` 1 (até 1,8 sobe mais alto), dura 7,5 s.
- **Estrela:** fica acesa 58 unidades acima do lugar dela e só cai quando o herói chega a 78. A regra continua com a posição de sempre.
- **PolenTrilha:** fica em espaço do mundo, pode ser filha de qualquer nó. Mostra 48 grãos à frente de `pegos`.
- **Palco:** opções no topo de `testes/bichos_palco.gd`. Rode com `"--fixed-fps 30 res://testes/bichos_palco.tscn"`; `--patrulha=330` conta pixels inválidos.

## Medido
- Script por quadro, 20 aleluias + 8 outros: 0,10 a 0,17 ms (mediana); limite pedido, 2 ms. Efeitos com 32 tiros novos, 12 marcas e tudo solto: 0,26 ms. Trilha: 0,14 ms.
- Patrulha com a câmera rente (bichos, efeitos, sementes, tiros, marcas): 330 quadros, e mais 220 depois da última mudança: nenhum pixel inválido.
- `testes/heroi_teste.gd` segue ok.
- Não medido: placa de vídeo de verdade. De perto, abelha e aranhinha passam de 50 mil triângulos cada; de longe os níveis de detalhe cortam.

## O que não ficou como eu queria
- A aranhinha é a menos visível no escuro a 25 unidades: depende do halo de `COR_BICHO`.
- Aleluia no sol forte puxa mais para palha do que para risco de luz.
- As marcas foram vistas só em chão plano; falta olhar no brejo (água transparente) e nas colinas do campo.
- Os bichos foram fotografados no palco, não dentro das terras novas.
- A guarda conta alguns pixels negativos em cena noturna (também com efeito antigo, como `impacto_casca`). Ela os zera; não achei a origem.

## Fotos (`oficina/fotos_ag/bichos/`)
- `v6/folha.jpg`: seis bichos a 25 unidades (sol e escuro, com vespa e mutuca), marcas em k 0,5 e 0,9, enxame
- `v5/m.jpg`: folha com bichos de perto, respingo, coaxo, raio, marcas e sementes
- `v5/s.jpg` aranhinha armando o bote, `v5/r.jpg` respingo, `v5/z.jpg` raio, `v4/s.jpg` rosto da aranhinha
