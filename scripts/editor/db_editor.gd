extends Control
## Base de los editores. Los campos salen de las @export del recurso.

const RAIZ := "res://data/resources/pokemon/"
const ESCENA := "res://scenes/editor/editor_%s.tscn"
const FONDO := Color("14161b")
const PANEL := Color("1e2129")
const CAMPO := Color("2a2e39")
const TAMANO := Vector2i(1280, 720) ## tamaño de la ventana del editor
const ESCALA := 1.0 ## súbelo (1.25, 1.5) si lo ves pequeño

var IDs: Dictionary
var Tipo: Script
var Carpeta := ""
var Prefijo := ""
var CampoID := "id"
var CampoNombre := ""
var Acento := Color("8b7cf6")
var Secciones: Dictionary = {} ## título -> [campos]. Lo demás va por @export_group

var _Entradas: Array = [] ## [valor, nombre del enum]
var _ID := -1
var _Dato: Resource
var _Pila: Array = [] ## subrecursos abiertos
var _Sucio := false
var _Seccion := ""

var _Buscar: LineEdit
var _Lista: ItemList
var _Pestanas: TabBar
var _Columnas := 3
var _Titulo: Label
var _Scroll: ScrollContainer
var _Filas: VBoxContainer
var _Estado: Label
var _Volver: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_Ventana()
	theme = _Tema()
	var marca := RegEx.create_from_string("^(NUM_|MOVES_COUNT|ITEMS_COUNT|ABILITIES_COUNT|SPECIES_CUSTOM_)")
	var vistos := {}
	for n: String in IDs:
		var v: int = IDs[n]
		if v != 0 and not vistos.has(v) and not marca.search(n):
			vistos[v] = true
			_Entradas.append([v, n])
	_Construir()
	_Listar("")

## Solo afecta a la ejecución de esta escena, no a project.godot.
func _Ventana() -> void:
	var w := get_window()
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	w.content_scale_size = Vector2i.ZERO
	w.content_scale_factor = ESCALA
	if Engine.is_embedded_in_editor():
		return
	var area := DisplayServer.screen_get_usable_rect(w.current_screen)
	var tam := TAMANO.min(area.size - Vector2i(40, 60))
	if w.size != tam and w.mode == Window.MODE_WINDOWED:
		w.size = tam
		w.position = area.position + (area.size - tam) / 2

