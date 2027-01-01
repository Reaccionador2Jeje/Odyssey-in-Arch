extends RefCounted

const BASE_COUNT=12
const REGIONS = [
	{"name":"Antártida","subtitle":"El pueblo desaparecido","sky":"527b9b","ground":"a9d5e4","accent":"dff6ff","boss":"Windows 11","kind":"charge","intro":"Tux: ¡El pueblo entero ha desaparecido!\nGNU: Basalto dejó una grieta abierta. Rescatemos a los que quedan.","end":"GNU: Este fragmento abre el camino a Arch."},
	{"name":"Arch","subtitle":"Las montañas azules","sky":"244b83","ground":"5b769c","accent":"80c9f5","boss":"macOS","kind":"burst","intro":"Tux: Las montañas están llenas de barreras.\nGNU: Busca a los habitantes y el guardián del portal.","end":"Tux: ¡Otra región libre!"},
	{"name":"Debian","subtitle":"El reino antiguo","sky":"542e50","ground":"8d5266","accent":"ef9caa","boss":"Autodesk AutoCAD","kind":"shield","intro":"Una antigua biblioteca ha sido sellada. Sus guardianes esperan ser liberados.","end":"GNU: El conocimiento vuelve a circular."},
	{"name":"Ubuntu","subtitle":"La ciudad del sol","sky":"8f4931","ground":"bf8154","accent":"f6d78a","boss":"Roblox","kind":"burst","intro":"Los comerciantes han quedado atrapados en una red de puertas de pago.","end":"Tux: Nadie debería pagar para respirar."},
	{"name":"Mint","subtitle":"El bosque esmeralda","sky":"285554","ground":"57835b","accent":"c6e49c","boss":"Spotify Premium","kind":"charge","intro":"GNU: Escucho voces detrás de esas jaulas. ¡Vamos!","end":"El bosque recupera su tranquilidad."},
	{"name":"Fedora","subtitle":"El laboratorio","sky":"364b75","ground":"748ca8","accent":"91e0ff","boss":"ChatGPT","kind":"burst","intro":"Un experimento ha llenado el laboratorio de máquinas confundidas.","end":"GNU: Las herramientas deben ayudar, no encerrar."},
	{"name":"openSUSE","subtitle":"Los jardines de Hoja","sky":"3e6959","ground":"6c9571","accent":"c4e6ae","boss":"Google Gemini","kind":"storm","intro":"GNU: Un oráculo confunde a los habitantes.
Tux: Busquemos la verdad detrás de sus ilusiones.","end":"Los jardines recuperan su color."},
	{"name":"Gentoo","subtitle":"La fundición violeta","sky":"665078","ground":"9382af","accent":"e9c9ff","boss":"Oracle Database","kind":"shield","intro":"La antigua fundición trabaja sin descanso. Libera a los artesanos.","end":"Las herramientas vuelven a sus artesanos."},
	{"name":"Alpine","subtitle":"La cumbre silenciosa","sky":"496b86","ground":"8ea5b9","accent":"e3edf9","boss":"Apple iOS","kind":"charge","intro":"Tux: El viento nos guía hacia la cima.
GNU: Hay señales detrás del hielo.","end":"La nieve vuelve a caer en calma."},
	{"name":"Void","subtitle":"La estación del vacío","sky":"33494a","ground":"5c7a78","accent":"b3e3cd","boss":"Grok","kind":"storm","intro":"Los trenes de la estación se detuvieron. Encuentra el núcleo de control.","end":"Los trenes están de nuevo en marcha."},
	{"name":"NixOS","subtitle":"El archivo de los mundos","sky":"35558b","ground":"6986bb","accent":"b3d7fc","boss":"Sora","kind":"burst","intro":"GNU: Cada portal conserva una versión del mundo.
Tux: ¡Rescatemos la verdadera!","end":"Los archivos han sido restaurados."},
	{"name":"Kali","subtitle":"La fortaleza de los portales","sky":"382547","ground":"665774","accent":"d3a9ef","boss":"Basalto, dragón de los portales","kind":"dragon","intro":"Basalto: ¡Creí que podía controlar los portales!\nTux: Entonces ayúdanos a cerrarlos.","end":"Basalto: Me equivoqué. Devolvamos a todos a sus hogares."},
	{"name":"Manjaro","subtitle":"Bosque de las torres","sky":"294e3b","ground":"54866a","accent":"b5f3bb","boss":"Microsoft Azure","kind":"storm","intro":"Basalto: Los portales no se cerraron del todo. Una segunda red amenaza a los pueblos.\nTux: ¡Vamos a Manjaro!","end":"El sello de Manjaro se ha abierto.","biome":"forest","music":4},
	{"name":"EndeavourOS","subtitle":"Observatorio estelar","sky":"171f45","ground":"6f5088","accent":"dca8ff","boss":"Starlink","kind":"storm","intro":"GNU: Observatorio estelar. Ende necesita nuestra ayuda.\nTux: Libera a los tres habitantes y corta los dos sellos.","end":"El sello de EndeavourOS se ha abierto.","biome":"observatory","music":10},
	{"name":"Zorin OS","subtitle":"La ciudad de cristal","sky":"24506d","ground":"658fa8","accent":"a4e9ff","boss":"Adobe Premiere Pro","kind":"storm","intro":"GNU: La ciudad de cristal. Zora necesita nuestra ayuda.\nTux: Libera a los tres habitantes y corta los dos sellos.","end":"El sello de Zorin OS se ha abierto.","biome":"crystal","music":3},
	{"name":"Pop!_OS","subtitle":"El astillero orbital","sky":"472f51","ground":"b47a59","accent":"fbc58a","boss":"NVIDIA GeForce NOW","kind":"storm","intro":"GNU: El astillero orbital. Cosmo necesita nuestra ayuda.\nTux: Libera a los tres habitantes y corta los dos sellos.","end":"El sello de Pop!_OS se ha abierto.","biome":"orbital","music":9},
	{"name":"elementary OS","subtitle":"Palacio de los espejos","sky":"3f6482","ground":"98aab1","accent":"e9f3ff","boss":"Figma","kind":"storm","intro":"GNU: Palacio de los espejos. Ella necesita nuestra ayuda.\nTux: Libera a los tres habitantes y corta los dos sellos.","end":"El sello de elementary OS se ha abierto.","biome":"mirror","music":2},
	{"name":"MX Linux","subtitle":"Puertos de cobre","sky":"57493d","ground":"a6744f","accent":"f6c383","boss":"Steam","kind":"storm","intro":"GNU: Puertos de cobre. Max necesita nuestra ayuda.\nTux: Libera a los tres habitantes y corta los dos sellos.","end":"El sello de MX Linux se ha abierto.","biome":"port","music":7},
	{"name":"Slackware","subtitle":"Desierto de los relojes","sky":"946245","ground":"c29d66","accent":"ffe4a2","boss":"SAP S/4HANA","kind":"storm","intro":"GNU: Desierto de los relojes. Bob necesita nuestra ayuda.\nTux: Libera a los tres habitantes y corta los dos sellos.","end":"El sello de Slackware se ha abierto.","biome":"desert","music":3},
	{"name":"Rocky Linux","subtitle":"Las minas de basalto","sky":"333748","ground":"716d7c","accent":"e0b4a2","boss":"VMware vSphere","kind":"storm","intro":"GNU: Las minas de basalto. Rocky necesita nuestra ayuda.\nTux: Libera a los tres habitantes y corta los dos sellos.","end":"El sello de Rocky Linux se ha abierto.","biome":"mountain","music":1},
	{"name":"AlmaLinux","subtitle":"Santuario de coral","sky":"244b5d","ground":"438a88","accent":"a2f4d6","boss":"Netflix","kind":"storm","intro":"GNU: Santuario de coral. Alma necesita nuestra ayuda.\nTux: Libera a los tres habitantes y corta los dos sellos.","end":"El sello de AlmaLinux se ha abierto.","biome":"coral","music":8},
	{"name":"openMandriva","subtitle":"Las islas del viento","sky":"43586c","ground":"9a8065","accent":"ffc8ab","boss":"Autodesk Maya","kind":"storm","intro":"GNU: Las islas del viento. Mandi necesita nuestra ayuda.\nTux: Libera a los tres habitantes y corta los dos sellos.","end":"El sello de openMandriva se ha abierto.","biome":"islands","music":1},
	{"name":"FreeBSD","subtitle":"Cavernas de obsidiana","sky":"432d37","ground":"92604f","accent":"ff9c73","boss":"Tencent WeChat","kind":"storm","intro":"GNU: Cavernas de obsidiana. Bess necesita nuestra ayuda.\nTux: Libera a los tres habitantes y corta los dos sellos.","end":"El sello de FreeBSD se ha abierto.","biome":"obsidian","music":7},
	{"name":"Guix","subtitle":"El corazón de la red","sky":"302744","ground":"7c648d","accent":"e5d0ff","boss":"Palantir Foundry","kind":"dragon","intro":"Basalto: La raíz de la segunda red está aquí.\nGNU: Destruyamos sus dos sellos y devolvamos la libertad al archipiélago.","end":"Los portales se cierran para siempre. Los pueblos celebran juntos.","biome":"nexus","music":11}
]
# Platforms are authored per region, with jumps sized for both protagonists.
const ROUTES = [
	[[220,345,180],[460,275,145],[755,345,175],[985,265,160],[1270,345,155],[1510,300,165]],
	[[165,305,195],[420,225,185],[700,330,190],[975,245,170],[1270,310,195],[1540,255,135]],
	[[240,330,190],[495,250,145],[780,300,160],[1000,220,180],[1295,330,180],[1520,260,190]],
	[[155,350,220],[465,300,155],[745,335,200],[995,300,155],[1270,300,180],[1525,345,145]],
	[[220,320,175],[455,245,175],[745,315,145],[980,235,180],[1250,345,200],[1500,280,180]],
	[[185,300,190],[440,235,190],[760,310,175],[1010,230,145],[1275,315,165],[1535,245,160]],
	[[200,300,170],[455,220,155],[730,310,195],[1000,225,160],[1265,295,190],[1515,230,160]]
]
static func platforms(index: int) -> Array:
	var result = [Rect2(0,450,620,100),Rect2(690,450,530,100),Rect2(1280,450,780,100)]
	for spec in ROUTES[index % ROUTES.size()]:
		result.append(Rect2(spec[0],spec[1],spec[2],20))
	return result
