package main

import rl "vendor:raylib"

WINDOW_WIDTH :: 1280
WINDOW_HEIGHT :: 720
MAX_BOIDS :: 300

create_boids :: proc() -> []Boid {
	@(static) arr: [MAX_BOIDS]Boid
	for i in 0 ..< MAX_BOIDS {
		arr[i] = create_boid(
			{f32(rl.GetRandomValue(0, WINDOW_WIDTH)), f32(rl.GetRandomValue(0, WINDOW_HEIGHT))},
			f32(rl.GetRandomValue(0, 359)),
		)
	}
	return arr[:]
}

main :: proc() {
	rl.SetTraceLogLevel(.WARNING | .ERROR | .FATAL)

	rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, "Odin Boids Simulation")
	defer rl.CloseWindow()

	// rl.SetTargetFPS(60)

	boids := create_boids()

	for !rl.WindowShouldClose() {
		for &boid in boids do update(&boid, boids)

		rl.BeginDrawing()
		defer rl.EndDrawing()

		rl.ClearBackground(rl.RAYWHITE)
		for boid in boids do rl.DrawPolyLines(boid.position, 3, SIZE, boid.rotation, rl.BLACK)
		rl.DrawFPS(10, 10)
	}
}
