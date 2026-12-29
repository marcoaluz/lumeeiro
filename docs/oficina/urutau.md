# Urutau (a coruja): o que o acabamento mudou

| Defeito visto | Onde | O que se fez |
|---|---|---|
| Pela bochecha aberta dava para ver o fundo, e o avesso das pálpebras parecia um par de óculos | `shaders/chefe_base.gdshader` | A malha tem dois lados: por dentro é carne escura |
| Bico aberto por baixo, sobrancelha cruzando a íris, pescoço furando a boca | `ferramentas/chefes/urutau.py` | Bico fechado, sobrancelha recuada, pescoço cortado na altura certa |
| Rosto sem leitura no escuro | `urutau.py` | Disco de penas claro em volta dos olhos e aro escuro na pálpebra, como na ave de verdade |
| Boca lisa e clara | `urutau.py`, `chefe_pele.gdshader` | Vinho escuro, beiço e língua curta; a brasa da garganta ficou mais fraca |
| Pálpebra cortada em linha reta | `urutau.py` | 121 segmentos, dentes suaves e penas até a borda; bolsa de penas embaixo do olho |
| Hastes brancas na cauda | `urutau.py` | Coberteiras presas a cada pena |
| Remendo marrom liso em volta do bico e recorte preto na garganta | `urutau.py`, `chefe_pele.gdshader` | A pele da cabeça não acende mais com o papo: o vão entre as penas virou sombra. Língua com raiz redonda e cor de carne, brasa da garganta mais baixa |
| Asas meio fechadas no grito, olhar parado | `scripts/chefe_urutau.gd` | Abre as asas inteiras; a pupila fecha e a pálpebra baixa junto com a boca |

A malha foi de 101 para 121 mil triângulos.

Refazer: `python ferramentas/chefes/urutau.py saida.bin`, depois `godot --headless -s res://ferramentas/chefe_forja.gd -- saida.bin res://assets/malhas/chefe_urutau.res` e, por fim, `ferramentas/solta_malhas.gd` (sem ele o arquivo fica comprimido e abre mais devagar; ele regrava também outras malhas que estejam assim). Ver: `testes/chefe_palco.tscn`.
