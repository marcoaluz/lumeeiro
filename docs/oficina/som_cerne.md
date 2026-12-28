# Oficina: o som do Cerne e do Breu
Tudo sai de `ferramentas/audio_cerne.py`, que usa os instrumentos de `gerar_audio.py`, `audio_terras.py` e `audio_terras_sons.py`. Precisa de Python com numpy, scipy, numba (opcional, mas sem ele fica muito lento) e `ffmpeg` com libvorbis.

## Refazer
- Tudo: `python3 ferramentas/audio_cerne.py` (uns 5 minutos num núcleo, até 1,6 GB de memória).
- Um grupo: `python3 ferramentas/audio_cerne.py epilogo pisco`. Lista: `--lista`. O mesmo vale por `ferramentas/gerar_audio.py`.
- Cada grupo tem a sua semente: refazer um não muda os outros. Depois de criar arquivo novo, rode o Godot com `--import`.
- Conferir: `testes/som_teste.tscn -- so`; `python3 ferramentas/medir_audio.py --familias`; gravar a mistura com `testes/som_teste.tscn -- PASTA cerne` e ler com `medir_audio.py --so-mistura PASTA cerne`.

## Os temas
- Herói: Ré Lá Sol Dó Ré', sem terça (`HERA`, `HERB`: a melodia ao dobro do tempo).
- Colônia: uma cantiga em três por quatro, na caixinha (`COLA`, `COLB`). Em maior tem Fá sustenido; no Cerne, Fá natural.
- Breu: Ré Dó# Dó Si Sib Lá Sol#. É o baixo da cantiga (`HARA`, `HARB`), arrancado dela.
- Os três se encaixam nota contra nota. Brigam na terceira camada do chefe e só se acertam no epílogo.
- Pisco: Ré Lá, as duas primeiras notas do herói. Os sons dele e as luzes de cena não têm terça, para caberem sobre qualquer acorde.
- O motivo fica sem a última nota duas vezes: na queda (a trompa do pai, cortada pelo ferrão) e no sacrifício (a flauta para no Dó). O Ré abre o epílogo.

## Casado com as cenas
Se mudar a duração dos planos, mexa aqui:
- `m_queda`: `GOLPE = 41.5` é o segundo em que o ferrão crava, contado do plano `colonia` de `abertura.gd`. A segunda metade está escrita em segundos (`S1`).
- `m_sacrificio`: `T_EXPLODE = 14.0` é o `ULTIMA` de `fase.gd`. `T_VOLTA` são as entradas das três frases da flauta; a segunda cai no plano `colo` de `epilogo.gd`.
- `m_epilogo`: o andamento está em `Regente(...)`; `crava=(108, 77.5)` prende o começo da caixinha final. Contei uns 2 a 4 s de carga entre as terras.
- Efeitos do Breu: os tempos de cada pancada seguem as ações de `_breu()` em `fase.gd` (tabela no `ENTREGA.md`).

## Peso
`PESO` dá a qualidade do ogg por camada e `salvar()` a dos efeitos. Para ganhar qualidade, suba esses números: o preço é tamanho.
