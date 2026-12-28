# Odyssey in Arch

**0.6.2 — Reclutamiento y selección de héroes.** Un RPG de acción y plataformas 2D de AtDev. Tux y GNU recorren las regiones del universo Linux en busca de sus habitantes y de Kali, el dragón de los portales.

## Cómo jugar

Instala Godot 4.3 o posterior y ejecuta:

```sh
git clone https://github.com/Reaccionador2Jeje/Odyssey-in-Arch.git
cd Odyssey-in-Arch
sh jugar.sh
```

El lanzador prefiere el ejecutable local `./Godot_v4.8-stable_linux.x86_64` y detecta Godot 4 automáticamente y fuerza GL Compatibility. También puedes ejecutar `godot --path .` directamente; la versión 0.5.0 carga las texturas desde su fuente si falta la caché de importación. También puedes importar `project.godot` desde el editor y pulsar F5.

## Campaña

- 12 regiones: Antártida, Arch, Debian, Ubuntu, Mint, Fedora, openSUSE, Gentoo, Alpine, Void, NixOS y Kali.
- 36 habitantes identificados por nombre, 96 enemigos comunes y 24 jefes (dos por región), con tres fases, embestidas, recuperación vulnerable, salto sísmico, proyectiles en abanico, lluvia de fichas, barridos y tormentas. Los portales requieren vencer a los dos jefes y rescatar a los tres habitantes. Los jefes son representaciones ficticias, no afirmaciones sobre los proyectos reales.
- Cada nivel tiene 4.260 píxeles virtuales de anchura, recorridos propios con desniveles, plataformas móviles, resortes, trampas, 30 coleccionables de moneda, un cofre y un punto de control.
- Tux es más veloz y GNU tiene ataques más fuertes. Corre con inercia, rueda contra enemigos, salta para rebotar y ajusta la altura del salto soltando el botón. Combos de tres golpes, embestidas en el aire limitadas por salto, anticipación de cámara y efectos de impacto.
- Juega en solitario alternando los protagonistas o en cooperativo local con dos jugadores; la cámara es compartida, con reanimación de compañeros, mochila y recursos comunes.
- Diálogos de varias páginas, mapa de las regiones, menú, pausa, inventario, pociones, ataque y armadura mejorables.
- Guardado automático al rescatar, abrir cofres y avanzar; punto de control, guardado manual y migración del sistema anterior. Un guardado antiguo que llegó a Kali continúa por las nuevas regiones y conserva la mochila.
- Banda sonora instrumental original: 19 composiciones independientes, de aproximadamente 52 segundos: 12 regiones, menú, jefe, jefe final, bonus, vagonetas, agua y persecución. Arreglos originales de estética de consola de 16 bits, con instrumentos muestreados, síncopas, percusión acústica, bajos y armonías variadas. Transiciones de 0,7 segundos entre pistas, volumen reducido durante pausa, mapa y mochila; opción de silenciarla. No incluye música de otros videojuegos.

## Estilo visual

Los 24 jefes poseen modelos prerenderizados propios, basados en seis familias de máquinas y criaturas con variaciones de color y ataques identificados por nombre. Los modelos originales de Tux, GNU, máquinas y dragón se crearon con geometría, materiales y luces en Blender. Los atlas 2D se prerenderizan fuera del juego con cámara ortográfica, y los escenarios procedimentales 3D se convierten en texturas con fondo transparente para capas de parallax. El resultado recuerda a la estética general de las plataformas de 16 bits con gráficos prerenderizados, sin reutilizar niveles, melodías, personajes, sprites ni texturas de otros videojuegos.

No hace falta Blender para jugar. Los atlas ya están en el repositorio; para regenerarlos instala Blender e ImageMagick y ejecuta `sh tools/render_art.sh` y `sh tools/render_world.sh` y `sh tools/render_bosses.sh`. La actualización incluye 12 fondos, 12 materiales de suelo y 12 atlas de objetos decorativos específicos (36 elementos en tres atlas).

## Controles

| Acción | Jugador 1 | Jugador 2 | Mando |
|---|---|---|---|
| Mover | A/D (flechas también en solitario) | Izquierda/derecha | Stick / cruceta |
| Correr | Shift | Coma | RT o click stick izquierdo |
| Saltar | Espacio, W | Arriba | A |
| Atacar | J o Z | M | X |
| Rodar | K | N | B |
| Cambiar héroe (solo) | Q o Tab | — | Y |
| Interactuar/reanimar | E | L | RB |
| Poción | H | O | Arriba en cruceta |
| Inventario | I | — | LB |
| Mapa | P | — | Back |
| Pausa | Esc | — | Start |

