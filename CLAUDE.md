# Lumeeiro: guia para o Claude Code
Jogo em Godot 4.5.1, GDScript, Forward+ (só PC). Textos e nomes em português.

## Mapa do código
- `scripts/noite.gd` **toda a regra**, sem nada de tela: voo, combate, ondas, espreita, chefes, fuga, melhorias, salvar. 60 passos por segundo (`passo(entrada)`); o que aconteceu sai em `ev` como `[nome, posição, direção, valor]`.
- `scripts/fase.gd` (class Fase extends Noite) a regra das cinco terras novas: brejo, campo, gruta, copa, cerne. Sementes de cada lugar, espreitas, bichos de chão, os cinco chefes, a entrega do lume e, no Cerne, a decisão (`ESCOLHA`) e os 14 s da última luz (`ULTIMA`). `Mapa.troca(m)` vem antes de criar.
- `scripts/mapa_terras.gd` relevo, obstáculos, teias e sementes das terras novas; só `Mapa` fala com ele. `Mapa.mundo` diz onde estamos (0 é a mata).
- `scripts/palco_terras.gd` o que tela, som e painel fazem de diferente nas terras novas. `scripts/chegada.gd` a cena de chegada em cada uma.
- `scripts/terra_*.gd` e `scripts/clima_*.gd` cenário e luz de cada terra; têm a mesma interface de `mata.gd` e `clima.gd`. `Principal._monta_terra(m)` libera uma e monta outra.
- `scripts/mapa.gd` relevo, obstáculos, colisão, sementes e caminho de voo (A*). Fonte da verdade do espaço: a arte é modelada por cima dele.
- `scripts/robo.gd` joga sozinho. Serve de teste e anima o título.
- `scripts/principal.gd` liga regra, modelos, câmera, telas e som. Interpola entre passos. `_eventos()` transforma `ev` em efeito, som e tremor.
- **Cenas narradas**: `scripts/cena.gd` (class Cena) é a base: planos com tempo, legenda, voz, véu, barras, dois toques pulam. Filhas: `abertura.gd` (a colônia e a noite do Breu), `cena_meio.gd` (`resgate`, `rapto`, `muda`), `epilogo.gd` (o final, que troca de terra atrás do véu), `cena_vigia.gd` (CenaVigia: cada chefe se apresenta antes da luta, em até 15 s, uma vez por jornada; textos em `vigias`), `cena_rei.gd` (CenaRei: os dois caem, a família volta, ele vira o Besouro Rei; textos em `terras.cerne.rei`). Entre um plano e outro a última imagem se desfaz por cima (`_guarda_imagem`, `fusao`), a câmera respira (`_mao`) e de perto o fundo desfoca. Um plano é um método `_p_<nome>(s, k, dt)`; os textos estão em `data/noite.json` (`abertura`, `terras.gruta.cena`, `terras.copa.cena`, `mudas`, `epilogo`) como `[segundo, frase]`. Ensaiar uma só: `--robo --terra=3 --cena=resgate`, `--terra=4 --cena=rapto`, `--terra=N --cena=muda --muda=2`, `--terra=5 --cena=final`, `--terra=5 --cena=rei`, `--cena=vigia --vigia=louva|lacraia|urutau` (nas terras, `--terra=N --cena=vigia`); `--plano=2,5` escolhe os planos; `--fotos=PASTA --cada=1.5 --passo=1.5` fotografa.
- Depois do epílogo não há regra rodando (`n == null`): o próprio `Epilogo` fica vivo em `Principal._fundo` e mantém a estátua atrás do placar e dos créditos, até `_limpa()`.
- **A decisão** (`_comeca_escolha`): a tela apaga um instante e os três vão para o meio do salão; `calado` no painel esconde tudo menos legenda e ação. `CameraVoo.recua` abre o quadro para o Breu caber.
- **Evolução**: âmbar (`ambar`), ramos comprados (`arv`) e trocas de casca (`mudas`, 0 a 5) moram em `Noite`; `_recalcula()` é o único lugar que decide vida e lume máximos; preços e textos em `data/noite.json` (`evolucao`, `mudas`). `forma()` diz ao `HeroiModelo.forma()` como o corpo muda. A tela é `Interface.evolucao()`; quem abre é `Principal._abre_evolucao()`.
- **Estilos** (`ESTILOS`, `escolhe_estilo`, `mestre(e)` em `Noite`; textos em `estilos` de `data/noite.json`): um por ramo, livre no nível 2, mestre no 4. O corpo muda em `HeroiModelo` (`_es`, e `tinta` em `shaders/heroi_carapaca.gdshaderinc`).
- **Dificuldade**: `_grau()` (0 no louva-a-deus, 1 no Breu) endurece os chefes; `_sente()` diz quanto dói com a guarda aberta ou fechada; `_esquiva()` (investida na hora) chama `_brecha()`, que abre a guarda; `APERTO` (`noite.gd`) é o aperto das ondas por terra e `PESO` (`fase.gd`) o peso do golpe de cada chefe. Mexeu em algum? `testes/dureza_teste.gd` tem de continuar subindo de chefe em chefe.
- **Nada brota nem some**: bicho nasce crescendo e sai encolhendo (`NASCE`, `SAI` em `principal.gd`); pelo de chefe afina com a distância (`ChefeModelo.dois_pelos`); a qualidade não muda no meio de uma luta. Conferir com `testes/pulos.tscn`.
- **Pisco**: `pisco_aqui()` diz se ele voa junto (depois da gruta, e no Cerne só com a gaiola quebrada). Atira, repete o clarão e levanta o herói uma vez a cada flor.
- **A guia**: quem narra é a mãe do besouro, e isso só se descobre em `CenaRei` ("Era eu, filho"). Não entregue antes. No jogo ela ensina e avisa: `_guia_dica` fala junto de cada dica (`guia.dicas` de `data/noite.json`, sem tecla; nas terras, a própria dica), `_guia_atenta` escolhe os avisos que voltam (`guia.sempre`, com descanso entre um e outro) e `scripts/guia.gd` é a luz que aparece perto do herói enquanto ela fala, puxando para o objetivo.
- **O fim**: `ULTIMA` gasta a vida dele junto com a do Breu; em 4% sai `rei_cai` e começa a etapa `REI`: cena, `levanta_rei()`, e um golpe só (investida perto do Breu, ou 16 s) leva a `VENCIDA`. Ele não morre. O ouro (`forma().rei`) só existe dali em diante.
- **Narração**: um narrador só. `_conta(texto)` mostra a legenda e toca `assets/vozes/<md5>.ogg` (ou `.mp3`) se existir; sem voz o jogo funciona igual. As 234 frases já estão gravadas, em inglês, com a voz que o dono escolheu ("B", grave e sussurrada). O eco épico não está nos arquivos: são dois efeitos no barramento `Voz` (`som.gd`), fáceis de dosar. `Cena._cabe_a_voz()` estica os planos para caber a fala. Roteiro inteiro com direção em `docs/ROTEIRO.md` (`python ferramentas/gerar_vozes.py --roteiro` refaz). Gravar como história contada (o jeito em uso): `--ingles --voz ID --contada PASTA_DO_BRUTO` faz uma cena por vez e corta por frase (`ferramentas/narracao_contada.py`); o bruto fica em `D:/DEV/lumeeiro/amostras-de-voz/narracao-b-bruta`, e recortar dele não gasta crédito. Frase por frase: `--listar`, depois `--voz ID --amostra 6`, depois sem a amostra. O dono escolheu voz em inglês com legenda em português: use `--ingles`, que lê `data/narracao_en.json` (mudou uma frase em português? Mude a chave lá).
- `scripts/camera_voo.gd` encurta com suavidade quando há tronco atrás e sobe se ficar encurralada. Os materiais `heroi_*` e `chefe_*` somem em pontilhado rente à câmera (`colado()`): sem isso o casco tapa a tela de preto. Medir com `--robo --medecam`.
- `scripts/guarda_tela.gd` e `shaders/guarda.glsl` apagam pixels inválidos antes do brilho. Sem isso, um único NaN num material pisca a tela inteira de preto.
- `scripts/camera_voo.gd`, `semente_modelo.gd`, `heroi_modelo.gd`, `bicho_modelo.gd`, `chefe_modelo.gd`, `efeitos.gd`, `mata.gd`, `clima.gd`, `mar_de_copas.gd` (fuga e amanhecer) desenho. `interface*.gd` telas. `som.gd` som.
- **Música**: `calma` é o ambiente longo de cada terra (`mus_calma*.ogg`, feito na música da ElevenLabs por `ferramentas/gerar_ambiente.py`, que também emenda o laço); toca enquanto se procura sementes e dá lugar a `voo` quando a flor está perto. `vigia`, `rei_memoria` e `rei` são compostas em `ferramentas/audio_guia.py` e batem no segundo da cena (a coroa em 12,6 s). No Windows, `FFMPEG` diz onde está o ffmpeg.
- `scripts/dados.gd` opções, teclas, vibração do controle (`vibra`) e salvamento (`user://lumeeiro.json`, com a gravação anterior em `.bak`).
- `data/noite.json` flores, ondas, melhorias, textos, dicas e falas.
- `docs/CONTRATO.md` e `docs/CONTRATO2.md` e `docs/CONTRATO3.md` (expansões; o 3 tem a história do Breu) formato dos estados que a regra entrega aos modelos. `docs/GDD.md` o desenho do jogo.

