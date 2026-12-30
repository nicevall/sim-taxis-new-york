# Guía de la escena

Reglas propias de este proyecto: Godot 4.7.2, Compatibility, web sin hilos, WebXR en Quest y teléfono.

## Luz y modelos

1. La luz de la cuadra está horneada. Edificios y suelo usan materiales sin luz (`materiales/`); solo los taxis reciben la luz del sol y del cielo, sin mapa de sombras. La sombra del taxi es una mancha en un plano.
2. Un edificio es una malla con una sola textura de 2048. Se rehace con `herramientas/hornear_edificio.py`; el suelo y el taxi, con `herramientas/hornear_calle.py`. Los originales no entran en el repositorio.
3. Si cambia el sol o una posición, cambia en tres sitios: los dos scripts de horneado y la escena (`Sol` en `main.tscn`, `FILA` en `scripts/cuadra.gd`).
4. Lo que se repite va en MultiMesh. Sin glow ni contornos en toda la pantalla: ambos piden pasadas extra.
5. Texturas de color en Basis Universal con mipmaps; `luz_suelo.png`, sin comprimir.

## Presupuesto de partida

Lo que dibuja hoy la vista más pesada de `herramientas/capturas.gd`: 21 llamadas y 65 000 triángulos, sin panel. Paquete de datos: unos 22 MB. Si un cambio lo sube, se mide antes de aceptarlo.

## Letrero y panel

Colores y tipografía salen de `scripts/estilo.gd`. El letrero se dibuja en una textura solo cuando cambia un dato. En el teléfono el panel se agranda para que los botones se puedan tocar.

## Medir

La dirección con `?medir` abre el panel de rendimiento y empieza el protocolo de 30 s más cinco réplicas. Los clics por posición de `herramientas/navegador.py` corresponden al panel anterior. Un teléfono emulado usa la tarjeta gráfica de la PC: no sirve para afirmar cómo rinde un teléfono o un Quest.

## Créditos

Modelos de Quaternius, CC0 (Downtown City MegaKit Standard y Cars Pack). Tipografía Overpass, licencia OFL (`fuentes/OFL.txt`).
