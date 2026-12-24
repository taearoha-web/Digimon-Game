class_name LayerRest
extends SubViewport
## A closed screen is not drawn.
##
## Every CanvasLayer is a pass of its own for the renderer, also when nothing on it shows: some
## fifty state changes, a fence and a vertex buffer of 256 KB that is taken for the pass, two
## to three of them (one a frame, while the last frames are still being drawn), never given
## back. The game has a layer for each of its screens and all but a few are closed.
## A closed one is handed to this viewport, which is never drawn, and comes back the moment
## something on it is shown, before that frame is drawn. The nodes stay where they are: input,
## layout, focus and scripts know nothing of it (a CanvasLayer's custom_viewport is only
## where its canvas is drawn).

func _init() -> void:
	name = "LayerRest"
	size = Vector2i(2, 2)
	disable_3d = true
	gui_disable_input = true
	render_target_update_mode = SubViewport.UPDATE_DISABLED


## Every screen that is a direct child of [param parent].
func watch_all(parent: Node) -> void:
	for n in parent.get_children():
		if n is CanvasLayer:
			watch(n)


func watch(layer: CanvasLayer) -> void:
	layer.visibility_changed.connect(_changed.bind(layer))
	layer.child_entered_tree.connect(_on_child.bind(layer))
	layer.child_exiting_tree.connect(func(_n: Node) -> void: _weigh.call_deferred(layer))
	layer.tree_exiting.connect(_leave.bind(layer))
	for n in layer.get_children():
		_follow(n, layer)
	_weigh.call_deferred(layer)


func _on_child(n: Node, layer: CanvasLayer) -> void:
	_follow(n, layer)
	_changed(layer)


func _follow(n: Node, layer: CanvasLayer) -> void:
	if n is CanvasItem and not n.visibility_changed.is_connected(_changed.bind(layer)):
		n.visibility_changed.connect(_changed.bind(layer))


## Shown: back at once. Closed: after everything else of this frame.
func _changed(layer: CanvasLayer) -> void:
	if draws(layer):
		_weigh(layer)
	else:
		_weigh.call_deferred(layer)


func _weigh(layer: CanvasLayer) -> void:
	if not is_instance_valid(layer) or not layer.is_inside_tree() or not is_inside_tree():
		return
	var place: Viewport = layer.get_tree().root if draws(layer) else self
	if layer.custom_viewport != place:
		layer.custom_viewport = place


## A layer unties itself from the viewport it is drawn in: that has to be the one it tied
## itself to when it came.
func _leave(layer: CanvasLayer) -> void:
	if resting(layer):
		layer.custom_viewport = layer.get_tree().root


func resting(layer: CanvasLayer) -> bool:
	return layer.custom_viewport == self


## Could anything on this layer be seen? A helper node that may hold something to draw counts.
static func draws(layer: CanvasLayer) -> bool:
	if not layer.visible:
		return false
	for n in layer.get_children():
		if n is CanvasItem:
			if (n as CanvasItem).visible:
				return true
		elif not (n is Window or n is Timer or n is AudioStreamPlayer) and _holds_canvas(n):
			return true
	return false


static func _holds_canvas(n: Node) -> bool:
	for child in n.get_children():
		if child is CanvasItem or (not child is Viewport and _holds_canvas(child)):
			return true
	return false
