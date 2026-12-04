"""Reddit para IA Virales.

Regla: Reddit va por RSS con curl/urllib y una petición cada 20 s; no probar navegadores ni pedirle nada al usuario.
Orden: API OAuth (si .secretos/reddit_oauth.json tiene credenciales reales) -> RSS -> no disponible.
Los secretos nunca se imprimen.

Uso:  python -I reddit.py --subs MachineLearning computervision ... --consultas "computer vision" "quantization"
Salida: JSON por stdout -> {"modo": "oauth|rss|no_disponible", "items": [...], "errores": [...]}
"""
import argparse, base64, json, re, sys, time, html, pathlib, os, subprocess
import urllib.request, urllib.parse, urllib.error
import xml.etree.ElementTree as ET

ESPERA = 20
ATOM = "{http://www.w3.org/2005/Atom}"
VAULT = pathlib.Path(__file__).resolve().parents[4]
CRED = VAULT / ".secretos" / "reddit_oauth.json"
_ultima = [0.0]


def pausa():
    falta = ESPERA - (time.time() - _ultima[0])
    if falta > 0:
        time.sleep(falta)
    _ultima[0] = time.time()


def _curl_sistema():
    """curl.exe de Windows: valida certificados con el almacén de Windows, como el navegador."""
    if os.name == "nt":
        c = os.path.join(os.environ.get("SystemRoot", r"C:\Windows"), "System32", "curl.exe")
        if os.path.exists(c):
            return c
    return None


def peticion(url, headers, data=None):
    pausa()
    curl = _curl_sistema()
    if curl:
        # La configuración va por stdin: las credenciales nunca aparecen en la línea de comandos.
        cfg = [f'url = "{url}"', "silent", "show-error", "fail", "location", "max-time = 25"]
        cfg += [f'header = "{k}: {v}"' for k, v in headers.items()]
        if data:
            cfg.append(f'data = "{data.decode()}"')
        r = subprocess.run([curl, "--config", "-"], input="\n".join(cfg).encode(), capture_output=True)
        if r.returncode:
            raise RuntimeError(f"curl {r.returncode}: {r.stderr.decode(errors='replace').strip()[:150]}")
        return r.stdout
    req = urllib.request.Request(url, headers=headers, data=data)
    with urllib.request.urlopen(req, timeout=25) as r:
        return r.read()


def limpia(t, n=300):
    t = re.sub(r"<[^>]+>", " ", html.unescape(t or ""))
    return re.sub(r"\s+", " ", t).strip()[:n]


def credenciales():
    try:
        c = json.loads(CRED.read_text(encoding="utf-8-sig"))
        if c.get("client_id") and not c["client_id"].startswith("PEGA"):
            return c
    except Exception:
        pass
    return None


def via_oauth(c, subs, consultas):
    ua = f"windows:ia-virales:v0.1 (by /u/{c.get('reddit_user', 'unknown')})"
    auth = base64.b64encode(f"{c['client_id']}:{c['client_secret']}".encode()).decode()
    tok = json.loads(peticion("https://www.reddit.com/api/v1/access_token",
                              {"User-Agent": ua, "Authorization": f"Basic {auth}"},
                              b"grant_type=client_credentials"))["access_token"]
    h = {"User-Agent": ua, "Authorization": f"bearer {tok}"}
    urls = [f"https://oauth.reddit.com/r/{'+'.join(subs)}/top?t=day&limit=50"]
    urls += [f"https://oauth.reddit.com/search?q={urllib.parse.quote(q)}&sort=top&t=day&limit=15" for q in consultas]
    items = []
    for u in urls:
        for ch in json.loads(peticion(u, h))["data"]["children"]:
            d = ch["data"]
            items.append(dict(fuente=f"r/{d['subreddit']}", titulo=d["title"],
                              url=d.get("url_overridden_by_dest") or f"https://www.reddit.com{d['permalink']}",
                              hilo=f"https://www.reddit.com{d['permalink']}",
                              votos=d.get("score"), comentarios=d.get("num_comments"),
                              resumen=limpia(d.get("selftext"))))
    return items


def via_rss(subs, consultas):
    h = {"User-Agent": "windows:ia-virales:v0.1 (personal RSS reader)"}
    urls = [f"https://www.reddit.com/r/{'+'.join(subs)}/top/.rss?t=day&limit=50"]
    urls += [f"https://www.reddit.com/search.rss?q={urllib.parse.quote(q)}&sort=top&t=day" for q in consultas]
    items = []
    for u in urls:
        root = ET.fromstring(peticion(u, h))
        entradas = list(root.iter(f"{ATOM}entry"))
        if not entradas and "Not Found" in (root.findtext(f"{ATOM}title") or ""):
            raise RuntimeError("Reddit responde 'Not Found' (bloqueo de red)")
        for e in entradas:
            link = e.find(f"{ATOM}link")
            cat = e.find(f"{ATOM}category")
            items.append(dict(fuente=f"r/{cat.get('term')}" if cat is not None else "Reddit",
                              titulo=e.findtext(f"{ATOM}title"),
                              url=link.get("href") if link is not None else None,
                              hilo=link.get("href") if link is not None else None,
                              resumen=limpia(e.findtext(f"{ATOM}content"))))
    return items


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--subs", nargs="+", required=True)
    ap.add_argument("--consultas", nargs="*", default=[])
    a = ap.parse_args()
    errores = []
    c = credenciales()
    if c:
        try:
            return {"modo": "oauth", "items": via_oauth(c, a.subs, a.consultas), "errores": errores}
        except Exception as e:
            errores.append(f"OAuth: {type(e).__name__}: {str(e)[:150]}")
    try:
        return {"modo": "rss", "items": via_rss(a.subs, a.consultas), "errores": errores}
    except Exception as e:
        errores.append(f"RSS: {type(e).__name__}: {str(e)[:150]}")
    return {"modo": "no_disponible", "items": [], "errores": errores}


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    json.dump(main(), sys.stdout, ensure_ascii=False, indent=1)
