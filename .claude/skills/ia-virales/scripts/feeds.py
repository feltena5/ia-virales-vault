"""Feeds semilla de IA Virales (no son un límite: la búsqueda web abierta es la principal).

Uso:  python -I feeds.py [--horas 72]
Salida: JSON por stdout -> {"items": [...], "errores": [...]}
Cada item: fuente, titulo, url, fecha (ISO), resumen (recortado).
Usa el proxy de HTTPS_PROXY si existe (urllib lo coge solo).
"""
import argparse, json, re, sys, html, os, subprocess
import urllib.request
import xml.etree.ElementTree as ET
from datetime import datetime, timedelta, timezone
from email.utils import parsedate_to_datetime

UA = "ia-virales/0.1 (lector personal de novedades)"
GITHUB_REPOS = [
    # Agentes y herramientas de código
    "anthropics/claude-code", "openai/codex", "google-gemini/gemini-cli",
    "modelcontextprotocol/servers",
    # Librerías de IA y de visión
    "pytorch/pytorch", "huggingface/transformers", "ultralytics/ultralytics",
    "facebookresearch/sam2", "Project-MONAI/MONAI",
    # Despliegue
    "NVIDIA/TensorRT", "openvinotoolkit/openvino",
]
ARXIV = ["cs.CV", "cs.LG", "cs.AI", "cs.RO", "eess.IV", "q-bio.QM"]
ATOM = "{http://www.w3.org/2005/Atom}"


def _curl_sistema():
    """curl.exe de Windows: valida certificados con el almacén de Windows, como el navegador."""
    if os.name == "nt":
        c = os.path.join(os.environ.get("SystemRoot", r"C:\Windows"), "System32", "curl.exe")
        if os.path.exists(c):
            return c
    return None


def get(url, timeout=25):
    curl = _curl_sistema()
    if curl:
        cfg = f'url = "{url}"\nsilent\nshow-error\nfail\nlocation\nmax-time = {timeout}\nheader = "User-Agent: {UA}"\n'
        r = subprocess.run([curl, "--config", "-"], input=cfg.encode(), capture_output=True)
        if r.returncode:
            raise RuntimeError(f"curl {r.returncode}: {r.stderr.decode(errors='replace').strip()[:200]}")
        return r.stdout
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read()


def limpia(t, n=300):
    t = re.sub(r"<[^>]+>", " ", html.unescape(t or ""))
    return re.sub(r"\s+", " ", t).strip()[:n]


def fecha(s):
    if not s:
        return None
    try:
        return parsedate_to_datetime(s).astimezone(timezone.utc)
    except Exception:
        pass
    try:
        return datetime.fromisoformat(s.replace("Z", "+00:00")).astimezone(timezone.utc)
    except Exception:
        return None


def arxiv(cat):
    root = ET.fromstring(get(f"https://rss.arxiv.org/rss/{cat}"))
    for it in root.iter("item"):
        yield dict(fuente=f"arXiv {cat}", titulo=limpia(it.findtext("title"), 200),
                   url=it.findtext("link"), fecha=fecha(it.findtext("pubDate")),
                   resumen=limpia(it.findtext("description")))


def hf_daily():
    for p in json.loads(get("https://huggingface.co/api/daily_papers")):
        pp = p.get("paper", {})
        yield dict(fuente="HF Daily Papers", titulo=limpia(pp.get("title"), 200),
                   url=f"https://huggingface.co/papers/{pp.get('id')}",
                   fecha=fecha(p.get("publishedAt")),
                   resumen=limpia(pp.get("summary")) + f" [upvotes: {pp.get('upvotes', '?')}]")


def hn():
    desde = int((datetime.now(timezone.utc) - timedelta(hours=72)).timestamp())
    url = ("https://hn.algolia.com/api/v1/search?tags=story&query=AI&hitsPerPage=40"
           f"&numericFilters=points%3E30,created_at_i%3E{desde}")
    for h in json.loads(get(url)).get("hits", []):
        yield dict(fuente="Hacker News", titulo=h.get("title"),
                   url=h.get("url") or f"https://news.ycombinator.com/item?id={h.get('objectID')}",
                   fecha=fecha(h.get("created_at")),
                   resumen=f"{h.get('points')} puntos, {h.get('num_comments')} comentarios. "
                           f"Discusión: https://news.ycombinator.com/item?id={h.get('objectID')}")


def github(repo):
    root = ET.fromstring(get(f"https://github.com/{repo}/releases.atom"))
    for e in root.iter(f"{ATOM}entry"):
        link = e.find(f"{ATOM}link")
        yield dict(fuente=f"GitHub release {repo}", titulo=limpia(e.findtext(f"{ATOM}title"), 200),
                   url=link.get("href") if link is not None else None,
                   fecha=fecha(e.findtext(f"{ATOM}updated")),
                   resumen=limpia(e.findtext(f"{ATOM}content")))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--horas", type=int, default=72)
    a = ap.parse_args()
    corte = datetime.now(timezone.utc) - timedelta(hours=a.horas)

    tareas = [(f"arXiv {c}", (lambda c=c: arxiv(c))) for c in ARXIV]
    tareas += [("HF Daily Papers", hf_daily), ("Hacker News", hn)]
    tareas += [(f"GitHub {r}", (lambda r=r: github(r))) for r in GITHUB_REPOS]

    items, errores = [], []
    for nombre, f in tareas:
        try:
            n = 0
            for it in f():
                if it["fecha"] and it["fecha"] < corte:
                    continue
                it["fecha"] = it["fecha"].isoformat() if it["fecha"] else None
                items.append(it)
                n += 1
                if n >= 40:
                    break
        except Exception as e:
            errores.append(f"{nombre}: {type(e).__name__}: {e}")
    json.dump({"items": items, "errores": errores}, sys.stdout, ensure_ascii=False, indent=1)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
