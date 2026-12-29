extends RefCounted

enum Style { BASE, LIGHT, HEAVY, VOICE }
const STYLES := ["Classico", "Agile", "Possente", "Canterino"]
const TRAITS := ["Passo regolare", "Recuperi prima, spingi meno", "Spingi di più, cammini più piano", "Canti prima, recuperi più lentamente"]
var data := ConfigFile.new()
var mill := 0
var port := 0
var style := Style.BASE
var path := ""
var writable := true

func load_from(file: String) -> void:
	path = file
	var err := data.load(file)
	writable = err in [OK,ERR_FILE_NOT_FOUND]
	mill = clampi(int(data.get_value("piazza","coccarda",0)),0,2)
	port = clampi(int(data.get_value("piazza","porto",0)),0,2)
	style = clampi(int(data.get_value("gallo","stile",0)),0,level())

func level() -> int:
	if port: return Style.VOICE
	if mill: return Style.HEAVY
	return Style.LIGHT if wins("CINCIA")>0 else Style.BASE

func wins(rival: String) -> int:
	return int(data.get_value(rival,"vinte",0))

func losses(rival: String) -> int:
	return int(data.get_value(rival,"perse",0))

func last(rival: String) -> int:
	return int(data.get_value(rival,"ultima",-1))

func record(rival: String, winner: int, harbor: bool, medal: int) -> void:
	data.set_value(rival,"ultima",winner)
	if winner==0:
		data.set_value(rival,"vinte",wins(rival)+1)
	else:
		data.set_value(rival,"perse",losses(rival)+1)
	if harbor:
		port = maxi(port,medal)
	else:
		mill = maxi(mill,medal)
	save()

func cycle() -> void:
	style = (style+1) % (level()+1)
	save()

func save() -> void:
	if path.is_empty(): return
	data.set_value("piazza","coccarda",mill)
	data.set_value("piazza","porto",port)
	data.set_value("gallo","stile",style)
	if not writable or data.save(path)!=OK:
		push_warning("Albo disponibile solo per questa sessione")
