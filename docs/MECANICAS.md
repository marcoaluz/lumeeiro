# Lumeeiro: manual das mecânicas

Tudo o que o jogador pode fazer e tudo o que o jogo faz com ele, com os números que estão valendo no código. Onde houver dúvida, quem manda é `scripts/noite.gd`, `scripts/fase.gd`, `scripts/especial.gd` e `data/noite.json`. O porquê de cada coisa está em `docs/GDD.md`.

> **Aviso:** a última seção conta o final do jogo.

## 1. O laço do jogo

1. **Voar** e achar três sementes de luz.
2. Levar as três até uma **flor** e segurar a tecla de interagir para acordá-la.
3. **Defender** a flor de ondas de inimigos.
4. Escolher **uma de três melhorias**.
5. Entre uma flor e outra, escapar da **espreita** do lugar.
6. Vencer o **vigilante** (chefe), levar a luz da terra e **trocar de casca**.
7. Seguir para a terra seguinte. São seis: a Mata, o Brejo, o Campo de Sol, a Gruta das Teias, a Copa e o Cerne.

Tudo gira em torno do **lume**, a luz que ele carrega: é a munição, é o que assusta o escuro e é o que denuncia onde ele está.

## 2. Comandos

| Ação | Teclado e mouse | Controle |
|---|---|---|
| Voar | W A S D ou setas | analógico esquerdo |
| Olhar e mirar | mouse | analógico direito |
| Subir / descer | Espaço / Ctrl ou C | RB / LB |
| Atirar fagulhas (segurar) | botão esquerdo | RT |
| Investida de chifre | Shift ou botão direito | A |
| Investida carregada (depois da 1ª casca) | continuar segurando a investida e soltar | igual |
| Clarão | E | X |
| Golpe especial | R ou botão do meio | R3 |
| Apagar e acender a lanterna | Q | B |
| Acordar a flor, entregar a luz | F (segurar) | Y (segurar) |
| Evolução | Tab ou T | direcional para cima |
| Árvore dos golpes | E dentro da evolução | RB dentro da evolução |
| Modo foto | P | Back |
| Pausa | Esc | Start |

**O mapa do canto** gira com a câmera: para cima é a frente. Mostra as flores (acesas em âmbar), o objetivo, o santuário (a gota) e os inimigos em vermelho. Desliga-se em Opções, Jogo.

Todas as ações de jogo do teclado e do mouse podem ser trocadas em Opções, Controles.

## 3. O besouro

| | Valor de partida |
|---|---|
| Vida | 100 |
| Lume | 100 (começa com 70) |
| Velocidade | 15,5 |
| Fagulha | 11,5 de dano, uma a cada 0,135 s, gasta 1 de lume |
| Investida | 44 de dano (58 num chefe), volta em 0,85 s, 0,34 s sem levar golpe |
| Clarão | gasta 38 de lume, raio 15, 46 de dano (60 num chefe), volta em 2,6 s |

- **Mira.** Há uma ajuda leve: dentro de um cone estreito a fagulha antecipa o alvo.
- **Rasante.** Voar colado em casca, musgo ou tora acelera até 125% a mais e enche o lume. Quanto mais perto, mais forte.
- **Investida.** Atravessa golpes por um instante, quebra a carapaça do bombardeiro, rasga teias e volta na hora quando derruba alguém. Derrubar com o chifre também devolve 5 de lume.
- **Clarão.** Empurra e atordoa tudo em volta por 1,1 s e apaga os tiros inimigos.
- **Lanterna apagada.** Os inimigos perdem o besouro de vista e as espreitas não o acham. Dura **6 segundos** e a luz volta sozinha. Depois a lanterna descansa: de 3 segundos (um toque curto) a 8 (usou tudo). O ícone da folha, à esquerda do chifre, mostra o quanto falta.
- **Lume no fim.** Abaixo de 45 ele volta sozinho, devagar.
- **Sequência.** Cada inimigo derrotado em seguida soma 2% de força (até 40%) e 1,5% de velocidade (até 20%). Zera ao levar um golpe ou depois de 4,5 s sem derrubar ninguém.
- **Depois de um golpe** ele fica 0,75 s sem levar outro.

