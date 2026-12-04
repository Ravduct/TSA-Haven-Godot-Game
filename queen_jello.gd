extends CharacterBody2D

signal boss_defeated
signal phase_changed(phase_name: String)
signal player_hit(damage: int)
signal health_changed(current: int, maximum: int)
signal impact(strength: float)

enum Phase { IDLE_RED, CHASE_ORANGE, JUMP_CYAN, DEFLECT_GREEN, VULNERABLE_PURPLE, STUCK }
enum AttackState { NONE, WINDUP, LUNGE }

@export_group("Movement")
@export var walkSpeed: float = 150.0
@export var chaseSpeed: float = 350.0 
@export var hopSpeed: float = 350.0
@export var hopHeight: float = 650.0
@export var hopCount: int = 2
@export var gravity: float = 1500.0

@export_group("Attacking")
@export var attackCooldown: float = 1.5
@export var lungeSpeed: float = 700.0
@export var lungeRange: float = 400.0
@export var windupTime: float = 0.3

@export_group("Phase Times")
@export var redTime: float = 1.5
@export var orangeTime: float = 3.0 
@export var greenTime: float = 1.2
@export var purpleTime: float = 2.0

@export_group("Combat")
@export var maxHealth: int = 300
@export var normalDamage: int = 15
@export var deflectDamage: int = 30
@export var contactInterval: float = 0.8
@export var deathTime: float = 1.2

@export_group("Jelly")
@export var springStiffness: float = 300.0 
@export var springDamping: float = 10.0   
@export var idleBreath: float = 0.025
@export var walkBob: float = 0.07
@export var leanAmount: float = 0.0006
@export var wobbleBase: float = 0.006
@export var wobbleHit: float = 0.03
@export_range(0.0, 1.0) var translucency: float = 0.92
@export_range(0.0, 1.0) var rimStrength: float = 0.5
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

@export_group("VFX")
@export var particlesEnabled: bool = true
@export var shadowEnabled: bool = false 
@export var burstAmount: int = 26
@export var bubbleCount: int = 10

@export_group("Textures")
@export var textureFolder: String = "res://image assets/"
@export var texRed: Texture2D
@export var texOrange: Texture2D
@export var texCyan: Texture2D
@export var texGreen: Texture2D
@export var texPurple: Texture2D

const PHASE_COLORS := {
	Phase.IDLE_RED: Color(1.0, 0.25, 0.3),
	Phase.CHASE_ORANGE: Color(1.0, 0.62, 0.2),
	Phase.JUMP_CYAN: Color(0.3, 0.95, 1.0),
	Phase.DEFLECT_GREEN: Color(0.4, 1.0, 0.5),
	Phase.VULNERABLE_PURPLE: Color(0.72, 0.4, 1.0),
	Phase.STUCK: Color(1.0, 0.25, 0.3),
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
	"browAngle": 0.0,
	"browAlpha": 0.0,
	"browY": -0.17,
	"mouthWidth": 0.2,
	"smile": 0.5,
	"mouthOpen": 0.0,
	"mouthY": 0.14,
}

const FACES := {
	Phase.IDLE_RED: {"browAngle": 0.45, "browAlpha": 1.0, "smile": -0.6, "mouthWidth": 0.14, "eyeRadius": 0.06},
	Phase.CHASE_ORANGE: {"browAngle": 0.25, "browAlpha": 1.0, "smile": 0.7, "mouthOpen": 0.8, "mouthWidth": 0.24, "eyeRadius": 0.075},
	Phase.JUMP_CYAN: {"eyeOpen": 0.0, "eyeStyle": 1.0, "smile": 1.0, "mouthOpen": 0.5, "mouthWidth": 0.22},
	Phase.DEFLECT_GREEN: {"eyeHeight": 0.35, "browAngle": -0.1, "browAlpha": 0.8, "smile": 0.1, "mouthWidth": 0.12, "eyeRadius": 0.07},
	Phase.VULNERABLE_PURPLE: {"eyeOpen": 0.0, "eyeStyle": -1.0, "smile": 0.55, "mouthWidth": 0.12},
	Phase.STUCK: {"smile": -0.2, "mouthOpen": 0.9, "mouthWidth": 0.08, "eyeRadius": 0.09},
}