func _Construir() -> void:
	var fondo := ColorRect.new()
	fondo.color = FONDO
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var raiz := VBoxContainer.new()
	add_child(raiz)
	raiz.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 10)
	raiz.add_theme_constant_override("separation", 8)

	var barra := HBoxContainer.new()
	raiz.add_child(barra)
	for par in [["especies", "Especies"], ["movimientos", "Movimientos"], ["habilidades", "Habilidades"], ["objetos", "Objetos"]]:
		var b := _Boton(barra, par[1], _CambiarEscena.bind(par[0]))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		if par[0] == Carpeta_escena():
			b.add_theme_stylebox_override("normal", _Caja(Acento.darkened(0.35)))

	var cuerpo := HBoxContainer.new()
	cuerpo.size_flags_vertical = SIZE_EXPAND_FILL
	cuerpo.add_theme_constant_override("separation", 10)
	raiz.add_child(cuerpo)
	var izq := VBoxContainer.new()
	izq.custom_minimum_size.x = 240
	cuerpo.add_child(izq)
	_Buscar = LineEdit.new()
	_Buscar.placeholder_text = "Buscar o nº..."
	_Buscar.text_changed.connect(_Listar)
	izq.add_child(_Buscar)
	_Lista = ItemList.new()
	_Lista.size_flags_vertical = SIZE_EXPAND_FILL
	_Lista.item_selected.connect(func(i: int): _Confirmar(_Abrir.bind(_Lista.get_item_metadata(i))))
	izq.add_child(_Lista)

	var der := VBoxContainer.new()
	der.size_flags_horizontal = SIZE_EXPAND_FILL
	cuerpo.add_child(der)
	var cab := HBoxContainer.new()
	der.add_child(cab)
	_Volver = _Boton(cab, "‹", func():
		_Pila.pop_back()
		_Dibujar())
	_Volver.visible = false
	_Titulo = Label.new()
	_Titulo.text = "Elige una entrada"
	_Titulo.clip_text = true
	_Titulo.size_flags_horizontal = SIZE_EXPAND_FILL
	_Titulo.add_theme_color_override("font_color", Acento)
	cab.add_child(_Titulo)
	_Pestanas = TabBar.new()
	_Pestanas.tab_clicked.connect(func(i: int):
		_Seccion = _Pestanas.get_tab_title(i)
		_Scroll.scroll_vertical = 0
		_Dibujar())
	der.add_child(_Pestanas)
	_Scroll = ScrollContainer.new()
	_Scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_Scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	der.add_child(_Scroll)
	_Filas = VBoxContainer.new()
	_Filas.size_flags_horizontal = SIZE_EXPAND_FILL
	_Filas.add_theme_constant_override("separation", 8)
	_Scroll.add_child(_Filas)
	_Scroll.resized.connect(func():
		if _Dato and _CalcularColumnas() != _Columnas:
			_Dibujar.call_deferred())

	var pie := HBoxContainer.new()
	raiz.add_child(pie)
	_Estado = Label.new()
	_Estado.clip_text = true
	_Estado.size_flags_horizontal = SIZE_EXPAND_FILL
	pie.add_child(_Estado)
	_Boton(pie, "Copiar de…", func():
		if _Dato:
			_Elegir(_Entradas, _Copiar))
	_Boton(pie, "Revertir", func():
		if _Dato:
			_Confirmar(_Abrir.bind(_ID)))
	_Boton(pie, "Guardar", _Guardar).add_theme_stylebox_override("normal", _Caja(Acento.darkened(0.35)))

func Carpeta_escena() -> String:
	return {"species": "especies", "moves": "movimientos", "abilities": "habilidades", "items": "objetos"}[Carpeta]

# --- Datos ---

func _Ruta(id: int) -> String:
	for e in _Entradas:
		if e[0] == id:
			return RAIZ + "%s/%s.tres" % [Carpeta, e[1].trim_prefix(Prefijo).to_lower()]
	return ""

func _Listar(filtro: String) -> void:
	_Lista.clear()
	var f := filtro.strip_edges().to_upper().replace(" ", "_")
	for e in _Entradas:
		var corto: String = e[1].trim_prefix(Prefijo)
		if f.is_empty() or f in corto or f == str(e[0]):
			var hay := FileAccess.file_exists(_Ruta(e[0]))
			var i := _Lista.add_item("%s %s" % ["●" if hay else "○", corto.capitalize()])
			_Lista.set_item_metadata(i, e[0])
			if e[0] == _ID:
				_Lista.select(i)

func _Cargar(id: int) -> Resource:
	var ruta := _Ruta(id)
	if not FileAccess.file_exists(ruta):
		return null
	return ResourceLoader.load(ruta, "", ResourceLoader.CACHE_MODE_IGNORE_DEEP)

func _Abrir(id: int) -> void:
	var existe := FileAccess.file_exists(_Ruta(id))
	var dato := _Cargar(id)
	if existe and dato == null:
		_Estado.text = "Error al cargar; no se toca el archivo"
		return
	_ID = id
	_Dato = dato if dato else Tipo.new()
	_Dato.set(CampoID, id)
	_Pila.clear()
	_Sucio = false
	_Estado.text = "Cargado" if existe else "Nuevo (sin guardar)"
	_Dibujar()

func _Copiar(id: int) -> void:
	var otro := _Cargar(id)
	if otro == null:
		_Estado.text = "Esa entrada no tiene .tres"
		return
	otro.set(CampoID, _ID)
	_Dato = otro
	_Pila.clear()
	_Marcar()
	_Dibujar()

