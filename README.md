# Sim Taxis New York

Proyecto del Grupo 3 de Simulación y Realidad Virtual (UIDE Loja, 2026). La escena muestra una cuadra de Midtown Center, la zona 161 de la Taxi and Limousine Commission de Nueva York, en la hora pico de 17:00 a 18:00 de un día laborable, con la flota de taxis amarillos que recoge pasajeros en esa zona. Corre en el computador, en el celular y en un Meta Quest desde el navegador, con WebXR.

**Escena publicada:** https://nicevall.github.io/sim-taxis-new-york/. Las versiones medidas en la GTA S8 están en `/base/`, `/opt1/` y `/opt2/`, y sus datos en `mediciones/`.

## Qué hace

El tablero de la escena muestra el mes, los viajes por hora, la flota y los viajes por taxi. Los viajes por hora salen del Avance 1 del grupo, con los registros públicos de la TLC de 2023: 524 en octubre y 486 en noviembre. La flota va de 170 a 220 taxis, de diez en diez, y cada taxi de la calle representa unos 20 de la flota. El modelo SimPy, que dará el estado ocupado o libre de cada taxi, entra en el Avance 2.

| Acción | Computador o celular | Meta Quest |
|---|---|---|
| Mirar alrededor | Arrastrar con el ratón o el dedo | Mover la cabeza |
| Cambiar de mes | Botones OCTUBRE y NOVIEMBRE | Botón A |
| Cambiar la flota | Botones MENOS 10 y MÁS 10 | Gatillo izquierdo (suma 10 y vuelve a 170) |
| Señalar un taxi | Clic o toque sobre el taxi | Rayo y gatillo derecho |
| Entrar al visor | Botón Entrar en RV (solo si el navegador ofrece WebXR) | Botón Entrar en RV o Realidad mixta |

El contador de rendimiento muestra los fps y los milisegundos por cuadro en un Label de la pantalla y en un Label3D hijo de la XRCamera3D, que se ve dentro del visor.

## Estructura y convenciones

```
escenas/    main.tscn (escena principal), taxi.tscn y edificio.tscn (escenas reutilizables)
scripts/    un script por escena
modelos/    modelos 3D importados (vacía por ahora)
texturas/   texturas (vacía por ahora)
docs/       exportación web que publica GitHub Pages; no se edita a mano
build/      exportación local, excluida por .gitignore
```

Los nombres de carpetas y archivos van en minúsculas, sin espacios ni tildes. Las rutas son siempre del tipo `res://`, nunca absolutas. El `.gitignore` excluye `.godot/`, que Godot regenera al abrir el proyecto, y `build/`. El taxi es el objeto que más se repite: vive en `escenas/taxi.tscn` y `main.tscn` lo instancia doce veces. Los edificios también son instancias de `escenas/edificio.tscn`, con alto, ancho, fondo y color propios en el Inspector.

## Abrir y exportar

1. Godot 4.7.2, **Importar**, elegir `project.godot`. El renderizador es Compatibility (Project Settings, Rendering, Renderer), el que necesita la web.
2. **F5** abre la escena en el computador. Los botones de RV solo aparecen en la versión web, y en el editor la escena avisa que está en modo ventana.
3. **Project, Export**: el preset Web ya está creado, con Thread Support desactivado (GitHub Pages no envía las cabeceras que exigen los hilos) y la ruta `build/web/index.html`. Se exporta con **Export With Debug** activado.
4. Para probar en local: botón **Run in Browser** de Godot.
5. Se copia el contenido de `build/web/` a `docs/`. El script `publicar.sh` hace los pasos 3 y 5 desde la terminal: `GODOT=ruta/al/ejecutable ./publicar.sh`.
6. `git add .`, `git commit` y `git push`. En GitHub, **Settings, Pages, Deploy from a branch, main, /docs**.

La escena se publica con HTTPS porque el navegador solo permite WebXR en un contexto seguro, y la sesión inmersiva solo se abre tras un gesto del usuario, por eso se entra con un botón.

## Commits

Los mensajes siguen gitmoji con el formato `<emoji> <tipo>(<scope>): <descripción>`, con la tabla y los scopes de `herramientas/gitmoji.md`. El hook `.githooks/commit-msg` rechaza el commit que no cumple, y se activa una vez por clon con `git config core.hooksPath .githooks`.

## Quién hizo qué

| Integrante | Parte |
|---|---|
| Nicolás Cevallos | Proyecto Godot y exportación web |
| Iván E. Peralta | Repositorio en GitHub y publicación en GitHub Pages |
| Manuel A. Pacheco | Prueba en el celular y tabla de prueba |
| Franco R. Quezada | Escenas reutilizables, carpetas y README |

El Meta Quest no se probó: en la clase no hubo un visor disponible para el grupo.

Integrantes: Franco R. Quezada, Iván E. Peralta, Manuel A. Pacheco y Nicolás Cevallos.
