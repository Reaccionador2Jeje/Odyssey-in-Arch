extends RefCounted
# Original gameplay interpretations of community mascots.
# name, special, description, required fragments, speed, jump, melee, cooldown, tint
const DATA=[
	["Tux","Ráfaga polar","Proyectil de hielo que ralentiza al enemigo.",0,250,620,18,1.8,"9edbff"],
	["GNU","Embestida rúnica","Carga, ondas mágicas y rompe cajas pesadas.",0,210,600,27,2.5,"e1a878"],
	["Chispa","Salto de llamas","Destello hacia delante y bola de fuego.",1,245,610,21,2.7,"ff6655"],
	["Puffy","Escudo de espinas","Escudo temporal y contraataque cercano.",3,210,600,19,4.5,"f8d36b"],
	["Ferris","Pinza acorazada","Armadura pasiva; corte doble y fuerte.",4,205,590,29,2.2,"ed8551"],
	["Gopher","Ráfaga veloz","Gran velocidad y tres golpes a distancia.",6,310,620,16,1.6,"75cee8"],
	["Konqi","Vuelo arcano","Vuelo breve y magia de energía verde.",8,235,610,21,3.8,"a0e17b"],
	["Mora","Gancho flexible","Se engancha a plataformas elevadas.",10,260,625,20,2.2,"b1a7e7"],
	["Penny","Torbellino polar","Tres ráfagas heladas y salto reforzado.",14,280,640,20,2.3,"8edfff"],
	["Archie","Salto relámpago","Impulso veloz y descarga en abanico.",16,315,645,19,2.2,"f4a65d"],
	["Geeko","Camuflaje","Se vuelve inmune brevemente y contraataca.",18,260,610,22,3.5,"8de77b"],
	["Kali","Aliento del portal","Lluvia de fuego y vuelo temporal.",20,245,630,31,4.0,"c392ff"],
	["Nix","Reescritura","Onda de archivos que ralentiza a los enemigos.",22,235,630,23,2.8,"9ab6ff"],
	["Vivi","Sello de libertad","Protege, cura y lanza una onda de energía.",24,270,650,26,5.0,"f6c3ff"],
	["Luma","Marea fría","Dos chorros de agua ralentizan a los rivales.",15,265,625,19,2.4,"56e5de"],
	["Pipo","Cola de cobre","Golpe circular y un impulso de velocidad.",19,295,630,22,3.1,"ffa35e"]
]
static func unlocked(fragments:int)->Array[int]:
	var result:Array[int]=[]
	for i in range(DATA.size()):
		if fragments>=DATA[i][3]:result.append(i)
	return result
static func valid(id:int,fragments:int)->bool:
	return id>=0 and id<DATA.size() and fragments>=DATA[id][3]
static func title(id:int)->String:return DATA[clampi(id,0,DATA.size()-1)][0]
static func skill(id:int)->String:return DATA[clampi(id,0,DATA.size()-1)][1]
static func color(id:int)->Color:return Color(DATA[clampi(id,0,DATA.size()-1)][8])