### Esquiva: a hora certa
Investir no momento exato em que o golpe chega é a jogada mais forte do jogo:

- +15 de lume e +10% do golpe especial;
- 35% mais dano por 2,5 s;
- o chefe abre a guarda por 1,3 s.

## 4. Flores, sementes e ondas

- Cada flor pede três sementes (no Cerne, uma brasa). Pegar uma semente dá 30 de lume e 12 de vida.
- As sementes têm guardas, que aparecem quando ele chega perto.
- A Mata tem cinco flores; as outras terras têm três. Cada flor traz três ondas (duas no Cerne).
- A flor tem 100 de vida e recupera 25 entre as ondas. Se fechar, a mesma onda volta menor (17% menos bichos a cada queda, até três).
- Flor vencida: metade da vida volta, o lume enche, e vem a escolha de melhoria.
- A partir da terceira flor aparecem inimigos de **elite**: maiores, com 2,4 vezes a vida e o triplo de âmbar.

### Melhorias das flores
Três sorteadas por flor. Quase todas podem ser pegas duas vezes.

| Melhoria | Efeito de cada uma |
|---|---|
| Chifre temperado | investida +40% |
| Asa de seda | +12% de velocidade |
| Lanterna funda | +30 de lume máximo |
| Carapaça dobrada | +30 de vida e cura na hora |
| Clarão largo | clarão 25% mais largo e 8 de lume mais barato |
| Fagulha viva | fagulhas +30% |
| Fome de luz | as gotas vêm do dobro da distância e enchem 40% mais |
| Barriga no chão | rasante enche o lume 50% mais rápido |
| Amigo do breu | a lanterna fica apagada por 10 s em vez de 6 e descansa 50% mais depressa (uma vez só) |
| Rastro de brasa | a investida explode onde acerta |

A partir do Brejo entram mais seis:

| Melhoria | Efeito de cada uma |
|---|---|
| Leque de fagulhas | a cada três tiros (depois, a cada dois) saem mais duas fagulhas |
| Élitro espelhado | um golpe a menos; volta em 13 s (depois, 8 s) |
| Coragem do Pisco | o Pisco atira 45% mais rápido |
| Fagulha longa | atravessa um inimigo a mais |
| Segundo fôlego | uma segunda investida seguida |
| Clarão que cura | cada clarão devolve 11 de vida |

## 5. As cinco trocas de casca

Vêm com a história, uma ao fim de cada terra. Mudam o corpo e a forma de jogar.

| | Casca | Quando | O que muda |
|---|---|---|---|
| ![](img/casca0.jpg) | **De partida** | na Mata | o besouro como começou: chifre curto, lanterna lisa |
| ![](img/casca1.jpg) | **Chifre do Pai** | depois da Mata | investida carregada: segurar e soltar. Dano 2,2 vezes maior, atravessa tudo e estoura no fim |
| ![](img/casca2.jpg) | **Couraça de Espinho** | depois do Brejo | golpes doem 10% menos, e quem acerta de perto leva 34 de espinho |
| ![](img/casca3.jpg) | **Lança de Sol** | depois do Campo | a cada oito fagulhas seguidas sai uma lança 3,4 vezes mais forte, que fura tudo |
| ![](img/casca4.jpg) | **Pisco** | depois da Gruta | o vaga-lume voa junto: atira, repete o clarão e levanta o besouro uma vez a cada tentativa, com 45% da vida |
| ![](img/casca5.jpg) | **Casca de Brasa** | depois da Copa | +40 de vida, +30 de lume, e o lume volta sozinho |

## 6. Âmbar e a árvore de talentos

![](img/tela_evolucao.jpg)

O **âmbar** cai de quem é derrotado, dos chefes, e está escondido em gotas pela terra (10 cada). São quatro ramos de quatro níveis; a árvore inteira custa 2.600, e os golpes especiais mais 1.640.

**Só se gasta no santuário.** Há um em cada terra, perto de onde se chega: um círculo de pedras com uma gota de âmbar no meio, a gota dourada no mapa do canto. Chegue perto e aperte F, sem inimigo nem espreita em volta. Fora dele, Tab abre a árvore só para olhar; trocar de besouro ou de golpe já aprendido vale em qualquer lugar. Na noite sem fim, gasta-se onde quiser.