const JELLY_SHADER := """
shader_type canvas_item;

uniform sampler2D texFrom : source_color, filter_linear;
uniform sampler2D texTo : source_color, filter_linear;
uniform vec4 tintFrom : source_color = vec4(1.0);
uniform vec4 tintTo : source_color = vec4(1.0);
uniform float transition = 1.0;
uniform vec2 wipeOrigin = vec2(0.5, 0.9);
uniform vec4 rimColor : source_color = vec4(1.0);
uniform vec4 glowColor : source_color = vec4(1.0);
uniform float wobble = 0.0;
uniform float wobbleBase = 0.006;
uniform float flash = 0.0;
uniform float glow = 0.0;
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

	float band = pow(max(1.0 - abs(m - 0.5) * 2.0, 0.0), 2.0) * sin(transition * 3.14159);
	col.rgb += rimColor.rgb * band * 0.6 * col.a;

	float aN = (texture(texTo, uv + vec2(0.012, 0.0)).a + texture(texTo, uv - vec2(0.012, 0.0)).a + texture(texTo, uv + vec2(0.0, 0.012)).a + texture(texTo, uv - vec2(0.0, 0.012)).a) * 0.25;
	float rim = clamp(col.a - aN, 0.0, 1.0);
	col.rgb += rimColor.rgb * rim * rimStrength;

	col.rgb *= mix(0.84, 1.08, 1.0 - UV.y);
	float hl = smoothstep(0.26, 0.0, distance(UV, vec2(0.32, 0.26)));
	col.rgb += vec3(hl * 0.22) * col.a;

	col.rgb += glowColor.rgb * glow * (0.55 + 0.45 * sin(TIME * 4.0)) * 0.35 * col.a;
	col.rgb = mix(col.rgb, vec3(1.0), flash * col.a);
	col.a *= translucency;
	COLOR = col;
}
"""

var phase: Phase = Phase.IDLE_RED
var attackState: AttackState = AttackState.NONE
var phaseTimer: float = 0.0
var attackTimer: float = 0.0
var player: Node2D
var dead: bool = false
var health: int = 0
var contactTimer: float = 0.0

var stuck: bool = false:
	set(value):
		if value == stuck:
			return
		stuck = value
		if is_node_ready() and not dead:
			enterPhase(Phase.STUCK if stuck else Phase.IDLE_RED)

var visuals: Node2D
var bodySprite: Sprite2D
var faceNode: Node2D
var fxNode: Node2D
var hitbox: Area2D
var arenaBounds: Area2D
var arenaShape: CollisionShape2D
var bodyShape: CollisionShape2D
var trailEmitter: CPUParticles2D
var sparkleEmitter: CPUParticles2D

var bodyMat: ShaderMaterial
var textures: Dictionary = {}
var baseTexture: Texture2D
var dropTexture: Texture2D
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
var glow: float = 0.0
var aura: float = 0.0
var walkCycle: float = 0.0

var faceNow: Dictionary = {}
var faceGoal: Dictionary = {}
var blinkTimer: float = 3.0
var blinkAmount: float = 0.0
var lookDir: Vector2 = Vector2.ZERO
var faceLag: Vector2 = Vector2.ZERO

var spriteSize: Vector2 = Vector2(100.0, 100.0)
var lastFloorY: float = 0.0

var hopsLeft: int = 0
var hopWait: float = 0.0
var hopCrouch: float = 0.0
var wasOnFloor: bool = true
var fallSpeed: float = 0.0

var stuckTimer: float = 0.0

func _ready() -> void:
	add_to_group("boss")
	player = get_tree().get_first_node_in_group("player") as Node2D
	health = maxHealth

	buildVisuals()
	buildFx()
	buildHitbox()

	arenaBounds = find_child("ArenaBounds", true, false) as Area2D
	if arenaBounds != null:
		for child in arenaBounds.get_children():
			if child is CollisionShape2D:
				arenaShape = child as CollisionShape2D
				break

	faceGoal = makeFace(Phase.IDLE_RED)
	faceNow = faceGoal.duplicate()
	phaseColor = PHASE_COLORS[Phase.IDLE_RED]
	colorNow = phaseColor
	lastFloorY = global_position.y + visuals.position.y

	enterPhase(Phase.IDLE_RED, true)
	health_changed.emit(health, maxHealth)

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

	buildBubbles()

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

	dropTexture = makeDropTexture()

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

