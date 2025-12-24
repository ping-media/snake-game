//
//  GameEngine.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Foundation
import Combine

class GameEngine: ObservableObject {
    @Published var snake: Snake
    @Published var food: Food
    @Published var score: Int = 0
    
    private var gameTimer: Timer?
    private let gridSize: Int
    private let difficulty: Difficulty
    private var onGameOver: (() -> Void)?
    private var isFirstTick = true
    private var isFirstMove = true // Track if this is the first actual move after initialization
    
    init(gridSize: Int, difficulty: Difficulty) {
        self.gridSize = gridSize
        self.difficulty = difficulty
        
        // Initialize snake in center
        let center = gridSize / 2
        let initialPosition = Position(x: center, y: center)
        let initialSnake = Snake(initialPosition: initialPosition)
        self.snake = initialSnake
        
        // Validate initial snake position (non-fatal checks)
        if !initialSnake.head.isWithinBounds(gridSize: gridSize) {
            print("❌ ERROR: Snake head out of bounds at initialization: \(initialSnake.head)")
        }
        if initialSnake.checkSelfCollision() {
            print("❌ ERROR: Snake has self-collision at initialization")
        }
        
        // Ensure snake can move at least once without hitting wall
        let nextHeadPosition = initialSnake.direction.nextPosition(from: initialSnake.head)
        if !nextHeadPosition.isWithinBounds(gridSize: gridSize) {
            print("❌ ERROR: Snake cannot move without hitting wall from position: \(initialSnake.head)")
        }
        
        // Initialize food
        self.food = Food(position: Food.generateRandomPosition(gridSize: gridSize, avoiding: initialSnake))
    }
    
    func start(onGameOver: @escaping () -> Void) {
        print("🎮 GameEngine: start() called")
        self.onGameOver = onGameOver
        stop() // Ensure any existing timer is stopped
        isFirstTick = true // Reset flag for new game
        isFirstMove = true // Reset flag for first move
        
        // Validate snake before starting
        print("🎮 GameEngine: Snake head at \(snake.head), body count: \(snake.body.count)")
        print("🎮 GameEngine: Snake head within bounds: \(snake.head.isWithinBounds(gridSize: gridSize))")
        print("🎮 GameEngine: Snake direction: \(snake.direction)")
        
        // Schedule first tick after a delay, then start repeating timer
        // This ensures initialization is complete before first tick
        DispatchQueue.main.asyncAfter(deadline: .now() + difficulty.speed) { [weak self] in
            guard let self = self else { return }
            // First tick (will be skipped due to isFirstTick flag)
            self.tick()
            // Now start the repeating timer
            self.gameTimer = Timer.scheduledTimer(withTimeInterval: self.difficulty.speed, repeats: true) { [weak self] _ in
                self?.tick()
            }
        }
    }
    
    func stop() {
        gameTimer?.invalidate()
        gameTimer = nil
    }
    
    func resume() {
        print("🎮 GameEngine: resume() called")
        // Resume the timer without resetting game state flags
        // This is different from start() which resets isFirstTick and isFirstMove
        guard onGameOver != nil else {
            print("⚠️ GameEngine: Cannot resume - onGameOver callback not set")
            return
        }
        
        stop() // Ensure any existing timer is stopped
        
        // Start the timer immediately without resetting flags
        // The game should continue from where it was paused
        gameTimer = Timer.scheduledTimer(withTimeInterval: difficulty.speed, repeats: true) { [weak self] _ in
            self?.tick()
        }
        print("✅ GameEngine: Game resumed")
    }
    
    func changeDirection(_ newDirection: Direction) {
        // Prevent 180-degree turns
        if newDirection != snake.direction.opposite {
            snake.direction = newDirection
        }
    }
    
    private func tick() {
        // Safety check: ensure snake is valid before moving
        guard !snake.body.isEmpty else {
            print("⚠️ GameEngine: Snake body is empty, calling gameOver")
            gameOver()
            return
        }
        
        // Skip collision checks on first tick (snake hasn't moved yet)
        if isFirstTick {
            print("✅ GameEngine: Skipping first tick")
            print("   Snake body at start: \(snake.body)")
            print("   Snake head: \(snake.head)")
            isFirstTick = false
            return
        }
        
        // Log state before move
        let headBeforeMove = snake.head
        let bodyBeforeMove = snake.body
        print("🎮 GameEngine: Before move - Head: \(headBeforeMove), Body count: \(bodyBeforeMove.count)")
        
        snake.move()
        
        // Log state after move
        let headAfterMove = snake.head
        let bodyAfterMove = snake.body
        print("🎮 GameEngine: After move - Head: \(headAfterMove), Body: \(bodyAfterMove)")
        
        // Check wall collision
        if !snake.head.isWithinBounds(gridSize: gridSize) {
            print("⚠️ GameEngine: Wall collision detected at \(snake.head)")
            gameOver()
            return
        }
        
        // Skip self-collision check on first move after initialization
        // The first move might place the head where a body segment was, which is expected
        if isFirstMove {
            print("✅ GameEngine: Skipping self-collision check on first move")
            isFirstMove = false
        } else {
            // Check self collision
            if snake.checkSelfCollision() {
                print("⚠️ GameEngine: Self collision detected after move")
                print("   Head position: \(snake.head)")
                print("   Full body: \(snake.body)")
                print("   Body without head: \(Array(snake.body.dropFirst()))")
                gameOver()
                return
            }
        }
        
        // Check food collision
        if snake.head == food.position {
            snake.grow()
            score += 10 * difficulty.scoreMultiplier
            food.position = Food.generateRandomPosition(gridSize: gridSize, avoiding: snake)
        }
    }
    
    private func gameOver() {
        print("🛑 GameEngine: gameOver() called")
        stop()
        onGameOver?()
    }
    
    func reset() {
        stop()
        score = 0
        isFirstTick = true
        isFirstMove = true
        let center = gridSize / 2
        let initialPosition = Position(x: center, y: center)
        snake = Snake(initialPosition: initialPosition)
        food.position = Food.generateRandomPosition(gridSize: gridSize, avoiding: snake)
        
        // Validate reset position
        if !snake.head.isWithinBounds(gridSize: gridSize) {
            print("❌ ERROR: Snake head out of bounds after reset: \(snake.head)")
        }
    }
}