func _Guardar() -> void:
	if _Dato == null:
		return
	get_viewport().gui_release_focus() # aplica lo escrito en los SpinBox
	DirAccess.make_dir_recursive_absolute(RAIZ + Carpeta)
	var error := ResourceSaver.save(_Dato, _Ruta(_ID))
	_Sucio = error != OK
	_Estado.text = "Guardado ✓" if error == OK else "Error: " + error_string(error)
	_Listar(_Buscar.text)

func _Marcar() -> void:
	_Sucio = true
	_Estado.text = "● Sin guardar"

func _Confirmar(accion: Callable) -> void:
	if not _Sucio:
		accion.call()
		return
	var d := ConfirmationDialog.new()
	d.dialog_text = "Hay cambios sin guardar. ¿Descartarlos?"
	d.confirmed.connect(func():
		_Sucio = false
		accion.call())
	d.visibility_changed.connect(func():
		if not d.visible:
			d.queue_free())
	add_child(d)
	d.popup_centered()

func _CambiarEscena(nombre: String) -> void:
	_Confirmar(func(): get_tree().change_scene_to_file(ESCENA % nombre))

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and e.is_command_or_control_pressed() and e.keycode == KEY_S:
		_Guardar()

# --- Formulario ---

func _Dibujar() -> void:
	var obj: Resource = _Pila.back() if _Pila else _Dato
	var pos := _Scroll.scroll_vertical
	for h in _Filas.get_children():
		_Filas.remove_child(h)
		h.queue_free()
	_Volver.visible = not _Pila.is_empty()
	var nombre: String = str(_Dato.get(CampoNombre))
	_Titulo.text = "#%d %s" % [_ID, nombre] if _Pila.is_empty() else obj.get_script().get_global_name()

	var grupos := {}
	var grupo := "General"
	for p in obj.get_property_list():
		if p.usage & PROPERTY_USAGE_GROUP:
			grupo = p.name
		elif p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and p.usage & PROPERTY_USAGE_EDITOR:
			var destino := grupo
			if _Pila.is_empty():
				for s in Secciones:
					if p.name in Secciones[s]:
						destino = s
			grupos.get_or_add(destino, []).append(p)

	_Pestanas.clear_tabs()
	for g in grupos:
		_Pestanas.add_tab(g)
	if not grupos.has(_Seccion):
		_Seccion = grupos.keys()[0]
	_Pestanas.current_tab = grupos.keys().find(_Seccion)

	_Columnas = _CalcularColumnas()
	var rejilla := _Rejilla(_Filas, _Columnas)
	for p in grupos[_Seccion]:
		if p.name == CampoID and _Pila.is_empty():
			continue
		var valor = obj.get(p.name)
		var poner := func(v):
			obj.set(p.name, v)
			_Marcar()
		# listas largas, textos y banderas ocupan todo el ancho
		var fijo: bool = p.name in ["types", "eggGroups", "abilities"]
		var ancho: bool = not fijo and (valor is Array or valor is Dictionary or p.hint in [PROPERTY_HINT_MULTILINE_TEXT, PROPERTY_HINT_FLAGS])
		var caja := _Tarjeta(_Filas if ancho else rejilla)
		if p.type != TYPE_BOOL:
			var etiqueta := Label.new()
			etiqueta.text = p.name.capitalize()
			etiqueta.tooltip_text = p.name
			etiqueta.mouse_filter = MOUSE_FILTER_PASS
			etiqueta.clip_text = true
			etiqueta.add_theme_color_override("font_color", Acento)
			caja.add_child(etiqueta)
		if valor is Array:
			_Arreglo(_Rejilla(caja, 1 if fijo else _Columnas), caja, valor, p.hint_string, fijo)
		elif valor is Dictionary:
			_Diccionario(caja, valor, p.hint_string)
		elif p.hint == PROPERTY_HINT_MULTILINE_TEXT:
			var t := TextEdit.new()
			t.text = valor
			t.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
			t.custom_minimum_size.y = 110
			t.text_changed.connect(func(): poner.call(t.text))
			caja.add_child(t)
		else:
			_Campo(caja, p.type, p.hint, p.hint_string, valor, poner)
			if p.type == TYPE_BOOL:
				caja.get_child(0).text = p.name.capitalize()
	if rejilla.get_child_count() == 0:
		rejilla.hide()
	_Scroll.set_deferred("scroll_vertical", pos)

