extends AnimatableBody3D
## Yo'ldagi boshqa mashina: o'z yo'lagida yuradi, oldida to'siq bo'lsa to'xtaydi.

const EXTENT := 145.0
var dir := Vector3.FORWARD
var cruise := 10.0
var speed := 0.0

func _ready() -> void:
    add_to_group("vehicles")
    sync_to_physics = true

func _physics_process(delta: float) -> void:
    var right := dir.cross(Vector3.UP)
    var must_stop := false
    for o in get_tree().get_nodes_in_group("vehicles"):
        if o == self:
            continue
        var rel: Vector3 = (o as Node3D).global_position - global_position
        rel.y = 0.0
        var ahead := rel.dot(dir)
        if ahead <= 0.0 or ahead > 13.0:
            continue
        var lat := absf(rel.dot(right))
        if lat < 2.4 and ahead < 11.0:
            must_stop = true        # oldimizdagi mashina
        elif lat < 5.0 and o.get_instance_id() < get_instance_id():
            must_stop = true        # chorrahada yo'l berish
    speed = move_toward(speed, 0.0 if must_stop else cruise, (14.0 if must_stop else 4.0) * delta)
    var p := global_position + dir * speed * delta
    if p.x > EXTENT: p.x -= EXTENT * 2.0
    elif p.x < -EXTENT: p.x += EXTENT * 2.0
    if p.z > EXTENT: p.z -= EXTENT * 2.0
    elif p.z < -EXTENT: p.z += EXTENT * 2.0
    global_position = p
