extends RefCounted
## n44 seen: shows a still frame by main's rules while the flag is on (seen_meter.gd). Without the
## second print main marks a hidden Rivet with an ink capsule: behind a prop (PropOcclusion),
## Kronk (KronkXray) and a building (CityOcclusion). The flag leaves those out; `rule(root, true)`
## draws them again for the pictures and numbers of the "off" arm.


static func rule(root: Node, main: bool) -> void:
	RivetSeen.forced = 0 if main else -1
	_walk(root, main)


static func _walk(node: Node, main: bool) -> void:
	if node is KronkBodyView and main and _xray(node) == null:
		KronkXray.attach(node as KronkBodyView)
	elif node is PropOcclusion:
		(node as PropOcclusion).queue_redraw()
	elif node is KronkXray:
		(node as KronkXray).visible = main
		(node as KronkXray).queue_redraw()
	elif node is CityOcclusion:
		var city: CityOcclusion = node
		city._scan()
		city.queue_redraw()
		city._ink.queue_redraw()
	for child: Node in node.get_children():
		_walk(child, main)


static func _xray(view: Node) -> KronkXray:
	for child: Node in view.get_children():
		if child is KronkXray:
			return child
	return null