![](img/santuario.jpg)

**A árvore abre aos poucos:**

| Terra | Nível máximo de cada ramo | Golpes especiais que dá para ter |
|---|---|---|
| A Mata | 1 | 1 |
| O Brejo | 2 (abre os quatro besouros) | 2 |
| O Campo de Sol | 3 (abre os caminhos dos golpes) | 3 |
| A Gruta das Teias | 3 | 4 |
| A Copa e o Cerne | 4 (mestre) | 4 |

**Caçar no mesmo lugar não rende.** Os bichos de cada terra soltam 360 de âmbar ao todo, em partes iguais: uma ao chegar e outra a cada flor acesa. Acabou a parte, eles param de soltar até a próxima flor. As gotas escondidas (200 por terra, 120 no Cerne) e o âmbar dos chefes vêm por fora.


| Ramo | 50 | 110 | 190 | 300 |
|---|---|---|---|---|
| **Chifre** | Ponta nova: investida +25% | Dois galhos: +25% e vai mais longe | Pescoço de touro: volta 30% mais rápido | Chifre-rei: +30% e cada acerto estoura em volta |
| **Casca** | Casca grossa: +25 de vida | Placas dobradas: golpes doem 12% menos | Peito de pedra: +35 de vida | Casca viva: 2,4 de vida por segundo depois de 4 s sem apanhar |
| **Asas** | Nervura firme: +8% de velocidade | Rasante: acelera e acende mais | Asa de vento: +10% de velocidade | Rastro cortante: a investida deixa um vento que corta |
| **Lanterna** | Pavio longo: +30 de lume | Brasa branca: fagulhas +20% | Pulso rápido: atira 18% mais depressa | Farol: clarão maior e 6 de lume mais barato |

O corpo acompanha: o chifre cresce e se ramifica, a casca ganha placas, as asas alongam e a lanterna ganha armação.

| Chifre | Casca | Asas | Lanterna |
|---|---|---|---|
| ![](img/ramo_chifre.jpg) | ![](img/ramo_casca.jpg) | ![](img/ramo_asas.jpg) | ![](img/ramo_lanterna.jpg) |

## 7. Os quatro besouros

No segundo nível de um ramo abre o besouro daquele ramo. Escolher ou trocar não custa nada e vale na hora: muda a carapaça, o chifre, a cor das asas, o tiro e o jeito de jogar. No quarto nível ele vira **mestre**. Sem escolher, ele continua o vaga-lume de sempre.

| | Besouro | Tiro | O que acumula | O que cobra |
|---|---|---|---|---|
| ![](img/estilo_ariete.jpg) | **Aríete** (Chifre), rinoceronte carmesim: briga de perto | cinco estilhaços em leque, 42% de dano cada, até uns 25 m | **embalo**: cada chifrada certeira devolve a investida e soma 25% de força, até três; na terceira atordoa quem está em volta | de longe o tiro não chega |
| ![](img/estilo_muralha.jpg) | **Muralha** (Casca), couraça de pedra e musgo: aguenta e devolve | brasa pesada, 3 vezes o dano, uma a cada 0,45 s; estoura e pega 60% em quem está a 3,8 m | **rancor**: cada golpe sofrido enche metade, cada esquiva um terço; o clarão gasta tudo e bate até 3 vezes mais forte (cheio, abre a guarda) | voa 8% mais devagar, tiro lento |
| ![](img/estilo_vendaval.jpg) | **Vendaval** (Asas), lâminas azuis: nunca para | lâminas rápidas que atravessam um bicho; de 58% a 101% de dano | **vento**: quanto mais rápido voa, mais elas cortam (cheio a 26 m/s) | 20 de vida a menos, parado corta pouco |
| ![](img/estilo_farol.jpg) | **Farol** (Lanterna), âmbar e filigrana: acerta de longe | tiro certeiro de 170% de dano, até 50% a mais a 45 m | **mira**: em 2,6 s carrega uma lança de luz de 4,6 vezes o dano; voando devagar, em 1,1 s | 15 de vida a menos, chifre 30% mais fraco |

