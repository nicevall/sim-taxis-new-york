Escala 0,5 y sin taxis de este registro no se usan: la tabla de la condición anterior seguía en pantalla y sumaba llamadas de dibujo. Se repitieron en una página recién abierta. La línea base de este registro sí se usa.

El celular es emulado: Chrome en la PC con pantalla de 868x390, densidad 2,7 y CPU frenada 6 veces (navegador.py).

Los registros pc_editor_*_panel_oculto.log tampoco se usan: son la base del editor antes del commit ba1f864, cuando el panel de medición quedaba fuera de la pantalla y se dibujaban menos llamadas. Sus medias fueron 1286,5 FPS (base), 1305,6 (escala 0,5) y 1386,5 (sin taxis).