func makeDropTexture() -> Texture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	gradient.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 24
	tex.height = 24
	return tex

func buildBubbles() -> void:
	if not particlesEnabled or bubbleCount <= 0:
		return
	var bubbles := CPUParticles2D.new()
	bubbles.name = "Bubbles"
	bubbles.local_coords = true
	bubbles.amount = bubbleCount
	bubbles.lifetime = 2.4
	bubbles.texture = dropTexture
	bubbles.position = bodySprite.position + bodySprite.get_rect().get_center() * bodySprite.scale + Vector2(0.0, spriteSize.y * 0.15)
	bubbles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	bubbles.emission_rect_extents = Vector2(spriteSize.x * 0.3, spriteSize.y * 0.18)
	bubbles.direction = Vector2(0.0, -1.0)
	bubbles.spread = 20.0
	bubbles.gravity = Vector2.ZERO
	bubbles.initial_velocity_min = 8.0
	bubbles.initial_velocity_max = 20.0
	bubbles.scale_amount_min = 0.25
	bubbles.scale_amount_max = 0.6
	bubbles.color = Color(1.0, 1.0, 1.0, 0.35)
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 1.0, 1.0, 0.0))
	ramp.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	ramp.add_point(0.25, Color(1.0, 1.0, 1.0, 1.0))
	ramp.add_point(0.75, Color(1.0, 1.0, 1.0, 1.0))
	bubbles.color_ramp = ramp
	visuals.add_child(bubbles)

func buildFx() -> void:
	fxNode = Node2D.new()
	fxNode.name = "Fx"
	fxNode.top_level = true
	fxNode.z_index = 5
	fxNode.draw.connect(drawFx)
	add_child(fxNode)

	if not particlesEnabled:
		return

	trailEmitter = makeEmitter(26, 0.7)
	trailEmitter.direction = Vector2(0.0, -1.0)
	trailEmitter.spread = 70.0
	trailEmitter.gravity = Vector2(0.0, 260.0)
	trailEmitter.initial_velocity_min = 20.0
	trailEmitter.initial_velocity_max = 70.0
	trailEmitter.scale_amount_min = 0.4
	trailEmitter.scale_amount_max = 0.9
	trailEmitter.position = Vector2(0.0, visuals.position.y)
	trailEmitter.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	trailEmitter.emission_rect_extents = Vector2(spriteSize.x * 0.3, 3.0)

	sparkleEmitter = makeEmitter(16, 1.4)
	sparkleEmitter.direction = Vector2(0.0, -1.0)
	sparkleEmitter.spread = 35.0
	sparkleEmitter.gravity = Vector2(0.0, -25.0)
	sparkleEmitter.initial_velocity_min = 12.0
	sparkleEmitter.initial_velocity_max = 40.0
	sparkleEmitter.scale_amount_min = 0.25
	sparkleEmitter.scale_amount_max = 0.65
	sparkleEmitter.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	sparkleEmitter.emission_rect_extents = Vector2(spriteSize.x * 0.35, spriteSize.y * 0.3)

func makeEmitter(count: int, life: float) -> CPUParticles2D:
	var emitter := CPUParticles2D.new()
	emitter.local_coords = false
	emitter.amount = count
	emitter.lifetime = life
	emitter.texture = dropTexture
	emitter.emitting = false
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	ramp.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	emitter.color_ramp = ramp
	add_child(emitter)
	return emitter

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

func enterPhase(p: Phase, instant: bool = false) -> void:
	phase = p
	attackState = AttackState.NONE
	phaseColor = PHASE_COLORS[p]
	faceGoal = makeFace(p)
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
			phaseTimer = INF
			hopsLeft = hopCount
			hopWait = 0.25
			hopCrouch = 0.0
		Phase.DEFLECT_GREEN:
			phaseTimer = greenTime
		Phase.VULNERABLE_PURPLE:
			phaseTimer = purpleTime
		Phase.STUCK:
			phaseTimer = INF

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

func dirToPlayer() -> float:
	if player == null or not is_instance_valid(player):
		return 1.0
	var d := signf(player.global_position.x - global_position.x)
	return 1.0 if d == 0.0 else d

