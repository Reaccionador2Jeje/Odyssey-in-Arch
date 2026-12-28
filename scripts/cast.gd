extends RefCounted
# Fictional allegories, not assertions about real projects or their creators.
# [project, epithet, archetype, color, combat pattern]
const BOSSES = [
	["Windows 11","Coloso de las ventanas","tower","409eea","walls"],
	["Microsoft 365","Recaudador de licencias","vault","e89143","tax"],
	["macOS","Centinela de la manzana","orb","c5d8e8","sweep"],
	["Adobe Creative Cloud","Tormenta de capas","prism","f15267","storm"],
	["Autodesk AutoCAD","Arquitecto de las barreras","tower","d96962","walls"],
	["Adobe Photoshop","Espejo de píxeles","prism","4cb5f9","mirror"],
	["Roblox","Titán de la ficha","vault","a4a7ae","tax"],
	["Unity Pro","Motor del laberinto","tower","9ea8b9","slam"],
	["Spotify Premium","DJ del silencio","orb","45d986","pulse"],
	["Discord Nitro","Guardián de los servidores","orb","8987ff","storm"],
	["ChatGPT","Núcleo conversador","hydra","48bda0","mirror"],
	["Microsoft Copilot","Piloto de las torres","prism","6199df","storm"],
	["Google Gemini","Gemelos prismáticos","prism","8d9dff","mirror"],
	["Midjourney","Nave de los sueños","orb","77cfdf","sweep"],
	["Oracle Database","Bóveda de silicio","vault","eb665b","tax"],
	["MATLAB","Matriz desatada","tower","f1a149","walls"],
	["Apple iOS","Muralla de cristal","vault","b4d9ee","slam"],
	["Google Play","Mercader del portal","prism","9bdf77","tax"],
	["Grok","Oráculo del vacío","hydra","b9c0d0","sweep"],
	["Claude","Bibliotecario de cobre","tower","db9b73","walls"],
	["Sora","Proyector de mundos","orb","95a7ed","mirror"],
	["Runway","Máquina de escenas","prism","dfad6d","pulse"],
	["Kali","Dragón de los portales","dragon","b36cdb","dragon"],
	["Google Chrome","Custodio de la fortaleza","hydra","d8b963","storm"]
]
# Region order matches Regions.REGIONS. First name is the local guide.
const ALLIES = [
	["Penny, pingüina exploradora","Nico, pescador","Lina, cartógrafa"],
	["Archie, guardián de Arch","Ari, escalador","Mica, herrera"],
	["Debra, cronista de Debian","Rosa, bibliotecaria","Ivo, impresor"],
	["Ubu, guía de Ubuntu","Sol, comerciante","Amara, jardinera"],
	["Minty, exploradora de Mint","Menta, botánica","Tilo, carpintero"],
	["Fedo, técnico de Fedora","Ada, investigadora","Rui, relojero"],
	["Geeko, camaleón de openSUSE","Susi, guardabosques","Luz, cultivadora"],
	["Larry, vaca de Gentoo","Genta, artesana","Bruno, fundidor"],
	["Alpi, guía de Alpine","Nora, alpinista","Biel, meteorólogo"],
	["Vivi, viajera de Void","Vera, maquinista","Teo, mecánico"],
	["Nix, archivista de NixOS","Nia, programadora","Oli, restaurador"],
	["Kira, vigía de Kali","Rami, explorador","Iris, guardiana"]
]
static func index(region:int,minor:bool=false)->int:
	return region*2+(1 if minor else 0)
static func boss(region:int,minor:bool=false)->Array:
	return BOSSES[index(region,minor)]
static func name_for(region:int,minor:bool=false)->String:
	var b=boss(region,minor)
	return b[0]+" — "+b[1]

const SIGNATURES=[
	"Ventanas encadenadas","Renovación de fichas","Barrido de cristal","Capas revueltas",
	"Planos cruzados","Píxeles espejo","Lluvia de fichas","Impacto del motor",
	"Pulso de audio","Tormenta de canales","Respuestas reflejadas","Enjambre asistido",
	"Proyección gemela","Oleaje de imágenes","Cobro de la bóveda","Matriz de barreras",
	"Cierre de cristal","Mercado de fichas","Órbita del vacío","Estantes sellados",
	"Doble proyección","Pulso de fotogramas","Aliento de Kali","Tormenta de pestañas"
]