func _CalcularColumnas() -> int:
	return clampi(int(_Scroll.size.x / 290), 1, 4)

func _Rejilla(padre: Control, columnas: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = columnas
	g.size_flags_horizontal = SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	padre.add_child(g)
	return g

func _Tarjeta(padre: Control) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _Caja(PANEL))
	padre.add_child(panel)
	var caja := VBoxContainer.new()
	panel.add_child(caja)
	return caja

## Crea el control adecuado para un valor simple.
func _Campo(padre: Control, tipo: int, hint: int, texto: String, valor: Variant, poner: Callable) -> void:
	var c: Control
	if hint == PROPERTY_HINT_ENUM:
		var ops := _Opciones(texto)
		var b := Button.new()
		b.text = str(valor)
		for o in ops:
			if o[0] == valor:
				b.text = o[1]
		b.clip_text = true
		b.pressed.connect(func(): _Elegir(ops, func(v: int):
			poner.call(v)
			b.text = ops.filter(func(o): return o[0] == v)[0][1]))
		c = b
	elif hint == PROPERTY_HINT_FLAGS:
		c = HFlowContainer.new()
		var actual := [valor] # caja para acumular varios cambios
		var nombres := texto.split(",")
		for i in nombres.size():
			var chk := CheckBox.new()
			chk.text = nombres[i]
			chk.button_pressed = valor & (1 << i)
			chk.toggled.connect(func(si: bool):
				actual[0] = actual[0] | (1 << i) if si else actual[0] & ~(1 << i)
				poner.call(actual[0]))
			c.add_child(chk)
	elif tipo == TYPE_BOOL:
		var chk := CheckButton.new()
		chk.button_pressed = valor
		chk.toggled.connect(poner)
		c = chk
	elif tipo == TYPE_INT or tipo == TYPE_FLOAT:
		c = _Numero(tipo, hint, texto, valor, poner)
	elif tipo == TYPE_VECTOR2I:
		c = HBoxContainer.new()
		var vec := [valor]
		for eje in 2:
			var s := _Numero(TYPE_INT, 0, "", valor[eje], func(n):
				var v: Vector2i = vec[0]
				v[eje] = n
				vec[0] = v
				poner.call(v))
			c.add_child(s)
	elif tipo == TYPE_OBJECT:
		c = _Archivo(texto, valor, poner)
	else: # String y PackedInt32Array ("1, 2, 3")
		var l := LineEdit.new()
		var lista := tipo == TYPE_PACKED_INT32_ARRAY
		l.text = ", ".join(Array(valor).map(func(n): return str(n))) if lista else str(valor)
		l.text_changed.connect(func(t: String):
			if lista:
				poner.call(PackedInt32Array(Array(t.split(",", false)).map(func(n): return n.to_int())))
			else:
				poner.call(t))
		c = l
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	padre.add_child(c)

func _Numero(tipo: int, hint: int, texto: String, valor: Variant, poner: Callable) -> SpinBox:
	var s := SpinBox.new()
	s.step = 1.0 if tipo == TYPE_INT else 0.01
	s.min_value = -1000000
	s.max_value = 10000000
	if hint == PROPERTY_HINT_RANGE:
		var r := texto.split(",")
		s.min_value = r[0].to_float()
		s.max_value = r[1].to_float()
	elif "suffix:" in texto:
		s.suffix = texto.get_slice("suffix:", 1)
	s.value = valor
	s.value_changed.connect(func(v: float): poner.call(int(v) if tipo == TYPE_INT else v))
	return s