| Aríete | Muralha | Vendaval | Farol |
|---|---|---|---|
| ![](img/estilo_ariete_tras.jpg) | ![](img/estilo_muralha_tras.jpg) | ![](img/estilo_vendaval_tras.jpg) | ![](img/estilo_farol_tras.jpg) |
| ![](img/luta_ariete.jpg) | ![](img/luta_muralha.jpg) | ![](img/luta_vendaval.jpg) | ![](img/luta_farol.jpg) |

### Como jogar com cada um

- **Aríete**: chegue colado, solte os estilhaços à queima-roupa e emende chifradas em menos de 2,6 s para não perder o embalo. A investida segurada carrega em 0,45 s. *Mestre*: embalado, a chifrada abre a guarda do chefe. Combina com o Raio de Sol.
- **Muralha**: não fuja de tudo. Desvie na hora certa (o golpe volta e o chefe fica aberto 2,4 s), junte rancor e solte o clarão no meio deles. Tem 50 de vida a mais e sente 15% menos. *Mestre*: cada golpe devolvido cura 14. Combina com o Abalo.
- **Vendaval**: voe em volta sem parar, de preferência rasante. São duas investidas seguidas, e a esquiva deixa tudo lento por 1,4 s. *Mestre*: a lentidão dura 2,2 s. Combina com o Trovão.
- **Farol**: fique longe, pare de se mexer quando for seguro, espere a mira firmar e solte a lança. *Mestre*: o clarão abre a guarda do chefe por 1,5 s. Combina com o Enxame.

## 8. Golpes especiais

![](img/tela_golpes.jpg)

Um golpe por ramo e dois caminhos em cada um. O golpe pede o **primeiro** nível do ramo e custa **90** de âmbar; o caminho pede o **terceiro** e custa **160**. Só um fica aceso; trocar entre os que já são dele é de graça.

A força enche batendo e desviando na hora. Sozinha, leva 45 segundos. Com a lanterna apagada o golpe não sai.

| Corpo | Em ação | Golpe | O que faz | Dura |
|---|---|---|---|---|
| ![](img/golpe_raio.jpg) | ![](img/acao_raio.jpg) | **Raio de Sol** (Chifre) | feixe que atravessa tudo na frente e derrete tiros | 1,5 s |
| ![](img/via_prisma.jpg) | ![](img/acao_raio_prisma.jpg) | ↳ **Prisma** | abre em três feixes, cada um um pouco mais fraco | 1,5 s |
| ![](img/via_agulha.jpg) | ![](img/acao_raio_agulha.jpg) | ↳ **Agulha** | um feixe fino, 30% mais forte nos bichos; abre a guarda do chefe | 2 s |
| ![](img/golpe_abalo.jpg) | ![](img/acao_abalo.jpg) | **Abalo** (Casca) | onda de espinhos de raio 17: joga longe, atordoa e abre a guarda do chefe | 0,8 s |
| ![](img/via_espinheiro.jpg) | ![](img/acao_abalo_espinheiro.jpg) | ↳ **Espinheiro** | os espinhos ficam no chão, ferem e seguram quem passa | 6 s |
| ![](img/via_casulo.jpg) | ![](img/acao_abalo_casulo.jpg) | ↳ **Casulo** | golpes doem 70% menos, quem bate leva espinho, e no fim estoura | 4,6 s |
| ![](img/golpe_trovao.jpg) | ![](img/acao_trovao.jpg) | **Trovão** (Asas) | raio que salta de inimigo em inimigo, até cinco vezes | 1 s |
| ![](img/via_corrente.jpg) | ![](img/acao_trovao_corrente.jpg) | ↳ **Corrente** | nove saltos, e todos tontos por 1,5 s | 1 s |
| ![](img/via_tempestade.jpg) | ![](img/acao_trovao_tempestade.jpg) | ↳ **Tempestade** | raios caem do céu em volta dele | 4,4 s |
| ![](img/golpe_enxame.jpg) | ![](img/acao_enxame.jpg) | **Enxame** (Lanterna) | dez vaga-lumes de luz perseguem os inimigos | até 7 s |
| ![](img/via_colmeia.jpg) | ![](img/acao_enxame_colmeia.jpg) | ↳ **Colmeia** | oito ficam em volta, atacam quem chega e seguram tiros | 9 s |
| ![](img/via_sol.jpg) | ![](img/acao_enxame_sol.jpg) | ↳ **Pequeno sol** | um sol lento puxa, queima e estoura no fim | 3,6 s |

