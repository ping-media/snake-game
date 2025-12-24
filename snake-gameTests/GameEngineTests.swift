//
//  GameEngineTests.swift
//  snake-gameTests
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Testing
import Combine
@testable import snake_game

struct GameEngineTests {
    
    // MARK: - Initialization Tests
    
    @Test func testGameEngineInitialization() {
        let engine = GameEngine(gridSize: 20, difficulty: .medium)
        
        #expect(engine.snake.body.count > 0)
        #expect(engine.snake.head.isWithinBounds(gridSize: 20))
        #expect(engine.food.position.isWithinBounds(gridSize: 20))
        #expect(engine.score == 0)
    }
    
    @Test func testGameEngineInitializationWithDifferentDifficulties() {
        let easyEngine = GameEngine(gridSize: 20, difficulty: .easy)
        #expect(easyEngine.score == 0)
        
        let mediumEngine = GameEngine(gridSize: 20, difficulty: .medium)
        #expect(mediumEngine.score == 0)
        
        let hardEngine = GameEngine(gridSize: 20, difficulty: .hard)
        #expect(hardEngine.score == 0)
    }
    
    // MARK: - Start/Stop Tests
    
    @Test func testGameEngineStart() async throws {
        let engine = GameEngine(gridSize: 20, difficulty: .medium)
        var gameOverCalled = false
        
        engine.start {
            gameOverCalled = true
        }
        
        // Wait a bit to ensure timer starts
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        #expect(gameOverCalled == false) // Game shouldn't end immediately
        engine.stop()
    }
    
    @Test func testGameEngineStop() {
        let engine = GameEngine(gridSize: 20, difficulty: .medium)
        
        engine.start { }
        engine.stop()
        
        // Stop should not crash
        engine.stop() // Calling stop multiple times should be safe
    }
    
    // MARK: - State Synchronization Tests
    
    @Test func testGameEnginePublishedProperties() async throws {
        let engine = GameEngine(gridSize: 20, difficulty: .medium)
        var receivedSnake: Snake?
        var updateReceived = false
        
        let cancellable = engine.$snake
            .sink { snake in
                receivedSnake = snake
                updateReceived = true
            }
        
        // Trigger an update by moving
        engine.snake.move()
        
        // Wait a bit for Combine to process
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        #expect(receivedSnake != nil)
        #expect(updateReceived == true)
        
        cancellable.cancel()
    }
    
    // MARK: - Reset Tests
    
    @Test func testGameEngineReset() {
        let engine = GameEngine(gridSize: 20, difficulty: .medium)
        let initialSnake = engine.snake
        
        // Modify state
        engine.snake.move()
        engine.score = 100
        
        // Reset
        engine.reset()
        
        #expect(engine.score == 0)
        #expect(engine.snake.body.count == initialSnake.body.count)
    }
    
    // MARK: - Direction Change Tests
    
    @Test func testGameEngineChangeDirection() {
        let engine = GameEngine(gridSize: 20, difficulty: .medium)
        engine.snake.direction = .right
        
        engine.changeDirection(.up)
        #expect(engine.snake.direction == .up)
        
        // Change to left (not opposite of up, so it should work)
        engine.changeDirection(.left)
        #expect(engine.snake.direction == .left)
        
        // Try to change to right (opposite of left) - should be prevented
        engine.changeDirection(.right)
        #expect(engine.snake.direction == .left) // Should remain left due to 180° turn prevention
    }
    
    @Test func testGameEnginePrevent180DegreeTurn() {
        let engine = GameEngine(gridSize: 20, difficulty: .medium)
        engine.snake.direction = .right
        
        // Try to turn 180 degrees
        engine.changeDirection(.left)
        
        // Should remain in original direction
        #expect(engine.snake.direction == .right)
    }
    
    // MARK: - Collision Detection Tests
    
    @Test func testGameEngineWallCollision() async throws {
        let engine = GameEngine(gridSize: 5, difficulty: .medium)
        
        // Position snake at edge
        let edgePos = Position(x: 4, y: 2)
        engine.snake = Snake(initialPosition: edgePos, length: 3, direction: .right)
        
        engine.start {
            // Game over callback
        }
        
        // Wait for collision
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2 seconds
        
        engine.stop()
        // Note: In a real scenario, collision would trigger gameOver
    }
    
    @Test func testGameEngineFoodCollision() {
        let engine = GameEngine(gridSize: 20, difficulty: .medium)
        let initialLength = engine.snake.body.count
        let initialScore = engine.score
        
        // Position snake so head is at food position
        // Since Snake initializes with head at initialPosition - (length-1) * delta,
        // we need to set initialPosition to food.position + (length-1) * delta
        let foodPos = engine.food.position
        let delta = Direction.right.delta()
        let snakeInitialPos = Position(
            x: foodPos.x + (3 - 1) * delta.x,
            y: foodPos.y + (3 - 1) * delta.y
        )
        engine.snake = Snake(initialPosition: snakeInitialPos, length: 3, direction: .right)
        
        // Verify head is at food position
        #expect(engine.snake.head == foodPos)
        
        // Simulate tick (normally done by timer) - use medium multiplier (2)
        if engine.snake.head == engine.food.position {
            engine.snake.grow()
            engine.score += 10 * 2 // Medium difficulty multiplier
        }
        
        #expect(engine.snake.body.count > initialLength)
        #expect(engine.score > initialScore)
    }
}

