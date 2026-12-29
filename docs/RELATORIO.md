# Relatório de polimento, 28 de dezembro de 2026

Primeira vez que o jogo roda e é medido numa placa de vídeo de verdade: Radeon RX 580, i3-8100, 16 GB, 1920x1080 em tela cheia, sem sincronia vertical, Godot 4.5.1, robô jogando.

## Quadros por segundo

Quadros por segundo na RX 580 (mediana), já com os ajustes. No Ultra: antes → **depois**.

| Terra | Leve, voo | Leve, combate | Alta, voo | Alta, combate | Ultra, voo | Ultra, combate |
|---|---|---|---|---|---|---|
| Mata | 88 | 77 | 59 | 44 | 22 → **33** | 16 → **31** |
| Brejo | 65 | 60 | 38 | 36 | 12 → **25** | 12 → **26** |
| Campo | 92 | 67 | 57 | 45 | 22 → **31** | 17 → **28** |
| Gruta | 85 | 81 | 59 | 58 | 26 → **41** | 20 → **32** |
| Copa | 72 | 61 | 62 | 35 | 22 → **36** | 21 → **29** |
| Cerne | 100 | 95 | 56 | 49 | 40 → **53** | 32 → **40** |

Leitura: **Leve** e **Alta** são jogáveis. **Ultra** deixou de ser inviável, mas nesta placa ainda é para foto, não para jogar. Com o jogo abaixo de 45 qps por 3 s, ele mesmo baixa a resolução interna e depois a qualidade.

## Resolvido (sem gastar crédito)

| Problema | Onde | Gravidade | O que foi feito |
|---|---|---|---|
| Blocos pretos de 8x8 pixels cobrindo a tela em placa AMD: cerca de metade dos quadros na luta com o Breu, e também em ondas e na espreita da Mata | `clima.gd`, `qualidade()` | **Crítica** | MSAA 4X com oclusão era a causa. Passou a 2X: nenhum bloco em 102 fotos, mesma imagem, mesmo custo |
| Ultra a 12 qps no Brejo e 15 na Mata em combate | `clima.gd`, `qualidade()` | Alta | Sombra de 8192 com filtro alto custava de 12 a 36 ms por quadro. Agora 4096, com a penumbra mantida |
| Queda de luz durante a gravação podia apagar o progresso | `dados.gd`, `gravar()` | Alta | Escreve ao lado, confere, guarda a cópia anterior e só então troca |
| Jogo congelava até 160 ms ao tocar a gota de sol no Campo | `fase.gd`, `_faz_trilha()` | Média | A rota é buscada aos poucos antes de o jogador chegar, com o mesmo resultado |
| Só funcionava o controle da primeira porta; sem vibração; nada acontecia se ele desligasse no meio da luta | `dados.gd`, `principal.gd` | Média | Qualquer porta, vibração com opção de desligar, pausa quando o controle cai |
| "Evoluir" não aparecia na lista de comandos | `interface.gd`, `COMANDOS` | Média | Incluído (Tab ou direcional) |
| Sem sincronia vertical nem limite de quadros nas opções | `interface.gd`, `principal.gd` | Média | Duas opções novas em Imagem |
| A voz do narrador ficaria presa ao volume dos efeitos e disputaria com a música | `som.gd`, `principal.gd` | Média | Volume próprio; a música recua só enquanto ele fala |
| Setas de inimigo caíam em cima do âmbar e da sequência | `interface_hud.gd`, `_marcas()` | Baixa | Desviam da coluna da direita |
| Os testes de menu e de jornada gravavam por cima do progresso de quem joga | `testes/` | Média | Usam arquivos próprios |

## Conferido e em ordem

- **Volume**: as seis terras ficam entre -19,7 e -20,3 LUFS, com pico máximo de -3,1 dB. Nenhuma terra é mais alta que a outra e nada estoura. Isto é medida; se o som **agrada**, só ouvindo.
- **Mouse e controle**: giram, voam, atiram e respondem nos testes. A **sensação** na mão só você pode julgar.
- **Regra**: noite e cinco terras, nas três dificuldades, terminam em `OK`.
- **Cenas narradas**: resgate, rapto e final aparecem inteiras na placa.
- **Clarão**: não cega a tela em nenhuma terra.

## Resolvido em 29 de dezembro