func _physics_process(delta: float) -> void:
	if dead:
		return
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node2D

	phaseTimer -= delta
	attackTimer = maxf(attackTimer - delta, 0.0)
	contactTimer = maxf(contactTimer - delta, 0.0)

	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y += gravity * delta

	if arenaBounds != null and not isInsideArena(global_position):
		var back := signf(arenaBounds.global_position.x - global_position.x)
		if back == 0.0:
			back = 1.0
		velocity.x = back * walkSpeed
		fallSpeed = velocity.y
		move_and_slide()
		trackLanding()
		return

	# Stuck detection for escaping
	var dist_to_player := absf(player.global_position.x - global_position.x) if player else 9999.0
	if absf(velocity.x) < 10.0 and phase == Phase.CHASE_ORANGE and dist_to_player < 100.0:
		stuckTimer += delta
	else:
		stuckTimer = 0.0

	match phase:
		Phase.IDLE_RED:
			updateIdle(delta)
		Phase.CHASE_ORANGE:
			updateChase(delta)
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
			if is_on_floor() and stuckTimer > 1.0:
				velocity.y = -hopHeight
				stuckTimer = 0.0

	fallSpeed = velocity.y
	move_and_slide()
	trackLanding()
	applyContact()

func updateIdle(delta: float) -> void:
	if player != null:
		var dx := player.global_position.x - global_position.x
		if absf(dx) > 150.0:
			velocity.x = move_toward(velocity.x, signf(dx) * walkSpeed * 0.8, 800.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)
	if phaseTimer <= 0.0:
		enterPhase(Phase.CHASE_ORANGE)

func updateChase(delta: float) -> void:
	if player == null:
		return
		
	var dir := dirToPlayer()
	var dist := absf(player.global_position.x - global_position.x)
	
	# Attack if close enough
	if dist < lungeRange:
		if attackState == AttackState.NONE and attackTimer <= 0.0:
			attackState = AttackState.WINDUP
			attackTimer = windupTime
			squash = 0.4
			squashVel = 0.0
			velocity.x = 0.0
		elif attackState == AttackState.WINDUP:
			velocity.x = 0.0
			if attackTimer <= 0.0:
				attackState = AttackState.LUNGE
				velocity.x = dir * lungeSpeed
				velocity.y = -200.0
				attackTimer = 0.5
		elif attackState == AttackState.LUNGE:
			velocity.x = dir * lungeSpeed
			if attackTimer <= 0.0 or not is_on_floor():
				attackState = AttackState.NONE
				attackTimer = attackCooldown
	else:
		# Chase aggressively
		if arenaBounds != null and not isInsideArena(global_position + Vector2(dir * 150.0, 0.0)):
			dir *= -1.0
		velocity.x = move_toward(velocity.x, dir * chaseSpeed, 1500.0 * delta)

	# Force phase change if time runs out
	if phaseTimer <= 0.0:
		enterPhase(Phase.JUMP_CYAN)

func updateHop(delta: float) -> void:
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
	var dir := dirToPlayer()
	if arenaBounds != null and not isInsideArena(global_position + Vector2(dir * 250.0, 0.0)):
		dir *= -1.0
	velocity.x = dir * hopSpeed
	velocity.y = -hopHeight
	hopsLeft -= 1
	hopWait = 0.3
	squash = -0.2
	squashVel = -5.0
	wobble += wobbleHit

func trackLanding() -> void:
	var onFloor := is_on_floor()
	if onFloor:
		lastFloorY = global_position.y + visuals.position.y
	if onFloor and not wasOnFloor and fallSpeed > 120.0:
		landFx(fallSpeed)
	wasOnFloor = onFloor

func feetPos() -> Vector2:
	return global_position + Vector2(0.0, visuals.position.y)

func applyContact() -> void:
	if hitbox == null or contactTimer > 0.0:
		return
	var damage: int = normalDamage
	if phase == Phase.VULNERABLE_PURPLE or phase == Phase.STUCK:
		damage = 0
	elif phase == Phase.DEFLECT_GREEN:
		damage = deflectDamage
	if damage <= 0:
		return
	for other in hitbox.get_overlapping_bodies():
		if other.is_in_group("player"):
			contactTimer = contactInterval
			if other.has_method("take_damage"):
				other.take_damage(damage)
			player_hit.emit(damage)
			return

