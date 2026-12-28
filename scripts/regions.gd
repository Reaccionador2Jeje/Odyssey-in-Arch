extends RefCounted

const REGIONS = [
	{"name":"Antártida","subtitle":"El pueblo desaparecido","sky":"527b9b","ground":"a9d5e4","accent":"dff6ff","boss":"Guardián del hielo","kind":"charge","intro":"Tux: ¡El pueblo entero ha desaparecido!\nGNU: Kali dejó una grieta abierta. Rescatemos a los que quedan.","end":"GNU: Este fragmento abre el camino a Arch."},
	{"name":"Arch","subtitle":"Las montañas azules","sky":"244b83","ground":"5b769c","accent":"80c9f5","boss":"Rey de las ventanas","kind":"burst","intro":"Tux: Las montañas están llenas de barreras.\nGNU: Busca a los habitantes y el guardián del portal.","end":"Tux: ¡Otra región libre!"},
	{"name":"Debian","subtitle":"El reino antiguo","sky":"542e50","ground":"8d5266","accent":"ef9caa","boss":"Centinela DRM","kind":"shield","intro":"Una antigua biblioteca ha sido sellada. Sus guardianes esperan ser liberados.","end":"GNU: El conocimiento vuelve a circular."},
	{"name":"Ubuntu","subtitle":"La ciudad del sol","sky":"8f4931","ground":"bf8154","accent":"f6d78a","boss":"Mercader de créditos","kind":"burst","intro":"Los comerciantes han quedado atrapados en una red de puertas de pago.","end":"Tux: Nadie debería pagar para respirar."},
	{"name":"Mint","subtitle":"El bosque esmeralda","sky":"285554","ground":"57835b","accent":"c6e49c","boss":"Titán de las suscripciones","kind":"charge","intro":"GNU: Escucho voces detrás de esas jaulas. ¡Vamos!","end":"El bosque recupera su tranquilidad."},
	{"name":"Fedora","subtitle":"El laboratorio","sky":"364b75","ground":"748ca8","accent":"91e0ff","boss":"Hidra de tokens","kind":"burst","intro":"Un experimento ha llenado el laboratorio de máquinas confundidas.","end":"GNU: Las herramientas deben ayudar, no encerrar."},
	{"name":"openSUSE","subtitle":"Los jardines del camaleón","sky":"3e6959","ground":"6c9571","accent":"c4e6ae","boss":"Oráculo de las respuestas falsas","kind":"storm","intro":"GNU: Un oráculo confunde a los habitantes.
Tux: Busquemos la verdad detrás de sus ilusiones.","end":"Los jardines recuperan su color."},
	{"name":"Gentoo","subtitle":"La fundición violeta","sky":"665078","ground":"9382af","accent":"e9c9ff","boss":"El compilador cautivo","kind":"shield","intro":"La antigua fundición trabaja sin descanso. Libera a los artesanos.","end":"Las herramientas vuelven a sus artesanos."},
	{"name":"Alpine","subtitle":"La cumbre silenciosa","sky":"496b86","ground":"8ea5b9","accent":"e3edf9","boss":"Muralla de cristal","kind":"charge","intro":"Tux: El viento nos guía hacia la cima.
GNU: Hay señales detrás del hielo.","end":"La nieve vuelve a caer en calma."},
	{"name":"Void","subtitle":"La estación del vacío","sky":"33494a","ground":"5c7a78","accent":"b3e3cd","boss":"Supervisor de la caja negra","kind":"storm","intro":"Los trenes de la estación se detuvieron. Encuentra el núcleo de control.","end":"Los trenes están de nuevo en marcha."},
	{"name":"NixOS","subtitle":"El archivo de los mundos","sky":"35558b","ground":"6986bb","accent":"b3d7fc","boss":"El guardián de las copias","kind":"burst","intro":"GNU: Cada portal conserva una versión del mundo.
Tux: ¡Rescatemos la verdadera!","end":"Los archivos han sido restaurados."},
	{"name":"Kali","subtitle":"La fortaleza de los portales","sky":"382547","ground":"665774","accent":"d3a9ef","boss":"Kali, dragón de los portales","kind":"dragon","intro":"Kali: ¡Creí que podía controlar los portales!\nTux: Entonces ayúdanos a cerrarlos.","end":"Kali: Me equivoqué. Devolvamos a todos a sus hogares."}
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