## Provar que funciona
- Regra: `timeout 280 godot --headless -s testes/noite_teste.gd -- 1 1 0.8` (dificuldade 0 a 2, quantas noites, perícia 0 a 1). Tem de terminar em `RESULTADO: OK`.
- Dificuldade: `godot --headless -s testes/dureza_teste.gd -- chefe=teiu dif=1 per=0.35,0.6,0.85 n=4` (chefes: louva, lacraia, sapo, teiu, aranha, mariposa, breu; `chefe=ondas0` a `ondas5` mede só a defesa das flores; `estilo=farol` fixa o estilo). Diz tempo, vida perdida e quedas.
- Golpes novos, esquiva e estilos: `godot --headless -s testes/golpes_teste.gd`.
- Coisas que somem ou brotam: `godot res://testes/pulos.tscn -- --terra=2 --q=1 --quadros=400` anda com o tempo parado e acusa o que muda de um quadro para o outro (`--prova` mostra que ele enxerga). Custo de um chefe na placa: `testes/medir_chefe.tscn`.
- Terras novas, só a regra: `timeout 280 godot --headless -s testes/fase_teste.gd -- terra=1 dif=1 per=0.8` (`chefe` começa na luta; `trilha` mostra onde o robô está). `testes/terras_teste.gd` confere os mapas e se há caminho até tudo; `testes/preso_teste.gd` confere que nunca faltam sementes.
- Jornada: `godot --headless --fixed-fps 60 -- --robo --jornada --chegada --cenas --acelera=8` vai de terra em terra até `FIM DA JORNADA`. Uma terra só: `--robo --terra=3` (com `--chefe` começa na arena). Botões e salvamento: `res://testes/jornada_teste.tscn`.
- Jogo inteiro sem tela: `timeout 280 godot --headless --max-fps 60 -- --robo --acelera=40`. Tem de imprimir `AMANHECEU` sem `SCRIPT ERROR`.
- Fotos: `godot --resolution 1920x1080 -- --robo --fotos=PASTA --cada=10 --acelera=4`. `--etapa=4` começa com quatro flores acesas.
- Fotos em máquina lenta, com o jogo correndo no tempo certo: `godot --fixed-fps 30 --resolution 1280x720 -- --robo --salta --fotos=PASTA --terra=3 --cada=3 --quantas=12 --fim=600` só desenha os quadros fotografados. `--chefe` começa na luta, `--chegada` na cena de chegada, `--so=bote,salto` fotografa só durante essas ações.
- Som: `godot --headless res://testes/som_teste.tscn` confere se todo som pedido existe e se as trilhas emendam. Ouvir ninguém ouviu ainda.
- Menus e teclas: `godot --headless --fixed-fps 60 res://testes/menus_teste.tscn` (e `res://testes/telas_logica.tscn`, este sem `--fixed-fps`). Passa por título, pausa, foto, opções, salvar, morrer e noite sem fim.
- Numa placa de verdade: `godot res://testes/medir_fps.tscn -- --robo --terra=3 --saida=PASTA` mede quadros por segundo nas três qualidades, em voo e em combate; `medir_gasto.tscn -- --robo --terra=1 --q=2 [--onda] [--luzes]` congela um quadro e diz quantos ms custa cada efeito. Uma terra por vez, sem mais nada rodando. Na Copa, as travadas longas são o robô procurando caminho, não o jogo.
- Salvar, controle e voz: `res://testes/salvar_teste.tscn` (os erros de JSON são de propósito), `controle_teste.tscn` (com `--fixed-fps 60`), `voz_teste.tscn` (com `--max-fps 60`).
- Atalhos de cena: `--luta=louva|lacraia|espreita` junto de `--etapa=N`; `--etapa=5 --altura=20` começa na fuga; `--limpo` esconde a interface; `--qualidade=0..2`.
- Final do jogo: `--robo --terra=5 --etapa=9 --sobra=0.05` começa no Breu quase vencido, com a decisão logo depois (`--sobra` é a vida que resta a qualquer chefe). `--robo --cenas --terra=5 --cena=final` toca só o epílogo; `--plano=5,8` escolhe planos (a mata só existe com o 5 junto) e `--depois` segue até placar, créditos e título.
- Pixels inválidos: `godot --resolution 960x540 res://testes/patrulha.tscn -- --quadros=640` passa por todos os personagens e conta; `--pecas` testa malha por malha; no jogo, `--robo --contar`.
- Modelos isolados: `testes/atelie.tscn` (argumentos no topo de `atelie.gd`).