Dos mandos deben estar conectados como dispositivos 0 y 1. En tramos especiales: E/RB activa el mecanismo, Espacio/A salta o suelta, S/abajo bucea. No hay multijugador online. Los nombres de botones siguen la distribución Xbox; Godot adapta otros mandos compatibles.

## Pruebas

```sh
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --path . --editor --import --quit
godot --headless --path . --script res://tests/smoke.gd
```

Las pruebas ejecutan la escena real y verifican controles, movimiento, ataques rodantes, salto, inventario, audio, sprites, progreso de las doce regiones, cofres, coleccionables, guardado, migración y cooperativo. Algunas comprobaciones avanzan colocando al jugador junto a objetivos para probar la lógica, no sustituyen una partida manual.

## Si aparece solo el fondo o una pantalla de carga

Actualiza con `git pull origin main` y ejecuta `sh jugar.sh`. Si vienes de una versión anterior, puedes reconstruir la caché con `godot --headless --editor --import --quit` (o `godot4`). No borres la partida en `user://`. En caso de fallo, copia los errores de la terminal.

## Rendimiento y límites

GL Compatibility, resolución interna 480×270 con escala a 960×540, modelos prerenderizados y audio comprimido. El motor no carga modelos 3D durante el juego. Pruebas headless y comprobación visual automatizada mediante OpenGL por software en CI; queda pendiente una partida manual completa y medir rendimiento y mandos con hardware real. Esta versión es un prototipo funcional: queda por mejorar las animaciones, la variedad de enemigos, el equilibrio de combate, la historia y la cantidad de decorados. No hay exportación ejecutable todavía.

La historia es ficción satírica. El código se publica con la licencia GPL-3.0 escogida en este repositorio, sin garantía (LICENSE). Las marcas y mascotas de terceros pertenecen a sus titulares; la licencia de esos elementos debe revisarse antes de una distribución comercial. Los gráficos y la banda sonora son originales de este proyecto.

## Reparto de la expansión

| Región | Jefe regional | Segundo jefe |
|---|---|---|
| Antártida | Windows 11 | Microsoft 365 |
| Arch | macOS | Adobe Creative Cloud |
| Debian | Autodesk AutoCAD | Adobe Photoshop |
| Ubuntu | Roblox | Unity Pro |
| Mint | Spotify Premium | Discord Nitro |
| Fedora | ChatGPT | Microsoft Copilot |
| openSUSE | Google Gemini | Midjourney |
| Gentoo | Oracle Database | MATLAB |
| Alpine | Apple iOS | Google Play |
| Void | Grok | Claude |
| NixOS | Sora | Runway |
| Kali | Kali, dragón de los portales | Google Chrome |

El bestiario del menú presenta los habitantes y los dos proyectos de cada región. Los proyectos son nombres de referencia para la sátira del universo ficticio; no todos tienen las mismas licencias, modelos de negocio ni características reales. Un guardado v2 con un jefe ya derrotado conserva el progreso de esa región. Para enfrentar todas las nuevas batallas, empieza una partida nueva. No se usan logotipos oficiales. La banda sonora 0.6.1 reemplaza los temas de prototipo por composiciones independientes.

## Expansión 0.5.0 — Aventura de 16 bits

- Resolución interna 480×270 y ampliación a ventana 960×540; cámara con anticipación, seguimiento vertical, marcos de combate y HUD clásico.
- 12 nuevas capas de profundidad con escenas prerenderizadas, decoración en primer plano, cascadas y 32 poses adicionales de Tux y GNU. Rampas con colisión convexa.
- Cañones de lanzamiento (Antártida y openSUSE), cuerdas (Arch, Mint y NixOS), vagonetas con salto y obstáculos (Debian, Gentoo y Void), agua con control de profundidad (Fedora y Alpine), persecuciones (Ubuntu y Kali).
- Dos rutas secretas por región: siete fichas contra reloj, recompensa persistente, música de desafío. Las arenas de los 24 jefes tienen cierre y cámara propios.
- Mapamundi interactivo tras los portales y desde pausa. Puedes repetir las regiones anteriores en modo práctica; el modo práctica no sobrescribe el guardado ni transfiere premios.
- Cuatro pistas originales adicionales (bonus, mina, agua, persecución), ocho efectos sonoros. Los temas anteriores se conservan.
- Regenera los nuevos atlas con `sh tools/render_depth.sh` y `sh tools/render_motion.sh`.
- Pruebas de mecanismos: `godot --headless --path . --script tests/adventure.gd`. Las pruebas verifican estados y movimiento, no sustituyen una partida humana completa.

Los mecanismos ofrecen rutas opcionales dentro de los niveles existentes; las rutas secretas son tramos de plataformas con temporizador, no escenas independientes. La resolución reducida busca dar aspecto retro y reducir trabajo gráfico, sin prometer FPS específicos en hardware antiguo.