func take_damage(amount: int) -> void:
	if dead:
		return
	if phase == Phase.VULNERABLE_PURPLE or phase == Phase.STUCK:
		health = maxi(health - amount, 0)
		health_changed.emit(health, maxHealth)
		hitFx()
		if health <= 0:
			die()
	else:
		deflectFx()

func die() -> void:
	dead = true
	velocity = Vector2.ZERO
	if hitbox != null:
		hitbox.set_deferred("monitoring", false)
	if trailEmitter != null:
		trailEmitter.emitting = false
	if sparkleEmitter != null:
		sparkleEmitter.emitting = false

	var center := global_position
	burst(center, phaseColor, burstAmount * 3, Vector2(120.0, 520.0), Vector2(0.0, -1.0), 180.0, 700.0, Vector2(0.6, 1.6), 1.1)
	impact.emit(1.0)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(visuals, "scale", Vector2(1.5, 0.05), deathTime).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(visuals, "modulate:a", 0.0, deathTime)
	tween.chain().tween_callback(func():
		boss_defeated.emit()
		queue_free()
	)

func kick(amount: float) -> void:
	squashVel += amount

func changeFx() -> void:
	kick(5.0)
	wobble += wobbleHit
	flash = maxf(flash, 0.35)
	var center := global_position
	burst(center, phaseColor, burstAmount, Vector2(80.0, 300.0), Vector2(0.0, -1.0), 180.0, 450.0, Vector2(0.5, 1.2), 0.8)

func landFx(speed: float) -> void:
	var s: float = clampf(speed / 900.0, 0.2, 1.0)
	kick(clampf(speed * 0.006, 0.8, 5.0))
	wobble += wobbleHit * s
	impact.emit(s)

func hitFx() -> void:
	flash = 1.0
	kick(8.0)
	wobble += wobbleHit * 2.0
	var center := global_position
	burst(center, phaseColor.lerp(Color.WHITE, 0.4), burstAmount, Vector2(160.0, 420.0), Vector2(0.0, -1.0), 180.0, 600.0, Vector2(0.5, 1.3), 0.7)
	impact.emit(0.5)

func deflectFx() -> void:
	kick(3.0)
	flash = maxf(flash, 0.25)
	var center := global_position
	burst(center, Color.WHITE, 12, Vector2(200.0, 420.0), Vector2(0.0, -1.0), 180.0, 0.0, Vector2(0.25, 0.5), 0.35)

func burst(pos: Vector2, color: Color, count: int, speed: Vector2, direction: Vector2, spreadDeg: float, gravityY: float, sizeRange: Vector2, life: float) -> void:
	if not particlesEnabled:
		return
	var root := get_tree().current_scene
	if root == null:
		return
	var p := CPUParticles2D.new()
	p.top_level = true
	p.z_index = 6
	p.local_coords = false
	p.one_shot = true
	p.explosiveness = 0.95
	p.emitting = false
	p.amount = maxi(1, count)
	p.lifetime = life
	p.texture = dropTexture
	p.direction = direction
	p.spread = spreadDeg
	p.gravity = Vector2(0.0, gravityY)
	p.initial_velocity_min = speed.x
	p.initial_velocity_max = speed.y
	p.scale_amount_min = sizeRange.x
	p.scale_amount_max = sizeRange.y
	p.color = color
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	ramp.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	p.color_ramp = ramp
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.25))
	p.scale_amount_curve = curve
	root.add_child(p)
	p.global_position = pos
	p.emitting = true
	get_tree().create_timer(life + 0.5).timeout.connect(p.queue_free)

func _process(delta: float) -> void:
	updateColor(delta)
	updateFace(delta)
	updateEmitters()
	if not dead:
		updateJelly(delta)
	faceNode.queue_redraw()
	fxNode.queue_redraw()

