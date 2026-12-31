"""Ícone do Lumeeiro: transforma os desenhos de ferramentas/icone/*.svg nos arquivos do jogo e do site.
Precisa de Pillow, playwright e do Chrome instalado. Uso: python ferramentas/icone.py [PASTA_ASSETS_DO_SITE]
grande.svg: com detalhe, de 64 px para cima. pequeno.svg: sem detalhe, para 48 px ou menos. quadrado.svg: sem canto redondo (celular e site)."""
import io, os, sys
from PIL import Image
from playwright.sync_api import sync_playwright
raiz = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); fonte = os.path.join(raiz, "ferramentas", "icone"); jogo = os.path.join(raiz, "assets")
im = {}
with sync_playwright() as p:
    nav = p.chromium.launch(channel="chrome"); pag = nav.new_page(viewport={"width": 1024, "height": 1024})
    for n in ("grande", "pequeno", "quadrado", "besouro_aceso", "besouro_apagado"):
        pag.set_content("<body style='margin:0'>" + open(os.path.join(fonte, n + ".svg"), encoding="utf8").read())
        im[n] = Image.open(io.BytesIO(pag.screenshot(omit_background=True))).convert("RGBA")
    nav.close()
def tam(n, t): return im[n].resize((t, t), Image.LANCZOS)
tam("grande", 512).save(os.path.join(jogo, "icone.png"), optimize=True)
lados = [256, 128, 64, 48, 32, 24, 16]; folhas = [tam("grande" if t >= 64 else "pequeno", t) for t in lados]
folhas[0].save(os.path.join(jogo, "icone.ico"), sizes=[(t, t) for t in lados], append_images=folhas[1:])
if len(sys.argv) > 1:
    s = sys.argv[1]
    tam("quadrado", 180).convert("RGB").save(os.path.join(s, "lm-icone-180.png"), optimize=True)
    tam("quadrado", 192).convert("RGB").save(os.path.join(s, "lm-icone-192.webp"), quality=92, method=6)
    tam("pequeno", 64).save(os.path.join(s, "lm-icone-64.png"), optimize=True)
    for n in ("aceso", "apagado"): tam("besouro_" + n, 320).save(os.path.join(s, "lm-besouro-%s.webp" % n), quality=90, method=6)
print("pronto")
