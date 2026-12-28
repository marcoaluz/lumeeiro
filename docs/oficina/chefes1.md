# Entrega: Sapo-Boi e Teiú

## Arquivos novos
- `scripts/chefe_sapo.gd`, `scripts/chefe_teiu.gd`
- `shaders/chefe_sapo.gdshader`, `chefe_sapo_olho.gdshader` (também usado pelo Teiú), `chefe_sapo_lingua.gdshader` (idem), `chefe_sapo_planta.gdshader`
- `shaders/chefe_teiu.gdshader`, `chefe_teiu_osso.gdshader`, `chefe_teiu_terra.gdshader`, `chefe_teiu_po.gdshader` (e os `.uid`)
- `assets/malhas/chefe_sapo.res`, `assets/malhas/chefe_teiu.res` (cerca de 9 MB cada)
- `assets/texturas/chefe_sapo_rel.webp` (0,7 MB), `chefe_teiu_cor.webp` (1,8 MB), `chefe_teiu_rel.webp` (1,4 MB), `chefe_teiu_couro.webp` (0,2 MB) e os `.import`
- `ferramentas/chefe_forja1.gd`, `ferramentas/chefes/`: `chefes1.sh`, `esculpe.py`, `sapo.py`, `sapo_forma.py`, `sapo_tex.py`, `teiu.py`, `teiu_forma.py`, `teiu_tex.py`
- `testes/chefes_palco1.gd`, `testes/chefes_palco1.tscn`, `testes/chefes_confere1.gd`

## Arquivo alterado
- `scripts/chefe_modelo.gd`: só o registro de `sapo` e `teiu` em `BICHOS` (`criar` e `preparar` passam por ele).
