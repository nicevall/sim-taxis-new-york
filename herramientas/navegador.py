"""navegador.py <pc|celular> <url> <nombre> [condiciones] [--sin-tope] [--mirar]
Mide la escena web en Chrome. 'celular' emula un Galaxy A34 (pantalla, densidad, táctil, CPU frenada)."""
import sys, re, time, json
from pathlib import Path
from playwright.sync_api import sync_playwright
modo, url, nombre = sys.argv[1:4]
conds = [c for c in sys.argv[4:] if not c.startswith('--')] or ['linea_base']
AQ = Path(__file__).resolve().parent / 'med'
args = ['--window-size=1400,900', '--force_high_performance_gpu']
if '--sin-tope' in sys.argv: args += ['--disable-gpu-vsync', '--disable-frame-rate-limit']
with sync_playwright() as p:
    b = p.chromium.launch(channel='chrome', headless=False, args=args)
    cfg = dict(viewport={'width': 1280, 'height': 720})
    if modo == 'celular':
        cfg = dict(viewport={'width': 868, 'height': 390}, device_scale_factor=2.7, is_mobile=True, has_touch=True,
                   user_agent=f'Mozilla/5.0 (Linux; Android 15; SM-A346M) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/{b.version.split(".")[0]}.0.0.0 Mobile Safari/537.36')
    c = b.new_context(**cfg); pg = c.new_page()
    filas = []
    pg.on('console', lambda m: (filas.append(m.text), print(m.text, flush=True)) if 'MEDICION' in m.text or 'ERROR' in m.text else None)
    pg.goto(url); pg.wait_for_timeout(9000)
    if modo == 'celular':
        c.new_cdp_session(pg).send('Emulation.setCPUThrottlingRate', {'rate': 6})
    print('chrome', b.version, pg.evaluate("""()=>{const g=document.createElement('canvas').getContext('webgl2');const e=g.getExtension('WEBGL_debug_renderer_info');
      const k=document.querySelector('canvas');return [g.getParameter(e.UNMASKED_RENDERER_WEBGL),k.width,k.height,innerWidth,innerHeight]}"""), flush=True)
    pg.screenshot(path=str(AQ / f'{nombre}_inicio.png'))
    if '--mirar' in sys.argv: b.close(); sys.exit()
    W, H = pg.viewport_size['width'], pg.viewport_size['height']
    e = float(next((a.split('=')[1] for a in sys.argv if a.startswith('--e=')), 1))
    # Botones del panel: ancho 280 a 12 px del borde derecho, alto 40 más 6 de separación, desde y=72
    boton = lambda i: pg.mouse.click(W - (292 - 140) * e, (72 + 20 + 46 * i) * e)
    esc = tax = False
    for cond in conds:
        if ('escala' in cond) != esc: boton(1); esc = not esc; pg.wait_for_timeout(400)
        if ('sin_taxis' in cond) != tax: boton(2); tax = not tax; pg.wait_for_timeout(400)
        antes = len(filas); boton(0); t = time.time()
        while len([f for f in filas[antes:] if 'MEDICION' in f]) < 5 and time.time() - t < 260: pg.wait_for_timeout(1000)
        pg.wait_for_timeout(600); pg.screenshot(path=str(AQ / f'{nombre}_{cond}.png'))
    (AQ / f'{nombre}.log').write_text('\n'.join(filas), encoding='utf-8'); b.close()
