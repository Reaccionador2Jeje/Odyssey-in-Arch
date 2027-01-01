# Odyssey in Arch

**0.8.0** Un RPG de acción y plataformas 2D de AtDev. Tux y GNU recorren las regiones del universo Linux en busca de sus habitantes y de Basalto, el dragón de los portales.

## Novedades de 0.8.0

- En las 24 regiones, la apertura y el desenlace se reproducen automáticamente. Enter o A avanza, P pausa y Esc o B salta. Los 48 guardianes tienen una presentación que se puede saltar antes del combate.
- El menú muestra a los protagonistas en marcha. Los 16 héroes usan 12 fotogramas de carrera cada uno, prerenderizados en Blender. Para regenerar el atlas con Blender e ImageMagick, ejecuta `blender -b -t 6 -P tools/render_stride.py`. No necesitas esos programas para jugar.
- La cámara y la interfaz conservan el campo de visión de 960×540 unidades. El paisaje combina fondo, cielo en movimiento, relieve, objetos del escenario y primer plano. El retrato identifica al héroe activo.
- En **Controles y opciones**, el detalle ligero limita el renderizado a 30 FPS y reduce partículas, vegetación y haces de luz. Se selecciona inicialmente para Intel HD 3000 o Intel SNB si el controlador expone ese nombre. El completo admite hasta 60 FPS. Son límites, no resultados de rendimiento. Ambos mantienen las físicas y los controles.
- Puedes silenciar los efectos y el ambiente por separado de la música. Se guardan las preferencias en `user://preferences.cfg`, independiente de la partida. Los cuatro ambientes y nueve efectos nuevos se sintetizan al iniciar. El salto conserva su soplido corto.

## Cómo jugar

Instala Godot 4.3 o posterior y ejecuta:

```sh
git clone https://github.com/Reaccionador2Jeje/Odyssey-in-Arch.git
cd Odyssey-in-Arch
sh jugar.sh
```

El lanzador prefiere el ejecutable local `./Godot_v4.8-stable_linux.x86_64` y detecta Godot 4 automáticamente y fuerza GL Compatibility. También puedes ejecutar `godot --path .` directamente; la versión 0.5.0 carga las texturas desde su fuente si falta la caché de importación. También puedes importar `project.godot` desde el editor y pulsar F5.

## Campaña

- 24 regiones en dos capítulos: Antártida hasta Kali, y 12 nuevas regiones desde Manjaro hasta Guix (ver tabla de expansión).
- 72 habitantes identificados por nombre, 192 enemigos comunes y 48 jefes (dos por región), con tres fases, embestidas, recuperación vulnerable, salto sísmico, proyectiles en abanico, lluvia de fichas, barridos y tormentas. Los portales requieren vencer a los dos jefes y rescatar a los tres habitantes. Los jefes son representaciones ficticias, no afirmaciones sobre los proyectos reales.
- Cada nivel tiene 4.260 píxeles virtuales de anchura, recorridos propios con desniveles, plataformas móviles, resortes, trampas, 30 coleccionables de moneda, un cofre y un punto de control.
- Tux es más veloz y GNU tiene ataques más fuertes. Corre con inercia, rueda contra enemigos, salta para rebotar y ajusta la altura del salto soltando el botón. Combos de tres golpes, embestidas en el aire limitadas por salto, anticipación de cámara y efectos de impacto.
- Juega en solitario alternando los protagonistas o en cooperativo local con dos jugadores; la cámara es compartida, con reanimación de compañeros, mochila y recursos comunes.
- Escenas a pantalla completa, mapa de las regiones, menú, pausa, inventario, pociones, ataque y armadura mejorables.
- Guardado automático al rescatar, abrir cofres y avanzar; punto de control, guardado manual y migración del sistema anterior. Un guardado antiguo que llegó a Kali continúa por las nuevas regiones y conserva la mochila.
- Banda sonora instrumental original: 19 composiciones independientes, de aproximadamente 52 segundos: 12 regiones, menú, jefe, jefe final, bonus, vagonetas, agua y persecución. Arreglos originales de estética de consola de 16 bits, con instrumentos muestreados, síncopas, percusión acústica, bajos y armonías variadas. Transiciones de 0,7 segundos entre pistas, volumen reducido durante pausa, mapa y mochila; opción de silenciarla. No incluye música de otros videojuegos.

## Estilo visual

Los 48 jefes poseen modelos prerenderizados propios, basados en seis familias de máquinas y criaturas con variaciones de color y ataques identificados por nombre. Los modelos originales de Tux, GNU, máquinas y dragón se crearon con geometría, materiales y luces en Blender. Los atlas 2D se prerenderizan fuera del juego con cámara ortográfica, y los escenarios procedimentales 3D se convierten en texturas con fondo transparente para capas de parallax. El resultado recuerda a la estética general de las plataformas de 16 bits con gráficos prerenderizados, sin reutilizar niveles, melodías, personajes, sprites ni texturas de otros videojuegos.

