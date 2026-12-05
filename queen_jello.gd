extends CharacterBody2D

signal boss_defeated
signal phase_changed(phase_name: String)
signal player_hit(damage: int)
signal health_changed(current: int, maximum: int)
signal impact(strength: float)

enum Phase { IDLE_RED, CHASE_ORANGE, JUMP_CYAN, DEFLECT_GREEN, VULNERABLE_PURPLE, STUCK }
enum AttackState { NONE, WINDUP, LUNGE, RECOVER }

@export_group("Targeting")
@export var targetPlayer: Node2D

@export_group("Spawn")
## Optional custom wake-up area. If empty, the script looks for a node named SpawnTrigger /
## SpawnZone / TriggerZone / Zone, and otherwise uses an invisible zone at the queen's own spot.
@export var spawnTrigger: Area2D
@export var dropHeight: float = 1000.0
@export var dropGravity: float = 2600.0

@export_group("Stomp")
@export var stompDamage: int = 30
@export var stompBounce: float = 650.0
@export var stompCooldown: float = 0.4

@export_group("Crown")
@export var crown: Node2D

@export_group("Movement")
@export var walkSpeed: float = 180.0
@export var chaseSpeed: float = 380.0
@export var hopSpeed: float = 350.0
@export var hopHeight: float = 650.0
@export var hopCount: int = 2
@export var gravity: float = 1500.0
@export var maxFallSpeed: float = 1800.0
@export var stopDistance: float = 90.0

@export_group("Attacking")
@export var attackCooldown: float = 1.2
@export var orangeCooldownScale: float = 0.6
@export var lungeSpeed: float = 760.0
@export var lungeRange: float = 420.0
@export var windupTime: float = 0.25
@export var lungeDuration: float = 0.4
@export var recoverTime: float = 0.45
@export var lungeDamage: int = 20
@export var leadTime: float = 0.25
@export var knockback: float = 350.0
@export var pushDistance: float = 200.0
@export var pushTime: float = 0.2
@export var slamRadius: float = 170.0
@export var slamDamage: int = 20
@export var redAttacks: bool = true

@export_group("Anti Stuck")
@export var unstickTime: float = 0.6
@export var obstacleJump: float = 700.0
@export var climbTriggerHeight: float = 120.0
@export var airStuckTime: float = 2.5
@export var stuckReleaseTime: float = 5.0

@export_group("Phase Times")
@export var redTime: float = 4.0
@export var orangeTime: float = 7.0
@export var greenTime: float = 2.0
@export var purpleTime: float = 3.0

@export_group("Combat")
@export var maxHealth: int = 300
@export var normalDamage: int = 15
@export var deflectDamage: int = 30
@export var contactInterval: float = 0.8
@export var deathTime: float = 1.2

@export_group("Damage Look")
## How much the body greys and darkens at 0 health (0 = not at all).
@export_range(0.0, 1.0) var damageDarken: float = 0.6
## Crack line width as a fraction of sprite width.
@export var crackWidth: float = 0.012
## Pixels of shake right after taking a hit.
@export var hurtShakeAmount: float = 6.0

@export_group("Jelly")
@export var springStiffness: float = 300.0
@export var springDamping: float = 10.0
@export var idleBreath: float = 0.025
@export var walkBob: float = 0.07
@export var leanAmount: float = 0.0006
@export var wobbleBase: float = 0.006
@export var wobbleHit: float = 0.022
@export_range(0.0, 1.0) var translucency: float = 0.92
@export_range(0.0, 1.0) var rimStrength: float = 0.1
@export var footOffset: float = 0.0

@export_group("Color Transition")
@export var fadeTime: float = 0.7
@export var transitionOrigin: Vector2 = Vector2(0.5, 0.9)

@export_group("Face")
@export var faceEnabled: bool = true
@export var faceOffset: Vector2 = Vector2(0.0, -0.05)
@export_range(0.1, 1.0) var faceWidth: float = 0.45
@export var faceSpeed: float = 9.0
@export var blinkMin: float = 2.0
@export var blinkMax: float = 5.0
@export var lookRange: float = 300.0
@export var mouthThickness: float = 2.0
@export_range(0.0, 1.0) var inkDarken: float = 0.7
@export var faceInkWidth: float = 1.0
@export var faceBoilFps: float = 8.0
@export var faceWobble: float = 1.2
@export var faceSketchy: bool = true

@export_group("Textures")
@export var textureFolder: String = "res://image assets/"
@export var texRed: Texture2D
@export var texOrange: Texture2D
@export var texCyan: Texture2D
@export var texGreen: Texture2D
@export var texPurple: Texture2D

const PHASE_COLORS := {
	Phase.IDLE_RED: Color(0.85, 0.28, 0.3),
	Phase.CHASE_ORANGE: Color(0.95, 0.58, 0.22),
	Phase.JUMP_CYAN: Color(0.3, 0.75, 0.85),
	Phase.DEFLECT_GREEN: Color(0.42, 0.8, 0.45),
	Phase.VULNERABLE_PURPLE: Color(0.62, 0.42, 0.85),
	Phase.STUCK: Color(0.85, 0.28, 0.3),
}

const PHASE_FILES := {
	Phase.IDLE_RED: "qred.png",
	Phase.CHASE_ORANGE: "qorange.png",
	Phase.JUMP_CYAN: "qcyan.png",
	Phase.DEFLECT_GREEN: "qgreen.png",
	Phase.VULNERABLE_PURPLE: "qpurple.png",
	Phase.STUCK: "qred.png",
}

const FACE_DEFAULT := {
	"eyeSpacing": 0.26,
	"eyeRadius": 0.07,
	"eyeOpen": 1.0,
	"eyeHeight": 1.0,
	"eyeStyle": 1.0,
	"eyeY": -0.05,
	"mouthWidth": 0.2,
	"smile": 0.5,
	"mouthOpen": 0.0,
	"mouthY": 0.14,
}

const FACES := {
	Phase.IDLE_RED: {"smile": -0.6, "mouthWidth": 0.14, "eyeRadius": 0.06},
	Phase.CHASE_ORANGE: {"smile": 0.7, "mouthOpen": 0.8, "mouthWidth": 0.24, "eyeRadius": 0.075},
	Phase.JUMP_CYAN: {"eyeOpen": 0.0, "eyeStyle": 1.0, "smile": 1.0, "mouthOpen": 0.5, "mouthWidth": 0.22},
	Phase.DEFLECT_GREEN: {"eyeHeight": 0.35, "smile": 0.1, "mouthWidth": 0.12, "eyeRadius": 0.07},
	Phase.VULNERABLE_PURPLE: {"eyeOpen": 0.0, "eyeStyle": -1.0, "smile": 0.55, "mouthWidth": 0.12},
	Phase.STUCK: {"smile": -0.2, "mouthOpen": 0.9, "mouthWidth": 0.08, "eyeRadius": 0.09},
}