func _Archivo(clase: String, valor: Resource, poner: Callable) -> HBoxContainer:
	var caja := HBoxContainer.new()
	var vista := TextureRect.new()
	vista.custom_minimum_size = Vector2(72, 72)
	vista.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vista.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vista.texture = valor as Texture2D
	vista.visible = clase == "Texture2D"
	caja.add_child(vista)
	var b := _Boton(caja, valor.resource_path.get_file() if valor else "Elegir…", Callable())
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.clip_text = true
	var asignar := func(r: Resource):
		poner.call(r)
		b.text = r.resource_path.get_file() if r else "Elegir…"
		vista.texture = r as Texture2D
	b.pressed.connect(func():
		var d := FileDialog.new()
		d.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		d.access = FileDialog.ACCESS_RESOURCES
		d.filters = [{"Texture2D": "*.png,*.webp,*.tres", "AudioStream": "*.ogg,*.wav,*.mp3", "GDScript": "*.gd"}.get(clase, "*.tres")]
		d.file_selected.connect(func(ruta: String): asignar.call(load(ruta)))
		d.visibility_changed.connect(func():
			if not d.visible:
				d.queue_free())
		add_child(d)
		d.popup_centered(Vector2i(760, 500)))
	_Boton(caja, "✕", func(): asignar.call(null))
	return caja

func _Arreglo(lista: Container, pie: Container, arr: Array, texto: String, fijo: bool) -> void:
	var cab := texto.get_slice(":", 0)
	var resto := texto.substr(cab.length() + 1)
	var tipo := cab.get_slice("/", 0).to_int()
	var hint := cab.get_slice("/", 1).to_int() if "/" in cab else 0
	var clase: Script = arr.get_typed_script()
	for i in arr.size():
		var fila := HBoxContainer.new()
		fila.size_flags_horizontal = SIZE_EXPAND_FILL
		lista.add_child(fila)
		if clase:
			var item: Resource = arr[i]
			var b := _Boton(fila, _Resumen(item), func():
				_Pila.append(item)
				_Seccion = ""
				_Dibujar())
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			b.clip_text = true
			b.disabled = item == null
		else:
			_Campo(fila, tipo, hint, resto, arr[i], func(v):
				arr[i] = v
				_Marcar())
		if not fijo:
			_Boton(fila, "✕", func():
				arr.remove_at(i)
				_Marcar()
				_Dibujar.call_deferred())
	if not fijo:
		_Boton(pie, "+ Añadir", func():
			arr.append(clase.new() if clase else 0)
			_Marcar()
			_Dibujar.call_deferred())

## Texto corto de un subrecurso: sus primeros dos valores.
func _Resumen(r: Resource) -> String:
	if r == null:
		return "(vacío)"
	var partes: Array[String] = []
	for p in r.get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and partes.size() < 2:
			var t := str(r.get(p.name))
			if p.hint == PROPERTY_HINT_ENUM:
				for o in _Opciones(p.hint_string):
					if o[0] == r.get(p.name):
						t = o[1]
			partes.append(t)
	return " · ".join(partes) + "  ›"

func _Diccionario(padre: Container, dic: Dictionary, texto: String) -> void:
	var ops := _Opciones(texto.get_slice(";", 0).substr(texto.find(":") + 1))
	for clave in dic.keys():
		var fila := HBoxContainer.new()
		padre.add_child(fila)
		var b := _Boton(fila, str(clave), Callable())
		for o in ops:
			if o[0] == clave:
				b.text = o[1]
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.clip_text = true
		b.pressed.connect(func(): _Elegir(ops, func(nueva: int):
			if not dic.has(nueva):
				dic[nueva] = dic[clave]
				dic.erase(clave)
				_Marcar()
				_Dibujar()))
		fila.add_child(_Numero(TYPE_INT, 0, "", dic[clave], func(v):
			dic[clave] = v
			_Marcar()))
		_Boton(fila, "✕", func():
			dic.erase(clave)
			_Marcar()
			_Dibujar.call_deferred())
	_Boton(padre, "+ Añadir condición", func():
		for o in ops:
			if not dic.has(o[0]):
				dic[o[0]] = 0
				_Marcar()
				_Dibujar.call_deferred()
				return)