No hace falta Blender para jugar. Los atlas ya están en el repositorio; para regenerarlos instala Blender e ImageMagick y ejecuta `sh tools/render_art.sh` y `sh tools/render_world.sh` y `sh tools/render_bosses.sh`. La expansión añade otros 12 fondos, 12 materiales de suelo y 12 objetos decorativos específicos en atlas separados.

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

GL Compatibility, resolución interna 640×360 con escala a 960×540, modelos prerenderizados y audio comprimido. El motor no carga modelos 3D durante el juego. Pruebas headless y comprobación visual automatizada mediante OpenGL por software en CI; queda pendiente una partida manual completa y medir rendimiento y mandos con hardware real. Esta versión es un prototipo funcional: queda por mejorar las animaciones, la variedad de enemigos, el equilibrio de combate, la historia y la cantidad de decorados. No hay exportación ejecutable todavía.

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
| Kali | Basalto, dragón de los portales | Google Chrome |

El bestiario del menú presenta los habitantes y los dos proyectos de cada región. Los proyectos son nombres de referencia para la sátira del universo ficticio; no todos tienen las mismas licencias, modelos de negocio ni características reales. Un guardado v2 con un jefe ya derrotado conserva el progreso de esa región. Para enfrentar todas las nuevas batallas, empieza una partida nueva. No se usan logotipos oficiales. La banda sonora 0.6.1 reemplaza los temas de prototipo por composiciones independientes.

## Expansión 0.5.0 — Aventura de 16 bits

- Resolución interna 640×360 y ampliación a ventana 960×540; cámara con anticipación, seguimiento vertical, marcos de combate y HUD clásico.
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
| Chispa (AtDev) | 1 | Bola de fuego y destello horizontal con comprobación de colisión |
| Púa (AtDev) | 3 | Escudo temporal que mitiga el daño |
| Ferris (Rust) | 4 | Armadura pasiva y ataque de pinzas de área |
| Gopher (Go) | 6 | Ráfaga triple, velocidad y ataques rápidos |
| Brisa (AtDev) | 8 | Vuelo breve y proyectil arcano |
| Mora (AtDev) | 10 | Gancho hacia plataformas elevadas y proyectil alternativo |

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

## 0.7.0 — La segunda red

Al derrotar a Basalto, abre el final de la partida y selecciona **Continuar capítulo II**. No es necesario reiniciar: los guardados v6 de la campaña completa se reconocen. La derrota de Basalto permanece como el final del primer capítulo. Guix es el final verdadero de la segunda campaña.

| Región nueva | Nivel | Dos jefes ficticios identificados por proyecto |
|---|---|---|
| Manjaro | Bosque de las torres | Microsoft Azure · Amazon Web Services |
| EndeavourOS | Observatorio estelar | Starlink · SpaceX Starshield |
| Zorin OS | Ciudad de cristal | Adobe Premiere Pro · After Effects |
| Pop!_OS | Astillero orbital | NVIDIA GeForce NOW · NVIDIA CUDA |
| elementary OS | Palacio de los espejos | Figma · Sketch |
| MX Linux | Puertos de cobre | Steam · EA Play |
| Slackware | Desierto de relojes | SAP S/4HANA · Salesforce |
| Rocky Linux | Minas de basalto | VMware vSphere · Citrix Virtual Apps |
| AlmaLinux | Santuario de coral | Netflix · Disney+ |
| openMandriva | Islas del viento | Autodesk Maya · Cinema 4D |
| FreeBSD | Cavernas de obsidiana | Tencent WeChat · TikTok |
| Guix | Corazón de la red | Palantir Foundry · Meta AI |

En total hay 24 niveles principales, 48 jefes y 48 rutas de bonus interiores (dos por nivel), 72 habitantes y 14 protagonistas. Las 12 regiones adicionales tienen sus propios terrenos, decorados y modelos de jefes prerenderizados; se reutiliza el motor de batalla con tres nuevos patrones (órbita, fuego cruzado y rayo). Los temas de la 0.6.1 se conservan y se asignan por ambiente, no son 12 temas musicales nuevos.

- **Planeador:** actívalo con E/RB, mantén salto para subir o S/D-pad abajo para bajar y evita los obstáculos.
- **Corrientes de viento:** cruza las columnas y aprovecha el impulso vertical.
- **Puentes de sellos:** recoge tres marcas en las plataformas antes de 30 segundos; el puente físico se guarda.
- **Héroes secretos:** aparecen en la segunda página del equipo. Sus nombres y retratos se ocultan hasta conseguirlos. Se reclutan con 14, 16, 18, 20, 22 y 24 fragmentos. Cada uno tiene un poder diferente.
- **Supervivencia:** disponible después de Basalto; 12 jefes consecutivos tras el capítulo I y 24 tras el II. Conserva salud y pociones entre peleas, recupera 12 PV tras cada jefe, no permite comprar pociones durante el reto y guarda el mejor récord sin sobrescribir el progreso normal.
- **Nueva partida+:** disponible desde el final de cada capítulo, reinicia los niveles y las mejoras consumibles pero conserva los héroes y el récord de supervivencia. Los enemigos y jefes ganan 30% de PV por ciclo.
- **Mapa de dos capítulos:** no permite entrar a niveles futuros mediante práctica. Los niveles anteriores siguen disponibles sin afectar progreso.
- **Guardado v7:** compatible con versiones 1 a 6.
- **Regenerar recursos:** `sh tools/render_expansion.sh`. Los nuevos atlas WebP no requieren Blender para jugar.