O dano nos inimigos comuns cresce 16% a cada terra. O Trovão não se gasta se não houver ninguém por perto.

## 9. Inimigos

Vida e dano de base, no Normal. Cada terra aperta mais: a vespa, por exemplo, tem 49 de vida e 18 de dano na Mata, e chega à Copa com 242 e 82. A tabela completa está em `docs/O_JOGO.md`.

| Inimigo | Vida | Dano | O que faz | Como vencer |
|---|---|---|---|---|
| Mutuca | 14 | 9 | enxame, picada curta | tiros, clarão |
| Vespa | 38 | 18 | mira e dispara em linha reta | sair da linha: se bater num tronco, fica tonta |
| Bombardeiro | 70 | 12 | carapaça na frente, atira brasas em arco | por trás, ou investida |
| Bruxa | 48 | – | bebe o lume de perto e foge do tiro | primeiro alvo, sempre |
| Libélula | 44 | 17 | recua e atravessa a tela | sair da linha quando ela recua |
| Barata-d'água | 95 | 14 | cospe de longe, dá bote de perto | chifre |
| Gafanhoto | 62 | 19 | agacha e pula | sair de lado |
| Abelha | 26 | 12 | vem em grupo | clarão |
| Aranhinha | 40 | 15 | pula ou cospe teia, que prende | a investida solta |
| Aleluia | 6 | 6 | nuvem que segue a luz | clarão, ou apagar |

## 10. As terras e suas espreitas

| Terra | A luz | A espreita | Vigilante |
|---|---|---|---|
| **A Mata** | sementes escondidas em tocos, raízes e cogumelos | o **Urutau** canta cinco notas, pousa feito toco e varre a mata com o olhar. Apagar esconde. Se o perigo enche, ele mergulha: 42 de dano | Louva-a-Deus, Lacraia e Urutau |
| **O Brejo** | fogo-fátuo que foge de quem chega devagar e cansa em três segundos | voar baixo sobre a água por muito tempo acorda o sapo: quando borbulhar, suba | Sapo-Boi |
| **O Campo de Sol** | gota de sol que solta uma corrente de pólen para seguir em voo | a sombra do **gavião**: entrar no capim ou embaixo de uma flor | Teiú |
| **A Gruta das Teias** | luz presa em teia: a investida rasga | a **Tecelã** desce e sente o ar mexer: soltar tudo e ficar parado | a Tecelã |
| **A Copa** | estrela que cai e precisa ser pega antes das nuvens | **tempestade**: sair dos círculos | Mariposa Imperatriz |
| **O Cerne** | uma brasa para cada lanterna da colônia | o próprio Breu | Breu, o Escorpião-Rei |

## 11. Chefes: esperar, desviar, abrir, bater

- **Guarda fechada** (barra vermelha): o golpe entra com 55% da força no primeiro chefe, caindo até cerca de 30% nos últimos.
- **Guarda aberta** (barra âmbar): entra com 170%, subindo até 210%.
- A guarda abre de três jeitos: **esperar** o golpe grande que deixa o chefe atordoado, **esquivar** na hora exata, ou usar um golpe que fura (Agulha, Abalo, mestre do Aríete, mestre do Farol).
- Todos têm três fases, menos o Urutau, que tem duas e depois a fuga. Nas terras novas, a cada fase o besouro recupera parte da vida.
- Cada vigilante se apresenta numa cena curta, uma vez por jornada. Dois toques pulam.