# --- Utilidades ---

## "Nombre:0,Otro:1" -> [[0, "Nombre"], [1, "Otro"]], sin alias ni contadores.
func _Opciones(texto: String) -> Array:
	var salida := []
	var vistos := {}
	var sig := 0
	for parte in texto.split(","):
		var n := parte.get_slice(":", 0)
		var v := parte.get_slice(":", 1).to_int() if ":" in parte else sig
		sig = v + 1
		var m := n.to_upper().replace(" ", "_")
		if vistos.has(v) or m.begins_with("NUM_") or "S_COUNT" in m or m.begins_with("SPECIES_CUSTOM"):
			continue
		vistos[v] = true
		for pre in ["Species ", "Move ", "Item ", "Ability ", "Type ", "Obj "]:
			n = n.trim_prefix(pre)
		salida.append([v, n])
	return salida

## Selector con buscador para enums largos.
func _Elegir(ops: Array, al_elegir: Callable) -> void:
	var pop := PopupPanel.new()
	var caja := VBoxContainer.new()
	pop.add_child(caja)
	var buscar := LineEdit.new()
	buscar.placeholder_text = "Buscar..."
	caja.add_child(buscar)
	var lista := ItemList.new()
	lista.size_flags_vertical = SIZE_EXPAND_FILL
	caja.add_child(lista)
	var llenar := func(f: String):
		lista.clear()
		for o in ops:
			var n: String = str(o[1]).trim_prefix(Prefijo).capitalize()
			if f.is_empty() or f.to_lower() in n.to_lower():
				lista.set_item_metadata(lista.add_item(n), o[0])
	var usar := func(i: int):
		al_elegir.call(lista.get_item_metadata(i))
		pop.hide()
	llenar.call("")
	buscar.text_changed.connect(llenar)
	buscar.text_submitted.connect(func(_t):
		if lista.item_count > 0:
			usar.call(0))
	lista.item_clicked.connect(func(i, _p, _b): usar.call(i))
	lista.item_activated.connect(usar)
	pop.popup_hide.connect(pop.queue_free)
	add_child(pop)
	pop.popup_centered(Vector2i(360, 500))
	buscar.grab_focus()

func _Boton(padre: Control, texto: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	if accion.is_valid():
		b.pressed.connect(accion)
	padre.add_child(b)
	return b

func _Caja(color: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(6)
	s.set_content_margin_all(7)
	s.content_margin_left = 10
	s.content_margin_right = 10
	return s

func _Tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 14
	for clase in ["Button", "OptionButton"]:
		t.set_stylebox("normal", clase, _Caja(CAMPO))
		t.set_stylebox("hover", clase, _Caja(CAMPO.lightened(0.12)))
		t.set_stylebox("pressed", clase, _Caja(Acento.darkened(0.4)))
		t.set_stylebox("focus", clase, StyleBoxEmpty.new())
	for clase in ["LineEdit", "TextEdit"]:
		t.set_stylebox("normal", clase, _Caja(CAMPO))
	t.set_stylebox("panel", "ItemList", _Caja(PANEL))
	t.set_stylebox("panel", "PopupPanel", _Caja(PANEL))
	t.set_stylebox("selected", "ItemList", _Caja(Acento.darkened(0.4)))
	t.set_stylebox("selected_focus", "ItemList", _Caja(Acento.darkened(0.3)))
	t.set_color("font_color", "Label", Color("c9ccd6"))
	return t