## Regras da casa
- Mudou a regra? Rode o teste da noite e o das terras nas três dificuldades.
- Água só no brejo (o dono pediu pântano). Nada de enchente ou tragédia no tema. Não é quebra-cabeça.
- Sem `if` de uma linha dentro de outro `if` de uma linha quando há `else`. Lambda de uma linha engole tudo depois do `;`.
- Em shader, nada de `normalize()` cru nem `pow()` de base negativa: use `nrm()` e `potz()`, e mantenha a linha `LIMPA` no fim do `fragment()`.
- Variável que vem de Dictionary precisa de tipo explícito (`var v: Vector3 = d.pos`).
- Script chamado com `-s` não carrega autoloads (`Dados`, `Som`).
- Textura nova de cenário entra com mipmaps e compressão de vídeo em alta qualidade (`compress/mode=2`, `high_quality=true`, `mipmaps/generate=true` no `.import`): sem isso o chão cintila de longe.
- Oclusão (SSAO) ligada pede MSAA 2X, nunca 4X: juntos, deixam blocos pretos de 8x8 na tela em placas AMD (visto numa RX 580, em metade dos quadros do Breu). Só a Copa leve usa 4X, porque lá não há oclusão e as nuvens leem a profundidade.
- Rode com `timeout`: erro em `_init` de SceneTree deixa o processo preso.
- Chave de API só no `.env` (fora do git) ou em variável de ambiente. Nunca em código, log ou relatório.

