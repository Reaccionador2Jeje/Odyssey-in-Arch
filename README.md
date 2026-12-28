# Odyssey in Arch

**Versión 0.1.0 — Los portales.** RPG de acción y plataformas 2D, desarrollado en Godot 4 y GDScript. Una aventura original de AtDev en la que Tux y GNU cruzan las regiones del universo Linux para rescatar a sus habitantes y enfrentarse a Kali, el dragón de los portales.

## Jugar en Linux

Instala Godot 4 (recomendado 4.3 o posterior), descarga o clona este repositorio y ejecuta:

```sh
git clone https://github.com/Reaccionador2Jeje/Odyssey-in-Arch.git
cd Odyssey-in-Arch
godot --path .
```

Si el ejecutable se llama `godot4`, reemplaza `godot` por `godot4`. También se puede importar `project.godot` desde el editor y pulsar F6/F5 (F5 ejecuta el proyecto principal).

## Primera campaña

- Siete regiones con plataformas y paletas propias: Antártida, Arch, Debian, Ubuntu, Mint, Fedora y Kali.
- Tux ataca con rapidez; GNU es más fuerte. El segundo personaje acompaña visualmente al jugador. Cambio en tiempo real, salto, esquiva y daño con invulnerabilidad breve.
- 35 enemigos comunes y siete jefes durante la campaña; ataques cuerpo a cuerpo, proyectiles, embestidas y defensa.
- 21 habitantes por rescatar, tres por región. Los portales exigen rescatar a los tres y vencer al jefe.
- Monedas, pociones, cinco mejoras de ataque, inventario y tienda accesible desde la mochila.
- Guardado automático al comenzar región y rescatar habitantes; guardado manual en pausa. Al continuar se recupera el progreso de la región y se reaparece al principio.
- Menú, diálogo de entrada, pausa, pantalla de victoria y reintento.
- Arte provisional dibujado mediante primitivas 2D, sin descargas de recursos externos.

## Controles

| Acción | Teclado | Mando |
|---|---|---|
| Mover | A/D o flechas | Stick izquierdo / cruceta |
| Saltar | Espacio, W o arriba | A |
| Atacar | J o Z | X |
| Esquivar | K o Shift | B |
| Cambiar personaje | Q o Tab | Y |
| Interactuar | E | RB |
| Inventario | I | LB |
| Poción | H | Arriba en cruceta |
| Pausa | Esc | Start |

Los nombres de botones corresponden a la distribución Xbox; otros mandos se mapean a través de Godot.

## Pruebas

```sh
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . --editor --import --quit
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . --script res://tests/smoke.gd
```

El segundo comando ejecuta pruebas automatizadas sobre la escena real, incluyendo movimiento, salto, cambio de héroe, daños, inventario, guardado y los siete portales. Las pruebas de progresión colocan al personaje directamente junto a objetivos para verificar la lógica; no sustituyen una partida manual completa.

## Rendimiento y límites

Se utiliza GL Compatibility, resolución virtual 960×540 y una región activa a la vez, sin dependencias gráficas externas. El motor se ha ejecutado en modo headless en Godot 4.8; la compatibilidad gráfica con Intel HD 3000 y el mando físico todavía necesita pruebas en hardware real. No hay compilación binaria publicada todavía.

Esta es una primera campaña funcional, no la edición final. Pendientes: sprites definitivos, animaciones y audio, más enemigos y misiones, localización y cooperativo local. La historia es ficción y sátira: no representa hechos reales sobre distribuciones, empresas o modelos de IA. Las mascotas y marcas pertenecen a sus respectivos titulares; el código se publica con la licencia GPL-3.0 elegida en el repositorio (véase LICENSE), sin garantía. Los permisos de distribución de los elementos de marca deben revisarse antes de una distribución comercial.