## Expansión 0.6.0 — Ocho protagonistas

Se desbloquean por fragmentos al derrotar a los dos jefes de una región y completar sus rescates. En pausa, **Equipo y habilidades** permite escoger un líder y un compañero distintos; en solitario Q/Y intercambia la pareja. En cooperativo cada jugador controla el personaje que le asignaste. El catálogo muestra también los bloqueados, sus habilidades y el requisito para desbloquearlos.

| Protagonista | Fragmentos | Habilidad |
|---|---:|---|
| Tux | 0 | Proyectil de hielo; ralentiza a los enemigos |
| GNU | 0 | Embestida rúnica, onda de magia y cajas rompibles |
| Beastie (FreeBSD) | 1 | Bola de fuego y destello horizontal con comprobación de colisión |
| Puffy (OpenBSD) | 3 | Escudo temporal que mitiga el daño |
| Ferris (Rust) | 4 | Armadura pasiva y ataque de pinzas de área |
| Gopher (Go) | 6 | Ráfaga triple, velocidad y ataques rápidos |
| Konqi (KDE) | 8 | Vuelo breve y proyectil arcano |
| Octocat (GitHub) | 10 | Gancho hacia plataformas elevadas y proyectil alternativo |

F / pulsar stick derecho: habilidad del líder. R / gatillo izquierdo: habilidad de apoyo del compañero en solitario, con enfriamiento independiente. Jugador 2: punto / stick derecho del segundo mando. Los desbloqueos se derivan del progreso guardado, sin compras ni microtransacciones. Las partidas antiguas se migran sin perder sus monedas, fragmentos ni héroes.

Los seis nuevos personajes utilizan 48 poses prerenderizadas originales (reinterpretaciones del universo ficticio, no modelos oficiales). Regeneración: `sh tools/render_allies.sh`. Las habilidades se prueban con `godot --headless --path . --script tests/heroes.gd`. Las cajas de GNU son opcionales, para que no bloqueen a los jugadores que elijan otro equipo. El modo práctica no altera el progreso. Falta equilibrar las habilidades en una partida manual y verificar el rendimiento en hardware real.

## Actualización 0.6.1 — Banda sonora

Cada pista se compuso individualmente para su contexto; no se recortaron secciones de una misma suite.

| Contexto | Dirección musical |
|---|---|
| Menú | Vibráfono, bajo y metales juguetones |
| Antártida | Mallets, campanas y ambiente helado |
| Arch | Flautas, percusión de montaña y cuerdas pulsadas |
| Debian | Clavicordio, marimba y misterio |
| Ubuntu | Percusión de manos y acordes cálidos |
| Mint | Congas, marimba, flautas y bajo sincopado |
| Fedora | Piano eléctrico y percusión metálica |
| openSUSE | Kalimba, guitarra y jazz tropical |
| Gentoo | Percusión industrial y metales disonantes |
| Alpine | Mallets y flautas suaves |
| Void | Ritmo ferroviario y bajo funky |
| NixOS | Piano eléctrico y acentos cambiantes |
| Kali | Tambores rituales y tensión |
| Vagonetas, agua, bonus, persecución | Cuatro temas independientes |
| Jefe y final | Dos temas de batalla independientes |

Audio Ogg Vorbis comprimido estéreo, con normalización de niveles y bucle activo en Godot. Las transiciones utilizan como máximo dos reproductores de música durante 0,7 segundos; después se libera la pista saliente. Las composiciones son originales generadas por Sound; no contienen pistas ni fragmentos extraídos de videojuegos existentes. La dirección musical de la tabla describe la intención compositiva, no una transcripción de instrumentos. Prueba del catálogo: `godot --headless --path . --script tests/music.gd`.

## 0.6.2 — Reclutamiento de protagonistas

Al completar cada portal que concede un nuevo héroe, este ocupa automáticamente el puesto de compañero (jugador 2 en cooperativo) y se guarda la pareja. El compañero anterior sigue disponible en el equipo, igual que todos los héroes desbloqueados. Q/Y intercambia los dos personajes activos en solitario. T abre el equipo directamente; con mando, Start > Equipo y habilidades. Selecciona el puesto líder/compañero y pulsa el nombre de cualquier héroe disponible para equiparlo inmediatamente. Esc/Start o Volver a jugar cierra el menú.

El guardado v6 conserva el progreso de las partidas anteriores. En los guardados v5 que aún conservan Tux y GNU como pareja predeterminada, se incorpora el último héroe ya desbloqueado como compañero; las parejas personalizadas se respetan. Hay dos personajes activos, no ocho simultáneos. Las pruebas de reclutamiento recorren los portales y el menú real, además de la migración y cooperativo.
