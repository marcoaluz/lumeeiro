"""As carapaças dos quatro besouros (um por estilo de luta), pedidas ao Meshy: um casco e um chifre para cada. Depois, ferramentas/couracas_corta.gd separa e ajusta ao corpo.
Uso: python ferramentas/couracas_meshy.py PASTA [ariete_casco muralha_chifre ...]   (sem nomes, pede os oito; cada um custa 30 créditos). A chave MESHY_API_KEY vem do .env ou do ambiente.
O que já existe na PASTA não é pedido de novo. PASTA/tarefas.json guarda os ids: se a espera cair, é só rodar outra vez."""
import json, os, sys, time, urllib.request, urllib.error
CASCO = "Only the empty shell armor of a beetle, closed wing cases and thorax plate, no head, no legs, no antennae, no eyes, no wings, no base. Elongated oval dome, perfectly symmetrical, a straight seam down the middle of the back, flat underneath. "
CHIFRE = "Only one single beetle horn, isolated object, no head, no body, no base, perfectly symmetrical, standing upright and curving forward. "
FIM = " Game asset, hand sculpted, highly detailed, natural insect chitin, fantasy forest creature."
P = {
 "ariete_casco": CASCO + "Rhinoceros beetle battle ram: deep crimson and black lacquered chitin, thick overlapping plates, sharp raised ridges running lengthwise, battle scars, a heavy bull-like hump at the front, short blunt spikes on the shoulders." + FIM,
 "ariete_chifre": CHIFRE + "Massive Hercules rhinoceros beetle horn, very thick at the root, forked in two heavy prongs at the tip, serrated inner edge, crimson fading to black, scarred." + FIM,
 "muralha_casco": CASCO + "Ironclad beetle fortress: rough grey-green stone-like chitin with big round knobs and thick hexagonal plates like a tortoise shell, patches of moss and lichen in the grooves, dull bronze edges, very wide and heavy, skirt of armored scales on the sides." + FIM,
 "muralha_chifre": CHIFRE + "Very short and wide shield-shaped horn like a battering plate or a triceratops frill, rough grey-green stone chitin, knobs on the rim, moss in the grooves, dull bronze edge." + FIM,
 "vendaval_casco": CASCO + "Tiger beetle racer: sleek aerodynamic sapphire blue and turquoise iridescent chitin, long swept-back blade-like fins along the edges, feather-like grooves flowing backwards, narrow pointed tail, silver veins." + FIM,
 "vendaval_chifre": CHIFRE + "Pair of slender swept-back curved blades joined at the root like a swallow tail, sapphire blue and turquoise iridescent chitin, silver veins, razor thin edges." + FIM,
 "farol_casco": CASCO + "Firefly scarab lantern: translucent honey amber shell with round glowing windows arranged like honeycomb, framed by delicate dark bronze filigree, sun rays engraved from the front, soft rounded silhouette." + FIM,
 "farol_chifre": CHIFRE + "Slender curved stem ending in a round amber lantern bulb held by three thin claws, honey amber glass, dark bronze filigree." + FIM}
def chave():
    k = os.environ.get("MESHY_API_KEY", "")
    if not k and os.path.exists(".env"):
        for l in open(".env", encoding="utf-8"):
            if l.startswith("MESHY_API_KEY="): k = l.split("=", 1)[1].strip().strip('"\'')
    return k or sys.exit("falta MESHY_API_KEY")
K = chave(); U = "https://api.meshy.ai/openapi/v2/"
def fala(rota, corpo=None):
    r = urllib.request.Request(U + rota, data=json.dumps(corpo).encode() if corpo else None, headers={"Authorization": "Bearer " + K, "Content-Type": "application/json"})
    try: return json.loads(urllib.request.urlopen(r, timeout=60).read())
    except urllib.error.HTTPError as e: sys.exit("Meshy respondeu %d: %s" % (e.code, e.read().decode()[:400]))
D = sys.argv[1]; os.makedirs(D, exist_ok=True); T = D + "/tarefas.json"; t = json.load(open(T)) if os.path.exists(T) else {}
quer = [n for n in (sys.argv[2:] or P) if not os.path.exists(f"{D}/{n}.glb")]
for n in quer:
    if n not in t:
        assert len(P[n]) <= 800, (n, len(P[n]))
        t[n] = fala("text-to-3d", {"prompt": P[n], "ai_model": "meshy-7.5", "should_texture": True, "texture_model": "meshy-7", "enable_pbr": True, "should_remesh": True, "target_polycount": 30000 if "casco" in n else 14000, "target_formats": ["glb"]})["id"]; json.dump(t, open(T, "w"), indent=1); print("pedido", n, flush=True)
ini = time.time()
while quer and time.time() - ini < 1500:
    time.sleep(12)
    for n in list(quer):
        r = fala("tasks/" + t[n])
        if r["status"] == "SUCCEEDED":
            o = r["output"]
            for u, a in ((o["model_urls"]["glb"], n + ".glb"), (o["thumbnail_url"], n + ".png")): open(f"{D}/{a}", "wb").write(urllib.request.urlopen(u, timeout=120).read())
            quer.remove(n); print("pronto", n, o.get("face_count"), "faces", r.get("consumed_credits"), "créditos", round(time.time() - ini), "s", flush=True)
        elif r["status"] in ("FAILED", "CANCELED", "EXPIRED"): quer.remove(n); t.pop(n); json.dump(t, open(T, "w"), indent=1); print("falhou", n, r.get("task_error"), flush=True)
print("faltam", quer)