| Chefe | Vida | Ataques | A abertura |
|---|---|---|---|
| **Louva-a-Deus** | 1.900 | golpe de patas, giro em volta, salto, some e reaparece, chama mutucas, **espinhos das garras** | depois do giro, do salto, do último golpe e da última leva de espinhos |
| **Lacraia** | 3.300 | corre em volta, cospe gosma que fica no chão, dá bote, se enrola na flor e chama vespas, **vira bola** | enquanto cospe, quando o bote erra e as pinças cravam no chão, e quando a bola para |
| **Urutau** | 3.000 | voa em círculo, mergulha rápido, **grito que deixa tonto**; na segunda fase pousa e procura com os olhos | depois do mergulho, ou acertar os olhos sem ser visto |
| **Sapo-Boi** | 7.140 | língua rápida que puxa, em sequência, salto com onda, bote por baixo d'água, chama enxame, **jato de água** | o papo cheio: investida nele no coaxo; e o fôlego depois do jato |
| **Teiú** | 10.900 | arrancada, bote, rabada, cava e irrompe, **sopro que derruba**; perde a cauda, que continua lutando | depois de irromper, ou enquanto toma sol. Se ninguém incomodar, volta em brasa |
| **A Tecelã** | 19.250 | de dois a quatro botes em sequência, teia, despenca do teto, solta aranhinhas | quando dança e a lanterna de vidro acende |
| **Mariposa Imperatriz** | 23.200 | rasante, pó, raios, hipnose, bebe a luz | apagar a lanterna enquanto ela bebe; clarão ou investida nos olhos |
| **Breu** | 36.450 | pinças, ferrão, varrida de cauda, corrida, some e cai do alto, **luz do ferrão**, onda que apaga a lanterna, come as lanternas da casa | o ferrão que erra fica preso; a corrida que bate na parede; clarão enquanto ele come; o descanso depois do último tiro |

### Os golpes contra quem só voa alto

Ficar parado lá em cima não é mais lugar seguro.

| Golpe | Quando vem | O que faz | Como escapar |
|---|---|---|---|
| **Espinhos** (Louva-a-Deus) | besouro alto ou longe | três levas de três espinhos, mais uma leva a cada fase; 14 de dano cada | sair da linha a cada leva; no fim ele fica tonto 1,6 s (2,2 s para quem está perto) |
| **Bola** (Lacraia) | 2,6 s voando alto, e de vez em quando | enrola e persegue rolando, no chão e no ar, por 6,4 s; 24 de dano. Da segunda fase em diante, pinga gosma | ela vira devagar: espere chegar perto e mude de lado. No fim fica aberta 2,3 s (5,1 s para quem está perto) |
| **Gosma** (Lacraia) | toda vez que ela cospe | a poça fica e **cresce** até 4,2 m. Encostou, estoura: de 12 a 26 de dano, e deixa lento | estourar de longe com fagulhas, clarão ou golpe especial. Estourar perto dela machuca ela |
| **Grito** (Urutau) | a cada três ataques | círculo de 24 m. Quem está dentro fica **tonto 1,7 s**, sem atacar nem investir, e ele mergulha em cima na hora | sair do círculo antes do grito, ou investir no instante dele |
| **Jato de água** (Sapo-Boi) | a cada quatro ataques, ou besouro alto | jato que acompanha o voo; 20 de dano e empurra | voar de lado sem parar |
| **Sopro** (Teiú) | 2 s voando alto | rajada de ar até 48 m; 15 de dano, joga no chão e **prende perto dele por 1,6 s**, com uma arrancada em seguida | descer antes, ou sair do cone |
| **Luz do ferrão** (Breu) | a cada cinco ataques, ou besouro alto | carrega e atira **três ou cinco vezes** (sorteado); 30 de dano por tiro | o risco vermelho é a mira: quando ele trava, saia da linha |

Os números são do Normal, antes do peso de cada chefe. Uma leva de espinhos vai aonde você está e a seguinte aonde você vai estar: voar sempre na mesma curva não basta, é preciso mudar de direção.

### Quem foge para longe

Ficar a mais de 26 m do chefe por 3 s (4 s no Vaga-lume, 2,5 s na Lenda) faz ele sair do cercado atrás de você por 6 s. Depois ele volta para a arena. Todo golpe de perseguição avisa antes, erra quem muda de direção e deixa o chefe aberto no fim.