const FACE_ATTACK := {"smile": -0.4, "mouthOpen": 1.0, "mouthWidth": 0.26, "eyeRadius": 0.055, "eyeHeight": 0.8, "eyeOpen": 1.0}
const FACE_RECOVER := {"eyeOpen": 0.2, "eyeStyle": -1.0, "smile": -0.3, "mouthOpen": 0.0, "mouthWidth": 0.12}
const FACE_HURT := {"eyeOpen": 0.0, "eyeStyle": -1.0, "smile": -0.8, "mouthOpen": 0.7, "mouthWidth": 0.16}
const FACE_FALL := {"eyeRadius": 0.09, "eyeHeight": 1.2, "eyeOpen": 1.0, "smile": -0.2, "mouthOpen": 1.0, "mouthWidth": 0.16}

# Crack lines in sprite-relative coordinates (-0.5..0.5 from the sprite centre).
# They are revealed in this order as health drops.
const CRACKS := [
	[Vector2(0.32, -0.38), Vector2(0.26, -0.28), Vector2(0.30, -0.20), Vector2(0.22, -0.10), Vector2(0.26, 0.0)],
	[Vector2(-0.10, 0.42), Vector2(-0.06, 0.32), Vector2(-0.12, 0.24), Vector2(-0.05, 0.17)],
	[Vector2(-0.36, -0.12), Vector2(-0.28, -0.06), Vector2(-0.32, 0.04), Vector2(-0.24, 0.12)],
	[Vector2(-0.20, -0.42), Vector2(-0.14, -0.34), Vector2(-0.20, -0.27), Vector2(-0.12, -0.20)],
	[Vector2(0.30, 0.38), Vector2(0.24, 0.28), Vector2(0.30, 0.20), Vector2(0.20, 0.16)],
	[Vector2(-0.42, 0.30), Vector2(-0.30, 0.24), Vector2(-0.34, 0.14), Vector2(-0.24, 0.10), Vector2(-0.18, 0.20)],
]

const JELLY_SHADER := """
shader_type canvas_item;
uniform sampler2D texFrom : source_color, filter_linear;
uniform sampler2D texTo : source_color, filter_linear;
uniform vec4 tintFrom : source_color = vec4(1.0);
uniform vec4 tintTo : source_color = vec4(1.0);
uniform float transition = 1.0;
uniform vec2 wipeOrigin = vec2(0.5, 0.9);
uniform vec4 rimColor : source_color = vec4(1.0);
uniform float wobble = 0.0;
uniform float wobbleBase = 0.006;
uniform float flash = 0.0;
uniform float damage = 0.0;
uniform float translucency = 0.92;
uniform float rimStrength = 0.5;
void fragment() {
	float amp = wobbleBase + wobble;
	vec2 uv = UV;
	uv.x += sin(UV.y * 11.0 + TIME * 2.3) * amp;
	uv.y += cos(UV.x * 9.0 + TIME * 2.7) * amp;
	vec4 a = texture(texFrom, uv) * tintFrom;
	vec4 b = texture(texTo, uv) * tintTo;
	float d = distance(UV, wipeOrigin) / 1.5;
	float n = sin(UV.x * 14.0 + TIME * 3.0) * 0.04 + sin(UV.y * 11.0 - TIME * 2.3) * 0.04;
	float edge = transition * 1.5 - 0.3;
	float m = smoothstep(edge - 0.12, edge + 0.12, d + n);
	vec4 col = mix(b, a, m);
	float lum = dot(col.rgb, vec3(0.299, 0.587, 0.114));
	col.rgb = mix(col.rgb, vec3(lum) * 0.8, damage);
	col.rgb *= 1.0 - damage * 0.5;
	float aN = (texture(texTo, uv + vec2(0.012, 0.0)).a + texture(texTo, uv - vec2(0.012, 0.0)).a + texture(texTo, uv + vec2(0.0, 0.012)).a + texture(texTo, uv - vec2(0.0, 0.012)).a) * 0.25;
	float rim = clamp(col.a - aN, 0.0, 1.0);
	col.rgb += rimColor.rgb * rim * rimStrength;
	col.rgb = mix(col.rgb, vec3(1.0), flash * col.a);
	col.a *= translucency;
	COLOR = col;
}
"""

var phase: Phase = Phase.IDLE_RED
var attackState: AttackState = AttackState.NONE
var phaseTimer: float = 0.0
var attackStateTimer: float = 0.0
var attackCooldownTimer: float = 0.0
var lungeVelocity: Vector2 = Vector2.ZERO
var lungeHit: bool = false
var player: Node2D
var dead: bool = false
var health: int = 0
var contactTimer: float = 0.0
var stuck: bool = false:
	set(value):
		if value == stuck:
			return
		stuck = value
		if is_node_ready() and spawned and not dead:
			enterPhase(Phase.STUCK if stuck else Phase.IDLE_RED)
var spawned: bool = true
var dropping: bool = false
var restPos: Vector2 = Vector2.ZERO
var wakeZone: Area2D
var visuals: Node2D
var bodySprite: Sprite2D
var faceNode: Node2D
var hitbox: Area2D
var arenaBounds: Area2D
var arenaShape: CollisionShape2D
var bodyShape: CollisionShape2D
var visualsBaseX: float = 0.0
var bodyMat: ShaderMaterial
var textures: Dictionary = {}
var baseTexture: Texture2D
var texFromRef: Texture2D
var texToRef: Texture2D
var tintFromColor: Color = Color.WHITE
var tintToColor: Color = Color.WHITE
var transitionT: float = 1.0
var phaseColor: Color = Color.WHITE
var colorNow: Color = Color.WHITE
var squash: float = 0.0
var squashVel: float = 0.0
var lean: float = 0.0
var wobble: float = 0.0
var flash: float = 0.0
var damageShown: float = 0.0
var hurtShake: float = 0.0
var hurtFace: float = 0.0
var walkCycle: float = 0.0
var faceNow: Dictionary = {}
var faceGoal: Dictionary = {}
var blinkTimer: float = 3.0
var blinkAmount: float = 0.0
var lookDir: Vector2 = Vector2.ZERO
var faceLag: Vector2 = Vector2.ZERO
var strokeIndex: int = 0
var boilSeed: int = 0
var spriteSize: Vector2 = Vector2(100.0, 100.0)
var lastFloorY: float = 0.0
var hopsLeft: int = 0
var hopWait: float = 0.0
var hopCrouch: float = 0.0
var hopSlam: bool = false
var wasOnFloor: bool = true
var fallSpeed: float = 0.0
var jumpCooldown: float = 0.0
var progressTimer: float = 0.0
var progressPos: Vector2 = Vector2.ZERO
var unstickCount: int = 0
var airTimer: float = 0.0
var safePos: Vector2 = Vector2.ZERO
var stompTimer: float = 0.0
var prevPlayerVelY: float = 0.0
var pushBody: CharacterBody2D
var pushDir: float = 0.0
var pushLeft: float = 0.0


