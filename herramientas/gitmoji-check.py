#!/usr/bin/env python3
"""gitmoji-check — valida mensajes de commit contra la tabla de vault/core/gitmoji.md.

La tabla del vault es la ÚNICA fuente: este script la parsea, no trae una lista propia.
Agregar un emoji al proyecto = agregar la fila; nunca tocar este archivo.

Uso:
    python scripts/gitmoji-check.py --msg-file .git/COMMIT_EDITMSG   # hook commit-msg
    python scripts/gitmoji-check.py --rango origin/main..HEAD        # CI, commits del PR
    python scripts/gitmoji-check.py --ultimos 10                     # revisión manual

Instalación como hook local (opcional, lo hace el usuario — C14):
    git config core.hooksPath .githooks
    # y en .githooks/commit-msg:  python scripts/gitmoji-check.py --msg-file "$1"

Exit 0 si todo válido; 1 si algún mensaje viola el formato; 2 si no encuentra la tabla.
Solo stdlib.
"""
import argparse
import os
import re
import subprocess
import sys

VS16 = "️"                 # variation selector: ⚡️ y ⚡ son el mismo emoji para git
LARGO_MAXIMO = 72               # git-commits/SKILL.md: descripción ≤72 caracteres
# Filas de la tabla: | Situación | Emoji | `:codigo:` | tipo | `ejemplo` |
FILA_RE = re.compile(r"^\|([^|]*)\|([^|]*)\|([^|]*)\|([^|]*)\|")
# <emoji> <tipo>(<scope>): <descripción>   — el scope es opcional
ASUNTO_RE = re.compile(r"^(?P<emoji>\S+)\s+(?P<tipo>[a-z][\w-]*)(?:\((?P<scope>[^)]+)\))?:\s(?P<desc>.+)$")
# Commits que git genera o reescribe solo: no los produce el agente y no se validan.
PREFIJOS_EXENTOS = ("Merge ", "Revert ", "fixup!", "squash!", "amend!")


def salida_utf8():
    for flujo in (sys.stdout, sys.stderr):
        if hasattr(flujo, "reconfigure"):
            flujo.reconfigure(encoding="utf-8", errors="replace")


def normalizar(emoji: str) -> str:
    """Quita el variation selector: `⚡️` escrito a mano y `⚡` copiado son el mismo."""
    return emoji.replace(VS16, "").strip()


def leer_scopes(ruta: str, seccion: str = "Nomenclatura de scopes") -> set[str]:
    """Scopes válidos: primera celda entre backticks de las filas de tabla.

    Sirve para las dos fuentes sin código distinto: la tabla §Nomenclatura de
    `core/gitmoji.md` (repo del vault) y el `MAPA.md` de zonas que genera graf-deps
    (repo del código), que tiene la zona en la misma posición.
    """
    with open(ruta, encoding="utf-8", errors="replace") as fh:
        lineas = fh.read().splitlines()
    dentro = seccion is None
    scopes: set[str] = set()
    for linea in lineas:
        if linea.startswith("## "):
            # `seccion` puede aparecer como "## Nomenclatura de scopes — …"
            dentro = seccion is None or seccion.lower() in linea.lower()
            continue
        if not dentro:
            continue
        m = re.match(r"^\|\s*`([^`]+)`\s*\|", linea.strip())
        if m and re.fullmatch(r"[a-z][\w-]*", m.group(1)):
            scopes.add(m.group(1))
    return scopes


def leer_tabla(ruta: str) -> dict[str, set[str]]:
    """emoji normalizado → tipos válidos para ese emoji, desde la tabla del vault."""
    with open(ruta, encoding="utf-8") as fh:
        texto = fh.read()
    tabla: dict[str, set[str]] = {}
    for linea in texto.splitlines():
        m = FILA_RE.match(linea.strip())
        if not m:
            continue
        emoji, codigo, tipo = m.group(2).strip(), m.group(3).strip(), m.group(4).strip()
        # Descarta el header y el separador: el código siempre viene como `:nombre:`
        if not re.fullmatch(r"`:[\w+-]+:`", codigo):
            continue
        tipo = tipo.strip("`")
        if not re.fullmatch(r"[a-z][\w-]*", tipo):
            continue
        tabla.setdefault(normalizar(emoji), set()).add(tipo)
    return tabla