func updateJelly(delta: float) -> void:
	var speedFactor: float = clampf(absf(velocity.x) / maxf(chaseSpeed, 1.0), 0.0, 1.0)
	walkCycle += absf(velocity.x) * delta * 0.045
	var target: float = sin(Time.get_ticks_msec() * 0.0026) * idleBreath
	if is_on_floor():
		target += sin(walkCycle * TAU) * walkBob * speedFactor

	squashVel += ((target - squash) * springStiffness - squashVel * springDamping) * delta
	squash = clampf(squash + squashVel * delta, -0.6, 0.7)
	visuals.scale = Vector2(1.0 + squash, 1.0 - squash * 0.9)

	var leanTarget: float = clampf(velocity.x * leanAmount, -0.35, 0.35)
	lean = lerpf(lean, leanTarget, 1.0 - exp(-10.0 * delta))
	visuals.skew = lean

	wobble *= exp(-3.0 * delta)
	flash = maxf(flash - delta * 4.0, 0.0)

	var glowGoal: float = 0.0
	if phase == Phase.VULNERABLE_PURPLE or phase == Phase.STUCK:
		glowGoal = 0.6
	elif phase == Phase.DEFLECT_GREEN:
		glowGoal = 0.35
	glow = lerpf(glow, glowGoal, 1.0 - exp(-5.0 * delta))

	var auraGoal: float = 0.0
	if phase == Phase.DEFLECT_GREEN:
		auraGoal = 1.0
	elif phase == Phase.VULNERABLE_PURPLE:
		auraGoal = 0.6
	elif phase == Phase.STUCK:
		auraGoal = 0.4
	aura = lerpf(aura, auraGoal, 1.0 - exp(-5.0 * delta))

	bodyMat.set_shader_parameter("wobble", wobble)
	bodyMat.set_shader_parameter("flash", flash)
	bodyMat.set_shader_parameter("glow", glow)

func updateColor(delta: float) -> void:
	colorNow = colorNow.lerp(phaseColor, 1.0 - exp(-6.0 * delta))
	bodyMat.set_shader_parameter("rimColor", colorNow.lerp(Color.WHITE, 0.6))
	bodyMat.set_shader_parameter("glowColor", colorNow)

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
	if player != null and is_instance_valid(player):
		var offset := player.global_position - global_position
		lookTarget = Vector2(clampf(offset.x / lookRange, -1.0, 1.0), clampf(offset.y / lookRange, -1.0, 1.0))
	lookDir = lookDir.lerp(lookTarget, 1.0 - exp(-8.0 * delta))

	var lagTarget := Vector2(-velocity.x * 0.012, -squashVel * 0.6)
	faceLag = faceLag.lerp(lagTarget.limit_length(spriteSize.x * 0.08), 1.0 - exp(-9.0 * delta))

func updateEmitters() -> void:
	if trailEmitter != null:
		trailEmitter.position = Vector2(0.0, visuals.position.y)
		trailEmitter.color = colorNow
		trailEmitter.emitting = not dead and phase == Phase.CHASE_ORANGE and absf(velocity.x) > 60.0 and is_on_floor()
	if sparkleEmitter != null:
		sparkleEmitter.color = colorNow.lerp(Color.WHITE, 0.4)
		sparkleEmitter.position = visuals.position + bodySprite.position + bodySprite.get_rect().get_center() * bodySprite.scale
		sparkleEmitter.emitting = not dead and (phase == Phase.VULNERABLE_PURPLE or phase == Phase.STUCK)

func drawFx() -> void:
	if aura > 0.01:
		var center := global_position
		var radius: float = maxf(spriteSize.x, spriteSize.y) * 0.62 * (1.0 + 0.04 * sin(Time.get_ticks_msec() * 0.006))
		fxNode.draw_circle(center, radius, Color(colorNow.r, colorNow.g, colorNow.b, aura * 0.16))
		fxNode.draw_arc(center, radius, 0.0, TAU, 64, Color(colorNow.r, colorNow.g, colorNow.b, aura * 0.65), 3.0, true)