| Chefe | O que ele faz | Como escapar |
|---|---|---|
| **Louva-a-Deus** | se abaixa, trava o ponto onde você vai passar e dá um **salto longo** com as asas abertas | mudar de direção depois que ele se abaixa |
| **Lacraia** | uma vez cospe na sua rota, na outra a **bola sai do cercado** e corta o caminho | virar quando ela chega perto |
| **Urutau** | não termina a volta: mergulha antes, mirando à frente | investir ou virar no fim do mergulho |
| **Teiú** | cava e **sai do chão na frente da sua rota**, ou sopra até 80 m, num cone mais estreito | mudar de rumo quando a terra treme; sair do cone |
| **A Tecelã** | sobe ao teto, atira **três levas de fio** lá de cima e despenca. Também faz isso com quem passa 3 s no alto | sair da marca no chão antes de ela cair |

A **fagulha** bate inteira até 45 m do chefe e vai perdendo força: a 64 m só faz 30% do dano. O estilo **Farol** não perde nada.

### A Mata ensina

No Cavaleiro, os três chefes da Mata avisam cada golpe por mais tempo (Louva-a-Deus 25%, Lacraia 35%, Urutau 40%) e, no Vaga-lume e no Cavaleiro, ficam abertos por mais tempo (35%, 120% e 90%). Só vale para quem luta de perto, a até 30 m; o Urutau se recompõe antes se você se afasta. Na Lenda e nas outras terras não há essa folga.

### Os vencidos ficam

Chefe derrotado não some: cai, morre e fica deitado onde caiu, até o fim da fase. Continua lá depois de salvar e voltar. Encostar nele não machuca.

O **Breu** quase não sente nada no escuro. De perto a lanterna o mostra; de longe, só o clarão.

### A fuga
Ferido, o Urutau persegue o besouro Árvore-Mãe acima. Subir solto é lento; colado na casca é que se foge. Ele arranca farpas que caem do alto.

## 12. Dificuldade

| | Dano que ele leva | Vida dos inimigos comuns | Vida dos chefes da Mata / das terras | Tempo de aviso |
|---|---|---|---|---|
| Fácil | metade | 75% | 70% / 68% | maior |
| Normal | inteiro | 100% | 100% | normal |
| Difícil | 155% | 130% | 135% / 132% | menor |

Os chefes já começam duros: o Louva-a-Deus luta com metade do aperto máximo, e daí para a frente cada um protege mais o corpo e prepara mais depressa.

## 13. A guia

A voz que narra é o **espírito da mata**. Ela conta a história, ensina cada comando na hora em que ele serve e avisa quando algo importa: a flor fechando, a vida no fim, a guarda aberta, o golpe pronto. Enquanto fala, uma luz pequena, verde e ouro, aparece perto do besouro e puxa para o objetivo.

## 14. Salvar, morrer e modos

- O jogo grava sozinho nas flores e entre as terras, e guarda uma cópia da gravação anterior.
- Morrer devolve ao último ponto seguro, com tudo o que já foi comprado. Quem cai defendendo a flor volta com as sementes na mão.
- **Fases:** as terras já visitadas ficam abertas na tela de título.
- **Noite sem fim:** abre depois de vencer a Mata. Ondas que crescem para sempre, com recorde.
- **Modo foto:** a cena para e a câmera fica livre.

## 15. O final (conta tudo)

<details>
<summary>Abrir só se já souber como o jogo termina</summary>

Quando o Breu cai pela primeira vez, ele se refaz no escuro. O tempo para e vem **a decisão**: segurar para aceitar toda a luz do Pisco, ou "ainda não", que devolve a luta com o Breu a um terço da vida, quantas vezes se quiser.

Aceitar dá **quatorze segundos** de besouro transbordando de luz, que não leva golpe mas se gasta junto com o Breu. No fim, os dois caem.

A família volta, feita de luz, e a mata devolve o que recebeu. Ele se levanta como o **Besouro Rei**, dourado, com um golpe só: uma investida encerra a luta. Se ninguém investir em 16 segundos, ele vai sozinho.

![](img/rei.jpg)

</details>