func _ready() -> void:
	add_to_group("boss")
	player = findPlayer()
	health = maxHealth
	buildVisuals()
	buildHitbox()
	arenaBounds = find_child("ArenaBounds", true, false) as Area2D
	if arenaBounds != null:
		for child in arenaBounds.get_children():
			if child is CollisionShape2D:
				arenaShape = child as CollisionShape2D
				break
		pinArena()
	if crown == null:
		crown = find_child("Crown", true, false) as Node2D
	faceGoal = makeFace(Phase.IDLE_RED)
	faceNow = faceGoal.duplicate()
	phaseColor = PHASE_COLORS[Phase.IDLE_RED]
	colorNow = phaseColor
	lastFloorY = global_position.y + visuals.position.y
	restPos = global_position
	progressPos = global_position
	safePos = global_position
	enterPhase(Phase.IDLE_RED, true)
	var zone: Area2D = spawnTrigger if spawnTrigger != null else findZone()
	if zone == null:
		zone = makeWakeZone()
	if zone != null:
		setDormant()
		zone.body_entered.connect(onTriggerEntered)
	else:
		health_changed.emit(health, maxHealth)


# The arena box must stay where it was placed, not travel with the boss
# (important now that the boss starts high in the sky).
func pinArena() -> void:
	var xf := arenaBounds.global_transform
	arenaBounds.top_level = true
	arenaBounds.global_transform = xf


func findZone() -> Area2D:
	for zoneName in ["SpawnTrigger", "SpawnZone", "TriggerZone", "Zone"]:
		var found := find_child(zoneName, true, false) as Area2D
		if found == null and get_parent() != null:
			found = get_parent().find_child(zoneName, true, false) as Area2D
		if found != null:
			return found
	return null


# Invisible trigger exactly where the queen is placed: touch the spot and she drops on you.
func makeWakeZone() -> Area2D:
	wakeZone = Area2D.new()
	wakeZone.name = "WakeZone"
	wakeZone.collision_layer = 0
	if hitbox != null:
		wakeZone.collision_mask = hitbox.collision_mask
	var shapeNode := CollisionShape2D.new()
	shapeNode.shape = bodyShape.shape
	shapeNode.position = bodyShape.position
	shapeNode.scale = Vector2(1.2, 1.2)
	wakeZone.add_child(shapeNode)
	add_child(wakeZone)
	return wakeZone


func findPlayer() -> Node2D:
	if targetPlayer != null and is_instance_valid(targetPlayer):
		return targetPlayer
	return get_tree().get_first_node_in_group("player") as Node2D


func isTarget(node: Node) -> bool:
	if node == null:
		return false
	if targetPlayer != null and is_instance_valid(targetPlayer):
		return node == targetPlayer
	return node.is_in_group("player")


func hasCrown() -> bool:
	return crown != null and is_instance_valid(crown)


func setDormant() -> void:
	spawned = false
	dropping = false
	visible = false
	set_process(false)
	set_physics_process(false)
	bodyShape.set_deferred("disabled", true)
	if hitbox != null:
		hitbox.set_deferred("monitoring", false)
	if hasCrown():
		crown.visible = false


func onTriggerEntered(body: Node2D) -> void:
	if isTarget(body):
		spawn.call_deferred()


# Appears high above its resting spot and falls in.
func spawn() -> void:
	if spawned or dead:
		return
	spawned = true
	if wakeZone != null:
		wakeZone.queue_free()
		wakeZone = null
	visible = true
	set_process(true)
	set_physics_process(true)
	if hasCrown():
		if not is_ancestor_of(crown):
			crown.reparent(self, true)
		crown.visible = true
	global_position = restPos + Vector2(0.0, -dropHeight)
	velocity = Vector2.ZERO
	dropping = true
	hopSlam = false
	enterPhase(Phase.STUCK if stuck else Phase.IDLE_RED, true)
	health_changed.emit(health, maxHealth)


func landFromDrop() -> void:
	dropping = false
	global_position = restPos
	velocity = Vector2.ZERO
	bodyShape.set_deferred("disabled", false)
	if hitbox != null:
		hitbox.set_deferred("monitoring", true)
	progressPos = global_position
	safePos = global_position
	lastFloorY = global_position.y + visuals.position.y
	# The entrance landing never hurts; give the player a moment before the fight starts.
	attackCooldownTimer = 1.2
	contactTimer = 1.0
	squash = 0.45
	squashVel = 0.0
	refreshFaceGoal()
	impact.emit(0.5)


func buildVisuals() -> void:
	bodySprite = find_child("BodySprite", true, false) as Sprite2D
	visuals = find_child("Visuals", true, false) as Node2D
	if visuals == null:
		visuals = Node2D.new()
		visuals.name = "Visuals"
		add_child(visuals)
	if bodySprite == null:
		bodySprite = Sprite2D.new()
		bodySprite.name = "BodySprite"
		visuals.add_child(bodySprite)
	elif bodySprite.get_parent() != visuals:
		bodySprite.reparent(visuals, false)
	var oldFade := find_child("FadeSprite", true, false) as Node2D
	if oldFade != null:
		oldFade.visible = false
	loadTextures()
	bodySprite.texture = baseTexture
	var rect := bodySprite.get_rect()
	spriteSize = rect.size * bodySprite.scale.abs()
	var bottom: float = bodySprite.position.y + rect.end.y * bodySprite.scale.y + footOffset
	visuals.position.y += bottom
	bodySprite.position.y -= bottom
	visualsBaseX = visuals.position.x
	var shader := Shader.new()
	shader.code = JELLY_SHADER
	bodyMat = ShaderMaterial.new()
	bodyMat.shader = shader
	bodyMat.set_shader_parameter("wobbleBase", wobbleBase)
	bodyMat.set_shader_parameter("translucency", translucency)
	bodyMat.set_shader_parameter("rimStrength", rimStrength)
	bodyMat.set_shader_parameter("wipeOrigin", transitionOrigin)
	bodySprite.material = bodyMat
	bodyShape = null
	for child in get_children():
		if child is CollisionShape2D:
			bodyShape = child as CollisionShape2D
			break
	if bodyShape == null:
		bodyShape = CollisionShape2D.new()
		var rectShape := RectangleShape2D.new()
		rectShape.size = spriteSize * 0.8
		bodyShape.shape = rectShape
		add_child(bodyShape)
	faceNode = Node2D.new()
	faceNode.name = "Face"
	faceNode.draw.connect(drawFace)
	visuals.add_child(faceNode)


func loadTextures() -> void:
	var exported := {
		Phase.IDLE_RED: texRed,
		Phase.CHASE_ORANGE: texOrange,
		Phase.JUMP_CYAN: texCyan,
		Phase.DEFLECT_GREEN: texGreen,
		Phase.VULNERABLE_PURPLE: texPurple,
	}
	exported[Phase.STUCK] = texRed
	var firstFound: Texture2D = null
	for p in PHASE_FILES:
		var tex: Texture2D = exported.get(p)
		if tex == null:
			var path: String = textureFolder.path_join(PHASE_FILES[p])
			if ResourceLoader.exists(path):
				tex = load(path) as Texture2D
		textures[p] = tex
		if tex != null and firstFound == null:
			firstFound = tex
	baseTexture = bodySprite.texture
	if baseTexture == null:
		baseTexture = firstFound
	if baseTexture == null:
		baseTexture = makeBlobTexture()


