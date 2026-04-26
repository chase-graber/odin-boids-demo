package main

import rl "vendor:raylib"

MAX_SPEED :: 10
SIZE :: 10
MAX_FORCE :: 0.2

Boid :: struct {
	position, velocity, acceleration: vec2,
	rotation:                         f32,
}

create_boid :: proc(position: vec2, rotation: f32) -> Boid {
	return {position = position, rotation = rotation}
}

check_edges :: proc(boid: ^Boid) {
	if boid.position.x < -SIZE do boid.position.x = WINDOW_WIDTH + SIZE
	else if boid.position.x > WINDOW_WIDTH + SIZE do boid.position.x = -SIZE

	if boid.position.y < -SIZE do boid.position.y = WINDOW_HEIGHT + SIZE
	else if boid.position.y > WINDOW_HEIGHT + SIZE do boid.position.y = -SIZE
}

alignment :: proc(boid: ^Boid, boids: []Boid) -> vec2 {
	radius: f32 : 25
	steering: vec2
	total: f32

	for i in 0 ..< MAX_BOIDS {
		if rl.Vector2Distance(boid.position, boids[i].position) < radius &&
		   boid.position != boids[i].position {
			steering += boids[i].position
			total += 1
		}
	}

	if total > 0 {
		steering /= total
		steering = rl.Vector2Normalize(steering) * MAX_SPEED
		steering -= boid.velocity
		steering = rl.Vector2ClampValue(steering, 0, MAX_FORCE)
	}

	return steering
}

separation :: proc(boid: ^Boid, boids: []Boid) -> vec2 {
	radius: f32 : 100
	steering: vec2
	total: f32

	for i in 0 ..< MAX_BOIDS {
		dist := rl.Vector2Distance(boid.position, boids[i].position)
		if dist < radius && boid.position != boids[i].position {
			diff := (boid.position - boids[i].position) / (dist * dist)

			steering += diff
			total += 1
		}
	}

	if total > 0 {
		steering /= total
		steering = rl.Vector2Normalize(steering) * MAX_SPEED
		steering -= boid.velocity
		steering = rl.Vector2ClampValue(steering, 0, MAX_FORCE)
	}

	return steering
}

cohesion :: proc(boid: ^Boid, boids: []Boid) -> vec2 {
	radius: f32 : 100
	steering: vec2
	total: f32

	for i in 0 ..< MAX_BOIDS {
		if rl.Vector2Distance(boid.position, boids[i].position) < radius &&
		   boid.position != boids[i].position {
			steering += boids[i].position
			total += 1
		}
	}

	if total > 0 {
		steering /= total
		steering -= boid.position
		steering = rl.Vector2Normalize(steering) * MAX_SPEED
		steering -= boid.velocity
		steering = rl.Vector2ClampValue(steering, 0, MAX_FORCE)
	}

	return steering
}

update :: proc(boid: ^Boid, boids: []Boid) {
	check_edges(boid)

	boid.acceleration += alignment(boid, boids) + separation(boid, boids) + cohesion(boid, boids)

	boid.velocity += boid.acceleration
	boid.velocity = rl.Vector2ClampValue(boid.velocity, 0, MAX_SPEED)
	boid.position += boid.velocity
	boid.acceleration = {}

	boid.rotation = rl.Vector2Angle({1, 0}, boid.velocity) * rl.RAD2DEG
}