## Oficina do cenário (opcional, Python com numpy e Pillow)
As malhas de `assets/mata/*.res` saem de `ferramentas/mata_*`: `mata_exporta.gd` (relevo e obstáculos), depois `mata_formas.py`, `mata_plantas.py`, `mata_semeia.py`, e por fim `mata_assar.gd`. Se `Mapa` mudar de obstáculos, refaça nessa ordem, senão a colisão descola do visual.

Depois de assar malhas, `ferramentas/solta_malhas.gd` regrava os `.res` sem a compressão interna (carrega mais rápido e o zip final fica menor).
As terras novas saem de `ferramentas/terras/`, os chefes de `ferramentas/chefes/`, as trilhas e os sons de `ferramentas/audio_terras*.py`. Pedra do Campo com forma do Meshy: `ferramentas/pedra_meshy.gd` ajusta o GLB à colisão (os cinco modelos e a lista de qual pedra usa qual estão em `D:/DEV/lumeeiro/pedras-meshy`; para ver, `testes/terra_palco2.tscn -- --cams=pedra0,pedra15 --saida=PASTA`); se existir `assets/terras/campo/pedra_meshy_<id>.res`, ela substitui a de sempre. Como cada parte foi feita e como refazer: `docs/oficina/`.

## O que falta ver numa máquina de verdade
Quadros por segundo em placa real (tudo foi testado em Vulkan por software), sensação do mouse e do controle, volume da mistura de som, tela cheia em mais de um monitor.