func makeBlobTexture() -> Texture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	gradient.set_color(1, Color(1.0, 1.0, 1.0, 1.0))
	gradient.add_point(0.9, Color(1.0, 1.0, 1.0, 1.0))
	gradient.set_color(2, Color(1.0, 1.0, 1.0, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256
	return tex


func buildHitbox() -> void:
	hitbox = find_child("Hitbox", true, false) as Area2D
	if hitbox != null:
		return
	hitbox = Area2D.new()
	hitbox.name = "Hitbox"
	hitbox.collision_layer = 0
	var shapeNode := CollisionShape2D.new()
	shapeNode.shape = bodyShape.shape
	shapeNode.position = bodyShape.position
	shapeNode.scale = Vector2(1.1, 1.1)
	hitbox.add_child(shapeNode)
	add_child(hitbox)


func makeFace(p: Phase) -> Dictionary:
	var face: Dictionary = FACE_DEFAULT.duplicate()
	var overrides: Dictionary = FACES.get(p, {})
	for key in overrides:
		face[key] = overrides[key]
	return face


func damageRatio() -> float:
	return 1.0 - float(health) / float(maxi(maxHealth, 1))


func refreshFaceGoal() -> void:
	faceGoal = makeFace(phase)
	var dmg: float = damageRatio()
	if dmg > 0.4:
		var k: float = (dmg - 0.4) / 0.6
		faceGoal["smile"] = float(faceGoal["smile"]) - 0.4 * k
		faceGoal["eyeHeight"] = float(faceGoal["eyeHeight"]) * (1.0 - 0.3 * k)
	var extra: Dictionary = {}
	if hurtFace > 0.0:
		extra = FACE_HURT
	elif dropping:
		extra = FACE_FALL
	elif attackState == AttackState.WINDUP or attackState == AttackState.LUNGE:
		extra = FACE_ATTACK
	elif attackState == AttackState.RECOVER:
		extra = FACE_RECOVER
	for key in extra:
		faceGoal[key] = extra[key]


func enterPhase(p: Phase, instant: bool = false) -> void:
	phase = p
	attackState = AttackState.NONE
	attackStateTimer = 0.0
	attackCooldownTimer = 0.4
	hopSlam = false
	progressTimer = 0.0
	progressPos = global_position
	unstickCount = 0
	phaseColor = PHASE_COLORS[p]
	refreshFaceGoal()
	if instant:
		faceNow = faceGoal.duplicate()
		colorNow = phaseColor
	startColorTransition(p, instant)
	match p:
		Phase.IDLE_RED:
			phaseTimer = redTime
		Phase.CHASE_ORANGE:
			phaseTimer = orangeTime
		Phase.JUMP_CYAN:
			phaseTimer = 6.0
			hopsLeft = hopCount
			hopWait = 0.25
			hopCrouch = 0.0
		Phase.DEFLECT_GREEN:
			phaseTimer = greenTime
		Phase.VULNERABLE_PURPLE:
			phaseTimer = purpleTime
		Phase.STUCK:
			phaseTimer = stuckReleaseTime if stuckReleaseTime > 0.0 else INF
	if not instant:
		changeFx()
	phase_changed.emit(Phase.keys()[p])


func startColorTransition(p: Phase, instant: bool) -> void:
	var newTex := textures.get(p) as Texture2D
	var tex: Texture2D = newTex if newTex != null else baseTexture
	var tint: Color = Color.WHITE if newTex != null else phaseColor
	if instant:
		texFromRef = tex
		texToRef = tex
		tintFromColor = tint
		tintToColor = tint
		transitionT = 1.0
	else:
		if transitionT < 1.0 and transitionT > 0.5:
			texFromRef = texToRef
			tintFromColor = tintToColor
		elif transitionT >= 1.0:
			texFromRef = texToRef
			tintFromColor = tintToColor
		texToRef = tex
		tintToColor = tint
		transitionT = 0.0
	bodyMat.set_shader_parameter("texFrom", texFromRef)
	bodyMat.set_shader_parameter("texTo", texToRef)
	bodyMat.set_shader_parameter("tintFrom", tintFromColor)
	bodyMat.set_shader_parameter("tintTo", tintToColor)
	bodyMat.set_shader_parameter("transition", 1.0 if instant else 0.0)


func isInsideArena(pos: Vector2) -> bool:
	if arenaBounds == null or arenaShape == null:
		return true
	if arenaShape.shape is RectangleShape2D:
		var halfSize := (arenaShape.shape as RectangleShape2D).size * 0.5
		var localPos := arenaBounds.to_local(pos) - arenaShape.position
		return absf(localPos.x) < halfSize.x and absf(localPos.y) < halfSize.y
	return true


func hasPlayer() -> bool:
	return player != null and is_instance_valid(player)


func dirToPlayer() -> float:
	if not hasPlayer():
		return 1.0
	var d := signf(player.global_position.x - global_position.x)
	return 1.0 if d == 0.0 else d


func playerVelocity() -> Vector2:
	if hasPlayer() and player is CharacterBody2D:
		return (player as CharacterBody2D).velocity
	return Vector2.ZERO


func _physics_process(delta: float) -> void:
	if dead:
		return
	updatePush(delta)
	if not hasPlayer():
		player = findPlayer()
	if dropping:
		velocity.y = minf(velocity.y + dropGravity * delta, 2400.0)
		global_position.y += velocity.y * delta
		fallSpeed = velocity.y
		if global_position.y >= restPos.y:
			landFromDrop()
		return
	phaseTimer -= delta
	attackStateTimer -= delta
	attackCooldownTimer = maxf(attackCooldownTimer - delta, 0.0)
	contactTimer = maxf(contactTimer - delta, 0.0)
	stompTimer = maxf(stompTimer - delta, 0.0)
	jumpCooldown = maxf(jumpCooldown - delta, 0.0)
	velocity.y = minf(velocity.y + gravity * delta, maxFallSpeed)
	if arenaBounds != null and not isInsideArena(global_position):
		var back := signf(arenaBounds.global_position.x - global_position.x)
		if back == 0.0:
			back = 1.0
		velocity.x = back * walkSpeed
		watchStuck(delta, true)
		fallSpeed = velocity.y
		move_and_slide()
		trackLanding()
		return
	match phase:
		Phase.IDLE_RED:
			# Red: walks toward the player and is allowed to attack.
			updatePursuit(delta, walkSpeed, 900.0, redAttacks)
			if phaseTimer <= 0.0 and attackState == AttackState.NONE:
				enterPhase(Phase.CHASE_ORANGE)
		Phase.CHASE_ORANGE:
			# Orange: faster chase, shorter attack cooldown.
			updatePursuit(delta, chaseSpeed, 1500.0, true)
			if phaseTimer <= 0.0 and attackState == AttackState.NONE:
				enterPhase(Phase.JUMP_CYAN)
		Phase.JUMP_CYAN:
			updateHop(delta)
		Phase.DEFLECT_GREEN:
			velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
			if phaseTimer <= 0.0:
				enterPhase(Phase.VULNERABLE_PURPLE)
		Phase.VULNERABLE_PURPLE:
			velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
			if phaseTimer <= 0.0:
				enterPhase(Phase.IDLE_RED)
		Phase.STUCK:
			velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
			if stuckReleaseTime > 0.0 and phaseTimer <= 0.0:
				stuck = false
	watchStuck(delta, false)
	fallSpeed = velocity.y
	move_and_slide()
	trackLanding()
	rememberSafe()
	applyContact()
	prevPlayerVelY = playerVelocity().y


func moveHoriz(dir: float, speed: float, accel: float, delta: float) -> void:
	if dir != 0.0 and arenaBounds != null and not isInsideArena(global_position + Vector2(dir * 80.0, 0.0)):
		dir = 0.0
	velocity.x = move_toward(velocity.x, dir * speed, accel * delta)


func attackTriggerDistance() -> float:
	# Only start a lunge when it can actually reach the player.
	return minf(lungeRange, lungeSpeed * lungeDuration * 0.85 + stopDistance)


func updatePursuit(delta: float, speed: float, accel: float, allowAttack: bool) -> void:
	match attackState:
		AttackState.NONE:
			var toPlayer := Vector2.ZERO
			if hasPlayer():
				toPlayer = player.global_position - global_position
			var dist := absf(toPlayer.x)
			var dir := signf(toPlayer.x)
			if dir == 0.0:
				dir = 1.0
			if hasPlayer() and allowAttack and attackCooldownTimer <= 0.0 and dist < attackTriggerDistance() and absf(toPlayer.y) < 360.0 and is_on_floor():
				startWindup()
				return
			var want: float = dir if (hasPlayer() and dist > stopDistance) else 0.0
			moveHoriz(want, speed, accel, delta)
			handleObstacles(want, toPlayer)
		AttackState.WINDUP:
			velocity.x = move_toward(velocity.x, 0.0, 2500.0 * delta)
			if attackStateTimer <= 0.0:
				startLunge()
		AttackState.LUNGE:
			velocity.x = lungeVelocity.x
			if attackStateTimer <= 0.0 or (is_on_wall() and not wallIsPlayer()):
				endLunge()
		AttackState.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, 3000.0 * delta)
			if attackStateTimer <= 0.0:
				attackState = AttackState.NONE
				refreshFaceGoal()


func wallIsPlayer() -> bool:
	for i in get_slide_collision_count():
		var collider := get_slide_collision(i).get_collider()
		if collider is Node and isTarget(collider as Node):
			return true
	return false


func handleObstacles(want: float, toPlayer: Vector2) -> void:
	if want == 0.0 or jumpCooldown > 0.0 or not is_on_floor():
		return
	if toPlayer.y < -climbTriggerHeight and absf(toPlayer.x) < 340.0:
		leap(want, obstacleJump)
		return
	if is_on_wall() and not wallIsPlayer():
		leap(want, obstacleJump)


func intendsToMove() -> bool:
	if phase != Phase.IDLE_RED and phase != Phase.CHASE_ORANGE:
		return false
	if attackState != AttackState.NONE or not hasPlayer():
		return false
	return absf(player.global_position.x - global_position.x) > stopDistance


func watchStuck(delta: float, returning: bool) -> void:
	if is_on_floor():
		airTimer = 0.0
	else:
		airTimer += delta
	var airStuck: bool = airTimer > airStuckTime
	if not (returning or airStuck or intendsToMove()):
		progressTimer = 0.0
		progressPos = global_position
		return
	var moved: float = global_position.distance_to(progressPos) if airStuck else absf(global_position.x - progressPos.x)
	if moved > 24.0:
		progressTimer = 0.0
		progressPos = global_position
		unstickCount = 0
		return
	progressTimer += delta
	if progressTimer >= unstickTime:
		progressTimer = 0.0
		unstick(returning, airStuck)


func unstick(returning: bool, airStuck: bool) -> void:
	unstickCount += 1
	var dir: float = dirToPlayer()
	if returning and arenaBounds != null:
		dir = signf(arenaBounds.global_position.x - global_position.x)
		if dir == 0.0:
			dir = 1.0
	if unstickCount >= 5 or (unstickCount >= 3 and (returning or airStuck)):
		recoverToSafe()
		return
	var power: float = obstacleJump * (1.0 + 0.25 * float(unstickCount))
	var leapDir: float = dir if unstickCount % 2 == 1 else -dir
	leap(leapDir, power)


func recoverToSafe() -> void:
	global_position = safePos
	velocity = Vector2.ZERO
	unstickCount = 0
	progressTimer = 0.0
	progressPos = global_position
	airTimer = 0.0
	jumpCooldown = 0.6
	squash = 0.3
	squashVel = 0.0


func rememberSafe() -> void:
	if not is_on_floor() or phase == Phase.STUCK:
		return
	if progressTimer > unstickTime * 0.4 or unstickCount > 0:
		return
	if not isInsideArena(global_position):
		return
	safePos = global_position


func leap(dir: float, power: float) -> void:
	velocity.y = -power
	velocity.x = dir * hopSpeed
	jumpCooldown = 0.6
	squash = -0.2
	squashVel = -5.0


func startWindup() -> void:
	attackState = AttackState.WINDUP
	attackStateTimer = windupTime
	squash = 0.45
	squashVel = 0.0
	refreshFaceGoal()


func startLunge() -> void:
	var dir := dirToPlayer()
	var dy: float = 0.0
	if hasPlayer():
		var aimX: float = player.global_position.x + playerVelocity().x * leadTime
		dir = signf(aimX - global_position.x)
		if dir == 0.0:
			dir = dirToPlayer()
		dy = player.global_position.y - global_position.y
	var duration: float = lungeDuration
	if arenaBounds != null:
		var reach: float = lungeSpeed * duration
		while duration > 0.1 and not isInsideArena(global_position + Vector2(dir * reach, 0.0)):
			duration -= 0.05
			reach = lungeSpeed * duration
	lungeVelocity = Vector2(dir * lungeSpeed, 0.0)
	if dy < -100.0:
		velocity.y = -clampf(sqrt(2.0 * gravity * absf(dy)) * 1.05, 300.0, 900.0)
	else:
		velocity.y = -220.0
	attackState = AttackState.LUNGE
	attackStateTimer = duration
	lungeHit = false
	squash = -0.3
	squashVel = -6.0
	refreshFaceGoal()


func endLunge() -> void:
	attackState = AttackState.RECOVER
	attackStateTimer = recoverTime
	var cooldown: float = attackCooldown
	if phase == Phase.CHASE_ORANGE:
		cooldown *= orangeCooldownScale
	attackCooldownTimer = cooldown
	kick(2.0)
	refreshFaceGoal()


func updateHop(delta: float) -> void:
	if phaseTimer <= 0.0 and is_on_floor():
		enterPhase(Phase.DEFLECT_GREEN)
		return
	if not is_on_floor():
		return
	velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
	if hopCrouch > 0.0:
		hopCrouch -= delta
		if hopCrouch <= 0.0:
			launchHop()
		return
	hopWait -= delta
	if hopWait > 0.0:
		return
	if hopsLeft > 0:
		hopCrouch = 0.2
		squash = 0.3
		squashVel = 0.0
	else:
		enterPhase(Phase.DEFLECT_GREEN)


func launchHop() -> void:
	var launchSpeed: float = hopHeight
	var dx: float = 0.0
	var dy: float = 0.0
	if hasPlayer():
		dy = player.global_position.y - global_position.y
		if dy < -120.0:
			launchSpeed *= 1.3
	var airTime: float = 2.0 * launchSpeed / gravity
	var vx: float = dirToPlayer() * hopSpeed
	if hasPlayer():
		var targetX: float = player.global_position.x + playerVelocity().x * airTime * 0.5
		dx = targetX - global_position.x
		vx = clampf(dx / airTime, -hopSpeed * 1.4, hopSpeed * 1.4)
	if arenaBounds != null and not isInsideArena(global_position + Vector2(vx * airTime, 0.0)):
		vx *= 0.35
	velocity = Vector2(vx, -launchSpeed)
	hopsLeft -= 1
	hopWait = 0.3
	hopSlam = true
	squash = -0.2
	squashVel = -5.0


func trackLanding() -> void:
	var onFloor := is_on_floor()
	if onFloor:
		lastFloorY = global_position.y + visuals.position.y
	if onFloor and not wasOnFloor and fallSpeed > 120.0:
		landFx(fallSpeed)
		if hopSlam:
			hopSlam = false
			slamAttack()
	wasOnFloor = onFloor


func slamAttack() -> void:
	impact.emit(0.4)
	if not hasPlayer():
		return
	var offset := player.global_position - feetPos()
	if absf(offset.x) < slamRadius and absf(offset.y) < slamRadius * 1.2:
		damagePlayer(player, slamDamage)


func feetPos() -> Vector2:
	return global_position + Vector2(0.0, visuals.position.y)


func damagePlayer(other: Node, amount: int) -> void:
	if other.has_method("take_damage"):
		other.take_damage(amount)
	player_hit.emit(amount)
	pushAway(other)


# Shoves the player away from the boss. The velocity change alone is often overwritten
# by the player's own movement script, so the push is also applied as a short direct
# displacement (stops at walls).
func pushAway(other: Node) -> void:
	if not (other is CharacterBody2D):
		return
	var body := other as CharacterBody2D
	var away := signf(body.global_position.x - global_position.x)
	if away == 0.0:
		away = signf(lungeVelocity.x)
	if away == 0.0:
		away = 1.0
	body.velocity = Vector2(away * knockback, -knockback * 0.6)
	pushBody = body
	pushDir = away
	pushLeft = pushDistance


func updatePush(delta: float) -> void:
	if pushLeft <= 0.0 or pushBody == null or not is_instance_valid(pushBody):
		pushLeft = 0.0
		return
	var step: float = minf(pushLeft, pushDistance * delta / maxf(pushTime, 0.01))
	pushLeft -= step
	pushBody.velocity.x = pushDir * knockback
	pushBody.move_and_collide(Vector2(pushDir * step, 0.0))


func shapeBottom(node: Node2D) -> float:
	for child in node.get_children():
		if child is CollisionShape2D:
			var cs := child as CollisionShape2D
			var half: float = 0.0
			if cs.shape is RectangleShape2D:
				half = (cs.shape as RectangleShape2D).size.y * 0.5
			elif cs.shape is CapsuleShape2D:
				half = (cs.shape as CapsuleShape2D).height * 0.5
			elif cs.shape is CircleShape2D:
				half = (cs.shape as CircleShape2D).radius
			return cs.global_position.y + half * absf(cs.global_scale.y)
	return node.global_position.y


func playerAbove(other: Node2D) -> bool:
	return shapeBottom(other) <= bodyShape.global_position.y


func playerFall(other: Node) -> float:
	var current: float = 0.0
	if other is CharacterBody2D:
		current = (other as CharacterBody2D).velocity.y
	return maxf(prevPlayerVelY, current)


func stomp(other: Node) -> void:
	stompTimer = stompCooldown
	if other is CharacterBody2D:
		(other as CharacterBody2D).velocity.y = -stompBounce
	squash = 0.35
	squashVel = 0.0
	hurt(stompDamage)


func applyContact() -> void:
	if hitbox == null:
		return
	var lunging: bool = attackState == AttackState.LUNGE
	var damage: int = normalDamage
	if phase == Phase.VULNERABLE_PURPLE or phase == Phase.STUCK:
		damage = 0
	elif phase == Phase.DEFLECT_GREEN:
		damage = deflectDamage
	if lunging:
		damage = 0 if lungeHit else lungeDamage
	# Anything the hitbox overlaps, plus anything we physically bumped into this frame
	# (a fast lunge can hit the player before the Area2D has caught up).
	var touching: Array = hitbox.get_overlapping_bodies()
	for i in get_slide_collision_count():
		var collider := get_slide_collision(i).get_collider()
		if collider is Node and isTarget(collider as Node) and not touching.has(collider):
			touching.append(collider)
	for other in touching:
		if not isTarget(other):
			continue
		if phase != Phase.DEFLECT_GREEN and playerAbove(other):
			if stompTimer <= 0.0 and playerFall(other) > 60.0:
				stomp(other)
			return
		if damage > 0 and (lunging or contactTimer <= 0.0):
			contactTimer = contactInterval
			damagePlayer(other, damage)
			if lunging:
				lungeHit = true
				endLunge()
			return


func take_damage(amount: int) -> void:
	if dead or not spawned or dropping:
		return
	if phase == Phase.VULNERABLE_PURPLE or phase == Phase.STUCK:
		hurt(amount)
	else:
		deflectFx()


func hurt(amount: int) -> void:
	health = maxi(health - amount, 0)
	health_changed.emit(health, maxHealth)
	hitFx()
	refreshFaceGoal()
	if health <= 0:
		die()


func die() -> void:
	dead = true
	velocity = Vector2.ZERO
	if hitbox != null:
		hitbox.set_deferred("monitoring", false)
	impact.emit(0.6)
	var hasCrownNow: bool = hasCrown()
	var crownDrop: float = spriteSize.y * maxf(visuals.scale.y - 0.05, 0.0)
	if hasCrownNow and crown.get_parent() != self:
		crown.reparent(self, true)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(visuals, "scale", Vector2(1.5, 0.05), deathTime).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	if hasCrownNow:
		tween.tween_property(crown, "global_position:y", crown.global_position.y + crownDrop, deathTime).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.chain().tween_interval(0.3)
	tween.chain().tween_property(visuals, "modulate:a", 0.0, 0.3)
	if hasCrownNow:
		tween.tween_property(crown, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(func():
		boss_defeated.emit()
		queue_free()
	)


func kick(amount: float) -> void:
	squashVel += amount


func changeFx() -> void:
	kick(1.5)


func landFx(speed: float) -> void:
	kick(clampf(speed * 0.004, 0.6, 3.0))


func hitFx() -> void:
	flash = 0.7
	hurtShake = 0.3
	hurtFace = 0.5
	kick(5.0)
	wobble += wobbleHit
	impact.emit(0.2)


func deflectFx() -> void:
	kick(2.0)
	flash = maxf(flash, 0.15)


func _process(delta: float) -> void:
	updateColor(delta)
	updateFace(delta)
	if not dead:
		updateJelly(delta)
	faceNode.queue_redraw()


func updateJelly(delta: float) -> void:
	var speedFactor: float = clampf(absf(velocity.x) / maxf(chaseSpeed, 1.0), 0.0, 1.0)
	walkCycle += absf(velocity.x) * delta * 0.045
	damageShown = lerpf(damageShown, damageRatio(), 1.0 - exp(-6.0 * delta))
	var target: float = sin(Time.get_ticks_msec() * 0.0026) * idleBreath
	target += damageShown * 0.05
	if dropping:
		target -= 0.25
	if is_on_floor():
		target += sin(walkCycle * TAU) * walkBob * speedFactor
	squashVel += ((target - squash) * springStiffness - squashVel * springDamping) * delta
	squash = clampf(squash + squashVel * delta, -0.6, 0.7)
	visuals.scale = Vector2(1.0 + squash, 1.0 - squash * 0.9)
	hurtShake = maxf(hurtShake - delta, 0.0)
	var shake: float = 3.0 if attackState == AttackState.WINDUP else 0.0
	shake += hurtShake / 0.3 * hurtShakeAmount
	visuals.position.x = visualsBaseX + randf_range(-1.0, 1.0) * shake
	var leanTarget: float = clampf(velocity.x * leanAmount, -0.35, 0.35)
	lean = lerpf(lean, leanTarget, 1.0 - exp(-10.0 * delta))
	visuals.skew = lean
	wobble *= exp(-3.0 * delta)
	flash = maxf(flash - delta * 4.0, 0.0)
	bodyMat.set_shader_parameter("wobble", wobble)
	bodyMat.set_shader_parameter("flash", flash)
	bodyMat.set_shader_parameter("damage", damageShown * damageDarken)


func updateColor(delta: float) -> void:
	colorNow = colorNow.lerp(phaseColor, 1.0 - exp(-6.0 * delta))
	bodyMat.set_shader_parameter("rimColor", colorNow.lerp(Color.WHITE, 0.6))
	if transitionT >= 1.0:
		return
	transitionT = minf(transitionT + delta / maxf(fadeTime, 0.01), 1.0)
	var eased: float = transitionT * transitionT * (3.0 - 2.0 * transitionT)
	bodyMat.set_shader_parameter("transition", eased)
	if transitionT >= 1.0:
		texFromRef = texToRef
		tintFromColor = tintToColor
		bodyMat.set_shader_parameter("texFrom", texFromRef)
		bodyMat.set_shader_parameter("tintFrom", tintFromColor)
		bodyMat.set_shader_parameter("transition", 1.0)
		if texToRef != null:
			bodySprite.texture = texToRef


func updateFace(delta: float) -> void:
	if hurtFace > 0.0:
		hurtFace -= delta
		if hurtFace <= 0.0:
			refreshFaceGoal()
	var a: float = 1.0 - exp(-faceSpeed * delta)
	for key in faceNow:
		faceNow[key] = lerpf(float(faceNow[key]), float(faceGoal.get(key, faceNow[key])), a)
	blinkTimer -= delta
	if blinkTimer <= 0.0:
		blinkTimer = randf_range(blinkMin, blinkMax)
		blinkAmount = 1.0
	elif blinkAmount > 0.0:
		blinkAmount = maxf(blinkAmount - delta * 9.0, 0.0)
	var lookTarget := Vector2.ZERO
	if hasPlayer():
		var offset := player.global_position - global_position
		lookTarget = Vector2(clampf(offset.x / lookRange, -1.0, 1.0), clampf(offset.y / lookRange, -1.0, 1.0))
	lookDir = lookDir.lerp(lookTarget, 1.0 - exp(-8.0 * delta))
	var lagTarget := Vector2(-velocity.x * 0.012, -squashVel * 0.6)
	faceLag = faceLag.lerp(lagTarget.limit_length(spriteSize.x * 0.08), 1.0 - exp(-9.0 * delta))


func jitter() -> Vector2:
	strokeIndex += 1
	var h: int = ((boilSeed + 1) * 73856093) ^ (strokeIndex * 19349663)
	h = h & 0x7fffffff
	var angle: float = float(h % 6283) / 1000.0
	var mag: float = float((h >> 12) % 1000) / 1000.0
	return Vector2(cos(angle), sin(angle)) * mag * faceWobble


func handDrawn(points: PackedVector2Array, amount: float) -> PackedVector2Array:
	var count: int = points.size()
	var ext: float = amount * 1.5
	var startDir: Vector2 = (points[0] - points[1]).normalized()
	var endDir: Vector2 = (points[count - 1] - points[count - 2]).normalized()
	var dense := PackedVector2Array()
	dense.append(points[0] + startDir * ext)
	for i in count - 1:
		dense.append(points[i])
		dense.append(points[i].lerp(points[i + 1], 0.5))
	dense.append(points[count - 1])
	dense.append(points[count - 1] + endDir * ext)
	var n: int = dense.size()
	var phaseA: float = jitter().x * 5.0
	var phaseB: float = jitter().y * 5.0
	var out := PackedVector2Array()
	for i in n:
		var tangent: Vector2 = dense[mini(i + 1, n - 1)] - dense[maxi(i - 1, 0)]
		var normal := Vector2.ZERO
		if tangent.length_squared() > 0.0001:
			normal = Vector2(-tangent.y, tangent.x).normalized()
		var f: float = float(i)
		var wave: float = sin(f * 0.8 + phaseA) + 0.5 * sin(f * 1.9 + phaseB)
		out.append(dense[i] + normal * wave * amount * 0.7 + jitter() * 0.2)
	return out


func drawStroke(points: PackedVector2Array, color: Color, width: float, taper: float, sketchy: bool = true) -> void:
	if points.size() < 2:
		return
	var passes: int = 2 if (faceSketchy and sketchy) else 1
	var pressPhase: float = jitter().x * 5.0
	for passIndex in range(passes):
		var c: Color = color if passIndex == 0 else Color(color.r, color.g, color.b, color.a * 0.4)
		var w: float = width if passIndex == 0 else width * 0.55
		var scatter: float = 1.0 if passIndex == 0 else 1.8
		var pts: PackedVector2Array = handDrawn(points, faceWobble * scatter)
		var n: int = pts.size()
		for i in n - 1:
			var t: float = float(i) / float(maxi(n - 2, 1))
			var k: float = 1.0 - taper * pow(absf(t * 2.0 - 1.0), 2.0)
			var press: float = 1.0 + 0.18 * sin(float(i) * 1.7 + pressPhase)
			var segWidth: float = maxf(w * k * press, 1.0)
			faceNode.draw_line(pts[i], pts[i + 1], c, segWidth, true)
			faceNode.draw_circle(pts[i], segWidth * 0.5, c)
		faceNode.draw_circle(pts[n - 1], maxf(w * (1.0 - taper), 1.0) * 0.5, c)


func inkBlob(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var pts := PackedVector2Array()
	var n: int = 18
	var phaseA: float = jitter().x * 5.0
	var phaseB: float = jitter().y * 5.0
	for i in n:
		var a: float = TAU * float(i) / float(n)
		var wob: float = 1.0 + sin(a * 2.0 + phaseA) * 0.05 + sin(a * 3.0 + phaseB) * 0.035
		pts.append(center + Vector2(cos(a) * rx * wob, sin(a) * ry * wob))
	faceNode.draw_colored_polygon(pts, color)


func arcPoints(center: Vector2, radius: float, startAngle: float, endAngle: float, steps: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in steps + 1:
		var a: float = lerpf(startAngle, endAngle, float(i) / float(steps))
		pts.append(center + Vector2(cos(a), sin(a)) * radius)
	return pts


func loopPoints(center: Vector2, rx: float, ry: float, startAngle: float, sweep: float, steps: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in steps + 1:
		var t: float = float(i) / float(steps)
		var a: float = startAngle + sweep * t
		var k: float = 1.0 + 0.08 * t
		pts.append(center + Vector2(cos(a) * rx * k, sin(a) * ry * k))
	return pts


# Cracks appear on the body one by one as health drops.
func drawCracks(center: Vector2) -> void:
	if damageShown < 0.04:
		return
	var total: int = CRACKS.size()
	var reveal: float = clampf(damageShown * 1.1, 0.0, 1.0) * float(total)
	var crackInk: Color = colorNow.darkened(0.85)
	var width: float = maxf(spriteSize.x * crackWidth, 2.0)
	for i in total:
		var amount: float = clampf(reveal - float(i), 0.0, 1.0)
		if amount <= 0.0:
			break
		var def: Array = CRACKS[i]
		var upto: float = amount * float(def.size() - 1)
		var whole: int = mini(int(floor(upto)), def.size() - 1)
		var pts := PackedVector2Array()
		for j in whole + 1:
			var p: Vector2 = def[j]
			pts.append(center + p * spriteSize)
		if whole < def.size() - 1:
			var a: Vector2 = def[whole]
			var b: Vector2 = def[whole + 1]
			pts.append(center + a.lerp(b, upto - float(whole)) * spriteSize)
		if pts.size() >= 2:
			drawStroke(pts, crackInk, width, 0.6, false)


func drawFace() -> void:
	if not faceEnabled or dead:
		return
	boilSeed = int(Time.get_ticks_msec() * 0.001 * faceBoilFps)
	strokeIndex = 0
	var rect := bodySprite.get_rect()
	var center: Vector2 = bodySprite.position + rect.get_center() * bodySprite.scale
	drawCracks(center)
	var fw: float = spriteSize.x * faceWidth
	var origin: Vector2 = center + Vector2(faceOffset.x * spriteSize.x, faceOffset.y * spriteSize.y) + faceLag + jitter() * 0.6
	var ink: Color = colorNow.darkened(inkDarken)
	var eyeSpacing: float = float(faceNow["eyeSpacing"]) * fw
	var eyeR: float = float(faceNow["eyeRadius"]) * fw
	var eyeOpen: float = float(faceNow["eyeOpen"])
	var eyeHeight: float = float(faceNow["eyeHeight"])
	var eyeStyle: float = float(faceNow["eyeStyle"])
	var eyeY: float = origin.y + float(faceNow["eyeY"]) * fw
	var mouthW: float = float(faceNow["mouthWidth"]) * fw
	var smile: float = float(faceNow["smile"])
	var mouthOpen: float = float(faceNow["mouthOpen"])
	var mouthY: float = origin.y + float(faceNow["mouthY"]) * fw
	var lineW: float = maxf(eyeR * 0.5, 2.0) * faceInkWidth
	var blinkScale: float = 1.0 - blinkAmount * 0.92
	for side in [-1.0, 1.0]:
		var sx: float = float(side)
		var sizeVar: float = 1.0 + sx * 0.05
		var eyeCenter := Vector2(origin.x + sx * eyeSpacing, eyeY + sx * eyeR * 0.12) + jitter() * 0.4
		var r: float = eyeR * sizeVar
		if eyeOpen > 0.02:
			var shifted := eyeCenter + lookDir * r * 0.55
			var h: float = maxf(eyeHeight * blinkScale, 0.08)
			inkBlob(shifted, r, r * h, Color(ink.r, ink.g, ink.b, ink.a * eyeOpen))
			if h > 0.25:
				var ring := loopPoints(shifted, r * 1.1, r * h * 1.1, -PI * 0.7 + jitter().x * 0.4, TAU * 1.12, 14)
				drawStroke(ring, Color(ink.r, ink.g, ink.b, ink.a * eyeOpen * 0.8), lineW * 0.5, 0.6)
		var closedAmt: float = 1.0 - eyeOpen
		if closedAmt > 0.02:
			var arcR: float = r * 1.3
			var happy: float = clampf(eyeStyle, 0.0, 1.0) * closedAmt
			var sleepy: float = clampf(-eyeStyle, 0.0, 1.0) * closedAmt
			if happy > 0.02:
				var happyPts := arcPoints(eyeCenter + Vector2(0.0, arcR * 0.45), arcR, PI * 1.03, TAU * 0.995, 9)
				drawStroke(happyPts, Color(ink.r, ink.g, ink.b, ink.a * happy), lineW * 1.3, 0.6)
			if sleepy > 0.02:
				var sleepyPts := arcPoints(eyeCenter - Vector2(0.0, arcR * 0.45), arcR, 0.03 * PI, PI * 0.97, 9)
				drawStroke(sleepyPts, Color(ink.r, ink.g, ink.b, ink.a * sleepy), lineW * 1.3, 0.6)
	var curveH: float = fw * 0.12
	var steps: int = 12
	var upper := PackedVector2Array()
	for i in steps + 1:
		var t: float = float(i) / float(steps) * 2.0 - 1.0
		upper.append(Vector2(origin.x + t * mouthW, mouthY + smile * curveH * (1.0 - t * t)))
	if mouthOpen > 0.03:
		var poly := PackedVector2Array(upper)
		for i in range(steps, -1, -1):
			var t: float = float(i) / float(steps) * 2.0 - 1.0
			poly.append(Vector2(origin.x + t * mouthW, mouthY + (smile + mouthOpen * 1.6) * curveH * (1.0 - t * t)) + jitter() * 0.3)
		faceNode.draw_colored_polygon(poly, Color(ink.r, ink.g, ink.b, ink.a * minf(mouthOpen * 1.5, 1.0)))
	drawStroke(upper, ink, lineW * mouthThickness, 0.55)
