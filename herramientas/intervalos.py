"""Media, desviación estándar e intervalo de confianza del 95 % (t de Student) por condición.

Lee los CSV que descarga el modo medición de la escena. Cada archivo se nombra
<dispositivo>_<version>.csv (por ejemplo celular_base.csv o pc_editor_opt1.csv) y
se guarda en mediciones/. Uso, desde la raíz del repositorio:

    python herramientas/intervalos.py mediciones/*.csv

Imprime una tabla en Markdown y escribe mediciones/resumen.csv.
"""

import csv
import math
import statistics
import sys
from pathlib import Path

# t de Student de dos colas al 95 %, por grados de libertad (n - 1).
T_95 = {1: 12.706, 2: 4.303, 3: 3.182, 4: 2.776, 5: 2.571, 6: 2.447, 7: 2.365,
        8: 2.306, 9: 2.262, 10: 2.228, 15: 2.131, 20: 2.086, 30: 2.042}


def t_95(gl: int) -> float:
    if gl in T_95:
        return T_95[gl]
    menores = [k for k in T_95 if k <= gl]
    return T_95[max(menores)] if menores else T_95[1]


def resumen(valores: list[float]) -> tuple[float, float, float, float]:
    n = len(valores)
    media = statistics.mean(valores)
    de = statistics.stdev(valores) if n > 1 else 0.0
    margen = t_95(n - 1) * de / math.sqrt(n) if n > 1 else float("nan")
    return media, de, media - margen, media + margen


def main(rutas: list[str]) -> None:
    grupos: dict[tuple[str, str, str], dict[str, list[float]]] = {}
    for ruta in rutas:
        dispositivo = Path(ruta).stem.split("_")[0]
        if Path(ruta).stem.startswith("pc_editor"):
            dispositivo = "pc_editor"
        elif Path(ruta).stem.startswith("pc_navegador"):
            dispositivo = "pc_navegador"
        with open(ruta, encoding="utf-8") as f:
            for fila in csv.DictReader(f):
                clave = (dispositivo, fila["version"], fila["condicion"])
                g = grupos.setdefault(clave, {"fps": [], "ms": []})
                g["fps"].append(float(fila["fps_medio"]))
                g["ms"].append(float(fila["ms_medio"]))

    print("| Dispositivo | Versión | Condición | n | FPS media | FPS DE | FPS IC 95 % | ms media | ms DE | ms IC 95 % |")
    print("|---|---|---|---|---|---|---|---|---|---|")
    salida = []
    for (disp, ver, cond), g in sorted(grupos.items()):
        f_m, f_de, f_lo, f_hi = resumen(g["fps"])
        m_m, m_de, m_lo, m_hi = resumen(g["ms"])
        print(f"| {disp} | {ver} | {cond} | {len(g['fps'])} | {f_m:.1f} | {f_de:.2f} | [{f_lo:.1f}; {f_hi:.1f}] "
              f"| {m_m:.2f} | {m_de:.3f} | [{m_lo:.2f}; {m_hi:.2f}] |")
        salida.append([disp, ver, cond, len(g["fps"]), f_m, f_de, f_lo, f_hi, m_m, m_de, m_lo, m_hi])

    destino = Path("mediciones/resumen.csv")
    destino.parent.mkdir(exist_ok=True)
    with open(destino, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["dispositivo", "version", "condicion", "n", "fps_media", "fps_de", "fps_ic_inf", "fps_ic_sup",
                    "ms_media", "ms_de", "ms_ic_inf", "ms_ic_sup"])
        w.writerows(salida)
    print(f"\nResumen escrito en {destino}. Dos condiciones difieren de verdad si sus intervalos no se cruzan.")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(sys.argv[1:])
