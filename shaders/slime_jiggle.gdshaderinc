uniform vec2 playerPos = vec2(0.0);
uniform float dentRadius = 300.0;
uniform float dentSoftness = 0.9;
uniform float dentPull = 0.15;
uniform float waveRadius = 500.0;
uniform float impactDirection = 1.0;
uniform float maxDepth = 80.0;
uniform float press = 0.0;
uniform float strength = 0.0;
uniform float wavePhase = 0.0;
uniform float push = 25.0;

uniform sampler2D cellData : filter_nearest;
uniform sampler2D reachData : filter_nearest;
uniform vec2 gridOrigin = vec2(0.0);
uniform vec2 cellSize = vec2(100.0);
uniform ivec2 gridMin = ivec2(0);
uniform ivec2 gridSize = ivec2(0);
uniform float edgeLock = 1.0;

float cornerWeight(vec2 world) {
	vec2 q = (world - gridOrigin) / cellSize;
	ivec2 g = ivec2(round(q));
	float w = 1.0;
	float reach = 0.0;
	bool touchesStatic = false;
	bool hasJiggly = false;
	for (int dy = -1; dy <= 0; dy++) {
		for (int dx = -1; dx <= 0; dx++) {
			ivec2 c = g + ivec2(dx, dy) - gridMin;
			if (c.x < 0 || c.y < 0 || c.x >= gridSize.x || c.y >= gridSize.y) {
				continue;
			}
			vec2 d = texelFetch(cellData, c, 0).rg;
			if (d.g > 0.5) {
				if (d.r < 0.01) {
					touchesStatic = true;
				} else {
					hasJiggly = true;
					w = min(w, d.r);
					reach = max(reach, texelFetch(reachData, c, 0).r);
				}
			}
		}
	}
	if (!hasJiggly) {
		return 0.0;
	}
	if (touchesStatic) {
		return w * reach * (1.0 - edgeLock);
	}
	return w * reach;
}

vec2 jiggleOffset(vec2 world) {
	vec2 offset = vec2(0.0);
	float w = cornerWeight(world);
	vec2 toVert = world - playerPos;
	float dist = length(toVert);
	// Compress the contact patch and displace its shoulders outward.
	float radius = max(dentRadius, 1.0);
	float r = dist / radius;
	float core = pow(1.0 - smoothstep(0.0, 1.0, r), dentSoftness);
	float shoulder = smoothstep(0.15, 0.7, r) * (1.0 - smoothstep(0.7, 1.4, r));
	offset.x = press * dentPull * (toVert.x / radius) * (core + shoulder);
	float dent = press * (core - 0.32 * shoulder);

	// The wave arrives later at distant corners and fades toward the edge.
	float phase = wavePhase - dist * 0.013;
	float front = smoothstep(0.0, 1.0, phase);
	float falloff = 1.0 - smoothstep(0.0, waveRadius, dist);
	float wave = -sin(phase) * front * falloff * smoothstep(0.0, 0.5, r);
	offset.y = impactDirection * clamp(dent + wave * strength * push, -maxDepth, maxDepth);
	return offset * w;
}