Pruebas: `godot --headless --path . --script res://tests/expansion.gd`. Se verifican portales, reclutamiento de los seis héroes, sus habilidades, puentes y guardado, supervivencia, NG+ y migración de una partida de Kali completada. El contenido nuevo requiere una partida manual completa para ajustar la dificultad; las pruebas no sustituyen jugarlo.

## Mascotas y créditos

Abre **Créditos** en el menú principal. Hay 16 héroes disponibles. Chispa, un ave de penacho rojo, conserva el salto de llamas en la posición interna 2 (1 fragmento). Mora, una gorgoja escaladora, conserva el gancho flexible en la posición 7 (10 fragmentos). Las partidas existentes conservan el equipo y el progreso. Ambos diseños originales y sus poses se ofrecen bajo GPL-3.0. Para generar sus filas del atlas de aliados, usa `sh tools/render_allies.sh`.

Luma, ajolote de agallas turquesas (15 fragmentos), dispara dos chorros que ralentizan. Pipo, coatí de cola anillada (19), golpea en círculo y acelera. Sus diseños y las 16 poses de assets/sprites/locals.webp se ofrecen con la GPL-3.0 del proyecto. Fuente en tools/render_secrets.py. Para regenerarlas por separado, ejecuta desde la raíz en Bash:

```bash
NEW_ONLY=1 blender -b -t 4 -P tools/render_secrets.py
montage assets/sprites/frames/secret_{luma,pipo}_??.png -tile 8x2 -geometry +0+0 -background none -quality 90 assets/sprites/locals.webp
```

### Referencias de terceros

- [Gopher](https://go.dev/blog/gopher), de Renée French, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adaptación a modelo 3D y poses para el juego.
- [Ferris](https://rustacean.net/), de Karen Rustad Tölva, CC0. Interpretación tridimensional.
- Tux original de Larry Ewing, creado con GIMP. El juego utiliza geometría propia.
- [Tux](https://commons.wikimedia.org/wiki/File:Tux.png) permite uso y modificación con reconocimiento a Larry Ewing (lewing@isc.tamu.edu) y GIMP.
- GNU es un ñu modelado en Blender con bufanda y cuerpo completo. No se encontró una importación del [dibujo de Aurelio Heckert](https://commons.wikimedia.org/wiki/File:Heckert_GNU_white.svg), ofrecido con varias licencias libres. La licencia del dibujo no acredita por sí sola el origen del modelo.
- Archie, Nix y Vivi se generan con geometría local en render_secrets.py. No se identificó una ilustración externa incorporada. Esto no demuestra exclusividad sobre nombres ni marcas.

### Sustituciones y procedencia

Las nuevas mascotas y sus poses se ofrecen bajo GPL-3.0. Los créditos de terceros siguen aplicándose a sus respectivos diseños. La revisión abarca el reparto actual, sin certificar todas las marcas del juego ni versiones anteriores.

| Personaje anterior | Diseño actual | Fragmentos | Criterio |
|---|---|---:|---|
| Puffy | Púa, erizo | 3 | No se pudo confirmar un permiso general de adaptación en la [galería de OpenBSD](https://www.openbsd.org/artwork.html). |
| Konqi | Brisa, polilla | 8 | Hay [arte libre con atribución y compartir igual](https://commons.wikimedia.org/wiki/File:KDE_Mascot_Konqi_by_Tyson_Tan.png). No constaba la versión de referencia del modelo. |
| Penny | Nube, foca | 14 | Cambio preventivo para distinguirla del personaje de SuperTux. El modelo anterior reutilizaba el pingüino local. |
| Geeko | Hoja, insecto hoja | 18 | Se evita reproducir la [identidad gráfica de openSUSE](https://en.opensuse.org/OpenSUSE_Trademark_Guidelines). |
| Kali | Basalto, dragón de roca | 20 | Modelo jugable independiente. Se conserva el jefe mecánico original y el nombre de la región. Véase la [política de marcas](https://www.kali.org/docs/policy/trademark/). |
| Larry | Pepa, alpaca hilandera | Rescate | No se verificó una licencia del diseño. El cambio afecta al reparto de Gentoo. |

Todas las sustituciones son decisiones preventivas. No implican una prohibición general de usar los personajes anteriores. Los identificadores numéricos de guardado permanecen iguales.