| Problema | Onde | O que foi feito |
|---|---|---|
| A voz do jogo era a mãe do besouro | `noite.json`, `cena_rei.gd`, `epilogo.gd`, `guia.gd` | Agora é o **espírito da mata**, a guia de quem joga. Seis frases novas, duas cenas regravadas inteiras, e a luz da guia ficou verde e ouro. A mãe é só lembrança |
| Sem troca de teclas | `dados.gd`, `interface.gd` | Opções > Controles virou tela de remapear teclado e mouse. Tecla repetida troca de lugar com a outra, a pausa é fixa, e as dicas mostram a tecla nova |
| Brejo muito escuro em combate, entre as taboas | `clima_brejo.gd` | Mais luz ambiente no jogo inteiro da terra; o amanhecer dela não mudou |
| Pontilhado no chapéu dos cogumelos de perto | `mata_cogumelo.gdshader` | O relevo é lido da textura, ponto a ponto, e não mais de dois em dois pixels |
| Cipós terminavam em toco cortado no ar | `ferramentas/cipos_ponta.gd`, `mata_semeia.py` | 91 cipós afinam até a ponta |
| Memória não liberada ao fechar | `chefe_sapo.gd`, `chefe_teiu.gd` | Eram três nós criados e nunca usados. O aviso que ainda aparece é do próprio Godot: um script vazio também o mostra |
| Ao sair, a janela sumia e o jogo ficava preso na memória, ou caía | `principal.gd`, `_encerra()` | Grava e encerra na hora: 0,2 s pelo botão e pelo X. A trava é do Godot 4.5.1 com o driver desta RX 580 |
| O jogo não tinha voz | `assets/vozes/` | 238 frases gravadas |
| Podia estar fácil demais | `noite.gd`, `fase.gd` | Os chefes sobem de dificuldade um a um (`testes/dureza_teste.gd`). Falta uma pessoa jogar no Difícil |
| Sombra da flor-lampião cara na qualidade Alta | `terra_brejo_copa.gd` | Só existe no Ultra |
| A coruja (Urutau) parecia inacabada de perto | `ferramentas/chefes/urutau.py`, `chefe_urutau.gd`, shaders `chefe_*` | Penas, rosto e olhos refeitos; o que mudou e como refazer está em `docs/oficina/urutau.md` |
| Os quatro estilos eram o mesmo besouro com outra cor | `besouro.gd`, `heroi_couraca.gd`, `noite.gd` | Aríete, Muralha, Vendaval e Farol têm carapaça e chifre próprios, tiro próprio e uma força que se acumula de um jeito só dele (`docs/oficina/couracas.md`) |
| O trailer mostrava a transformação final | fora do projeto, em `trailer-mata` | Refeito sem ela, com a coruja nova e os quatro besouros |
| Não havia manual | `docs/MECANICAS.md` | Todas as regras, com os números do código e fotos de cada forma, golpe e tela |

## O que gasta crédito

| Item | Serviço | Custo estimado | Opinião |
|---|---|---|---|
| Narração completa em inglês, com legenda em português: 156 frases, 7.180 caracteres | ElevenLabs | **feita**, cerca de 7.600 caracteres | Voz B (grave e sussurrada), contada cena a cena, com eco no jogo |
| 1 pedra de teste, no lugar e tamanho de uma do Campo | Meshy | **feita, 15 créditos** | A forma ficou ótima; a textura veio um cinza liso e foi descartada, usa-se o material de pedra do jogo |
| Mais 4 formas de pedra (musgosa, rachada, laje, seixo), só a forma, sem textura | Meshy | **feitas, 20 créditos** | As 22 pedras do Campo usam agora as cinco formas, giradas; a colisão não mudou |
| Carapaças e chifres dos quatro besouros | Meshy | **feitas, 240 créditos** | Com textura; cortadas e ajustadas ao corpo do herói |
| Casas da colônia e lampiões | Meshy | cerca de 75 créditos | **Não recomendo**: os atuais já estão bonitos e casam com o estilo |
| Troncos ocos | Meshy | cerca de 45 créditos | **Não recomendo**: voa-se por dentro deles, e a colisão é exata |
| Efeitos e música | ElevenLabs | 0 | Volume medido em ordem; trocar só o que você ouvir e não gostar |

Amostras de voz, fora do projeto, em `D:/DEV/lumeeiro/amostras-de-voz`: quatro em português (cerca de 600 caracteres), seis em inglês com voz masculina (368, recusadas) e seis em inglês com voz feminina (1.542), em `ingles-feminina`, à espera da escolha.

## O que não deu para verificar

- Placas NVIDIA e Intel, e outras AMD: só havia a RX 580.
- Controle físico: a vibração e a queda de conexão foram simuladas.
- Som e sensação de jogo: nenhuma pessoa ouviu nem jogou ainda.