def validar(asunto: str, tabla: dict[str, set[str]], scopes: set[str] | None = None) -> list[str]:
    """Lista de problemas del asunto. Vacía = válido."""
    asunto = asunto.rstrip()
    if not asunto:
        return ["mensaje vacío"]
    if asunto.startswith(PREFIJOS_EXENTOS):
        return []

    m = ASUNTO_RE.match(asunto)
    if not m:
        return ["no respeta el formato `<emoji> <tipo>(<scope>): <descripción>` "
                "(ver skills/git-commits/SKILL.md)"]

    problemas = []
    emoji = normalizar(m.group("emoji"))
    tipo, desc = m.group("tipo"), m.group("desc")

    if emoji not in tabla:
        candidatos = sorted(e for e, tipos in tabla.items() if tipo in tipos)
        sugerencia = (f" · para el tipo `{tipo}` la tabla tiene: {' '.join(candidatos)}"
                      if candidatos else "")
        problemas.append(f"el emoji `{emoji}` NO está en la tabla de core/gitmoji.md{sugerencia}")
    elif tipo not in tabla[emoji]:
        problemas.append(f"el emoji `{emoji}` va con el tipo "
                         f"`{'` o `'.join(sorted(tabla[emoji]))}`, no con `{tipo}`")

    scope = m.group("scope")
    if scopes and scope and scope not in scopes:
        # El sinónimo típico contiene al canónico (`vault-doctor` ⊃ `doctor`) o comparte
        # prefijo (`vigia-stack` / `vigia`): las dos formas se buscan.
        cercanos = sorted(s for s in scopes
                          if s in scope or scope in s or s[:3] == scope[:3])
        pista = f" · ¿quisiste decir {' o '.join(f'`{c}`' for c in cercanos)}?" if cercanos else ""
        problemas.append(f"el scope `{scope}` no está en el vocabulario declarado{pista}")

    if desc[:1].isupper():
        problemas.append("la descripción arranca en mayúscula (va en minúscula)")
    if desc.endswith("."):
        problemas.append("la descripción termina en punto (va sin punto)")
    if len(desc) > LARGO_MAXIMO:
        problemas.append(f"descripción de {len(desc)} caracteres (máx {LARGO_MAXIMO})")
    return problemas


def asuntos_del_rango(rango: str, repo: str) -> list[tuple[str, str]]:
    """[(sha corto, asunto)] de un rango de revisiones."""
    r = subprocess.run(["git", "-C", repo, "log", "--format=%h%x00%s", rango],
                       capture_output=True, text=True, encoding="utf-8")
    if r.returncode != 0:
        print(f"ERROR: git log falló para '{rango}': {r.stderr.strip()}", file=sys.stderr)
        sys.exit(2)
    fuera = []
    for linea in r.stdout.splitlines():
        if "\x00" in linea:
            sha, asunto = linea.split("\x00", 1)
            fuera.append((sha, asunto))
    return fuera


def main() -> int:
    salida_utf8()
    aqui = os.path.dirname(os.path.abspath(__file__))
    raiz = os.path.dirname(aqui)
    ap = argparse.ArgumentParser(description="Valida commits contra core/gitmoji.md (C14).")
    ap.add_argument("--msg-file", help="archivo con el mensaje (hook commit-msg)")
    ap.add_argument("--rango", help="rango de revisiones, p. ej. origin/main..HEAD")
    ap.add_argument("--ultimos", type=int, help="validar los últimos N commits")
    ap.add_argument("--gitmoji", default=os.path.join(raiz, "vault", "core", "gitmoji.md"),
                    help="ruta a la tabla (def: vault/core/gitmoji.md)")
    ap.add_argument("--repo", default=raiz, help="raíz del repo (def: la del script)")
    ap.add_argument("--scopes", default=None,
                    help="archivo con el vocabulario de scopes: la tabla §Nomenclatura de "
                         "gitmoji.md (def) o el arquitectura/MAPA.md del repo de código")
    args = ap.parse_args()

    if not os.path.isfile(args.gitmoji):
        print(f"ERROR: no existe la tabla {args.gitmoji}", file=sys.stderr)
        return 2
    tabla = leer_tabla(args.gitmoji)
    if not tabla:
        print(f"ERROR: no se parseó ninguna fila de {args.gitmoji} "
              f"(¿cambió el formato de la tabla?)", file=sys.stderr)
        return 2

    fuente_scopes = args.scopes or args.gitmoji
    seccion = None if args.scopes else "Nomenclatura de scopes"
    scopes = leer_scopes(fuente_scopes, seccion) if os.path.isfile(fuente_scopes) else set()
    if not scopes:
        print(f"AVISO: sin vocabulario de scopes en {fuente_scopes} → el scope no se valida")

    if args.msg_file:
        with open(args.msg_file, encoding="utf-8", errors="replace") as fh:
            # El cuerpo y los comentarios de git no se validan: solo la primera línea.
            asunto = fh.readline()
        casos = [("(nuevo)", asunto)]
    elif args.rango:
        casos = asuntos_del_rango(args.rango, args.repo)
    elif args.ultimos:
        casos = asuntos_del_rango(f"-{args.ultimos}", args.repo)
    else:
        ap.error("hace falta --msg-file, --rango o --ultimos")

    fallidos = 0
    for sha, asunto in casos:
        problemas = validar(asunto, tabla, scopes)
        if problemas:
            fallidos += 1
            print(f"  RECHAZADO  {sha}  {asunto.rstrip()}")
            for p in problemas:
                print(f"             → {p}")

    print(f"gitmoji-check · {len(casos)} commit(s) · {len(tabla)} emojis · "
          f"{len(scopes)} scopes · {fallidos} rechazado(s)")
    if fallidos:
        print("El mensaje sale EXCLUSIVAMENTE de la tabla de core/gitmoji.md (C14). "
              "Si el emoji que necesitás no está, se agrega la FILA — no se inventa el emoji.")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