func drawFace() -> void:
	if not faceEnabled or dead:
		return

	var rect := bodySprite.get_rect()
	var center: Vector2 = bodySprite.position + rect.get_center() * bodySprite.scale
	var fw: float = spriteSize.x * faceWidth
	var origin: Vector2 = center + Vector2(faceOffset.x * spriteSize.x, faceOffset.y * spriteSize.y) + faceLag
	
	var col: Color = colorNow.darkened(0.7) 

	var eyeSpacing: float = float(faceNow["eyeSpacing"]) * fw
	var eyeR: float = float(faceNow["eyeRadius"]) * fw
	var eyeOpen: float = float(faceNow["eyeOpen"])
	var eyeHeight: float = float(faceNow["eyeHeight"])
	var eyeStyle: float = float(faceNow["eyeStyle"])
	var eyeY: float = origin.y + float(faceNow["eyeY"]) * fw
	var browAngle: float = float(faceNow["browAngle"])
	var browAlpha: float = float(faceNow["browAlpha"])
	var browY: float = origin.y + float(faceNow["browY"]) * fw
	var mouthW: float = float(faceNow["mouthWidth"]) * fw
	var smile: float = float(faceNow["smile"])
	var mouthOpen: float = float(faceNow["mouthOpen"])
	var mouthY: float = origin.y + float(faceNow["mouthY"]) * fw

	var lineW: float = maxf(eyeR * 0.45, 2.0)
	var blinkScale: float = 1.0 - blinkAmount * 0.92

	for side in [-1.0, 1.0]:
		var sx: float = float(side)
		var eyeCenter := Vector2(origin.x + sx * eyeSpacing, eyeY)

		if eyeOpen > 0.02:
			var lookShift := lookDir * eyeR * 0.55
			faceNode.draw_set_transform(eyeCenter + lookShift, 0.0, Vector2(1.0, maxf(eyeHeight * blinkScale, 0.08)))
			faceNode.draw_circle(Vector2.ZERO, eyeR, Color(col.r, col.g, col.b, col.a * eyeOpen))
			faceNode.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		var closedAmt: float = 1.0 - eyeOpen
		if closedAmt > 0.02:
			var arcR: float = eyeR * 1.25
			var happy: float = clampf(eyeStyle, 0.0, 1.0) * closedAmt
			var sleepy: float = clampf(-eyeStyle, 0.0, 1.0) * closedAmt
			if happy > 0.02:
				faceNode.draw_arc(eyeCenter + Vector2(0.0, arcR * 0.4), arcR, PI, TAU, 14, Color(col.r, col.g, col.b, col.a * happy), lineW, true)
			if sleepy > 0.02:
				faceNode.draw_arc(eyeCenter - Vector2(0.0, arcR * 0.4), arcR, 0.0, PI, 14, Color(col.r, col.g, col.b, col.a * sleepy), lineW, true)

		if browAlpha > 0.02:
			var browInner := Vector2(origin.x + sx * (eyeSpacing - eyeR * 0.8), eyeY - eyeR * 1.2)
			var browOuter := Vector2(origin.x + sx * (eyeSpacing + eyeR * 1.0), eyeY - eyeR * 2.0)
			
			var mid := (browInner + browOuter) / 2.0
			var b_len := browInner.distance_to(browOuter)
			var dir := (browOuter - browInner).normalized()
			var rotated_dir := dir.rotated(sx * browAngle)
			
			var final_inner := mid - rotated_dir * (b_len * 0.5)
			var final_outer := mid + rotated_dir * (b_len * 0.5)
			
			var brow_curve := PackedVector2Array()
			var steps_brow: int = 6
			for i in steps_brow + 1:
				var t: float = float(i) / float(steps_brow)
				var p := final_inner.lerp(final_outer, t)
				p.y -= sin(t * PI) * (eyeR * 0.4)
				brow_curve.append(p)
				
			faceNode.draw_polyline(brow_curve, Color(col.r, col.g, col.b, col.a * browAlpha), lineW * 1.8, true)

	var curveH: float = fw * 0.12
	var steps: int = 14
	var upper := PackedVector2Array()
	for i in steps + 1:
		var t: float = float(i) / float(steps) * 2.0 - 1.0
		var y_offset = sin(t * PI / 2.0) * smile * curveH
		upper.append(Vector2(origin.x + t * mouthW, mouthY + y_offset))

	if mouthOpen > 0.03:
		var poly := PackedVector2Array()
		for p in upper:
			poly.append(p)
		for i in range(steps, -1, -1):
			var t: float = float(i) / float(steps) * 2.0 - 1.0
			var y_offset = sin(t * PI / 2.0) * (smile + mouthOpen * 1.6) * curveH
			poly.append(Vector2(origin.x + t * mouthW, mouthY + y_offset))
		faceNode.draw_colored_polygon(poly, Color(col.r, col.g, col.b, col.a * minf(mouthOpen * 1.5, 1.0)))
	else:
		faceNode.draw_polyline(upper, col, lineW * mouthThickness, true)
