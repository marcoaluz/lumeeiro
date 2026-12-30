# Lumeeiro
A mata inteira se apagou. Sobrou você.

Aventura de ação em terceira pessoa, no ar. Você é o último Lumeeiro, um besouro-cavaleiro com uma lanterna viva no corpo. O Breu, o Escorpião-Rei, apagou a sua colônia numa noite só. Você atravessa seis terras atrás dele: voa rasante entre raízes do tamanho de prédios, acorda flores, defende cada uma de enxames, enfrenta sete predadores de besouro, salva o Pisco, o último vaga-lume, e desce ao coração da Árvore-Mãe para acabar com a noite.

**O jogo inteiro explicado** (história, objetivo de cada fase, habilidades, chefes e dificuldade): [`docs/O_JOGO.md`](docs/O_JOGO.md). Conta o final.

## Abrir
1. Instale o **Godot 4.5.1** (versão comum, não a .NET).
2. Abra `project.godot`. A primeira importação leva alguns minutos: são texturas grandes.
3. Aperte F5.

Pede placa de vídeo com Vulkan. A opção *Imagem > Qualidade* tem três níveis; *Resolução* abaixo de 100% usa FSR 1.

## Abertura
Em *Nova jornada* a história é contada em dez cenas, com os próprios cenários e bichos do jogo. Dois toques pulam. *A história*, no título, mostra de novo. Os textos ficam em `data/noite.json`, chave `abertura`. No meio do caminho há mais cenas (o resgate, o rapto, as trocas de casca) e, no fim, o epílogo.

## A jornada
Seis terras, uma depois da outra: a Mata, o Brejo, o Campo de Sol, a Gruta das Teias, a Copa e o Cerne. Cada uma tem jeito próprio de juntar luz, bichos próprios e um dono:

| Terra | Como se junta luz | Quem manda |
|---|---|---|
| Mata | sementes de lume no caminho | Louva-a-deus, Lacraia e o Urutau |
| Brejo | fogos-fátuos que fogem de você | Sapo-Boi |
| Campo de Sol | correntes de pólen, no ritmo | Teiú |
| Gruta das Teias | luzes presas em teia, rasgadas na investida | A Tecelã |
| Copa | estrelas que caem, antes das nuvens | A Mariposa |
| Cerne | as brasas das três lanternas da colônia | O Breu |

## O besouro evolui
Bichos vencidos e pepitas escondidas dão **âmbar**. Com Tab (ou direcional para cima) você gasta âmbar em quatro ramos, de quatro níveis cada: **chifre** (investida mais forte, mais longa, que estoura em volta), **casca** (mais vida, golpes doem menos, vida que volta), **asas** (velocidade e um rastro que corta) e **lanterna** (mais lume, tiro mais forte e rápido, clarão maior).

Na mesma tela, a árvore de **golpes especiais**: Raio de Sol, Abalo, Trovão e Enxame, cada um com dois caminhos. Você escolhe um de cada vez, e o corpo dele muda junto: cristal no chifre, espinhos na casca, hastes nas costas ou a lanterna aberta em pétalas.

No fim de cada terra ele troca de casca: o corpo muda (maior, mais blindado, chifre com mais galhos) e ele ganha uma habilidade nova.

O **Pisco** entra na metade do jogo: atira junto, e segura você no ar uma vez quando a vida acaba.

## Salvar
O jogo guarda sozinho, e a evolução segue com você. *Escolher a terra*, no título, volta a qualquer uma já aberta.

## Controles
| Ação | Teclado e mouse | Controle |
|---|---|---|
| Voar / olhar | WASD / mouse | analógicos |
| Subir / descer | Espaço / Ctrl | RB / LB |
| Atirar lume | botão esquerdo | RT |
| Investida de chifre | Shift ou botão direito | A |
| Investida carregada (depois da primeira troca de casca) | segurar depois da investida e soltar | segurar A |
| Clarão | E | X |
| Golpe especial | R ou botão do meio | apertar o analógico direito |
| Apagar ou acender a lanterna | Q | B |
| Acordar a flor, decidir | F (segurar) | Y |
| Evoluir | Tab ou T | direcional para cima |
| Modo foto (até 8K) | P | Select |
| Pausa | Esc | Start |

Em *Opções > Controles* dá para trocar qualquer tecla ou botão do mouse, menos a pausa. As dicas na tela mostram a tecla nova.

## Exportar
`godot --headless --export-release "Windows" construido/windows/Lumeeiro.exe`

## Se a imagem falhar
O jogo grava um registro em `%APPDATA%\Godot\app_userdata\Lumeeiro\logs`. O arquivo `godot.log` diz a placa de vídeo, a qualidade e qualquer erro.

## Gravar a narração (ElevenLabs)
O jogo já roda inteiro com legendas. São 245 frases curtas, de uma narradora só (o espírito da mata, que guia quem joga), e todas já estão gravadas. O roteiro completo, na ordem e com a direção de cada trecho, está em `docs/ROTEIRO.md`.

Ponha a chave no arquivo `.env`, na raiz do projeto, numa linha `ELEVENLABS_API_KEY=...`. Depois, no terminal, na pasta do projeto:

```
python ferramentas/gerar_vozes.py --listar
python ferramentas/gerar_vozes.py --voz ID_DA_VOZ --amostra 6
python ferramentas/gerar_vozes.py --voz ID_DA_VOZ
```

A amostra grava só seis frases, para provar a voz antes de gastar crédito com o resto. Os arquivos vão para `assets/vozes` e o jogo os usa sozinho, com as cenas esperando a frase acabar. A chave fica só no `.env`, que o git ignora: não a escreva em nenhum outro arquivo.

## Mexer no jogo
`CLAUDE.md` explica como o projeto é montado e o que não pode quebrar; `docs/MECANICAS.md` tem as regras com os números; `docs/GDD.md`, o porquê de cada uma. Os textos e os números da evolução ficam em `data/noite.json`.

Atalhos de teste, depois de `--` na linha de comando do Godot:

| Atalho | O que faz |
|---|---|
| `--robo --terra=5 --etapa=9 --sobra=0.05` | o robô joga; começa no Breu, quase vencido |
| `--robo --cenas --terra=5 --cena=final` | só o epílogo (`resgate` com `--terra=3`, `rapto` com `--terra=4`) |
| `--robo --cenas --terra=1 --cena=muda --muda=2` | a troca de casca (1 a 5) |
