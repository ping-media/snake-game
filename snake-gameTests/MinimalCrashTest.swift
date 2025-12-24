//
//  MinimalCrashTest.swift
//  snake-gameTests
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Testing
@testable import snake_game

struct MinimalCrashTest {
    
    // Test basic model creation without accessing @Published properties
    @Test func testBasicModelCreation() {
        let position = Position(x: 10, y: 10)
        #expect(position.x == 10)
        #expect(position.y == 10)
    }
    
    @Test func testSnakeCreation() {
        let position = Position(x: 10, y: 10)
        let snake = Snake(initialPosition: position, length: 3, direction: .right)
        #expect(snake.body.count == 3)
    }
    
    @Test func testFoodCreation() {
        let position = Position(x: 5, y: 5)
        let food = Food(position: position)
        #expect(food.position == position)
    }
    
    @Test func testGameEngineCreation() {
        // Test GameEngine creation without accessing properties immediately
        let engine = GameEngine(gridSize: 20, difficulty: .medium)
        
        // Access properties with defensive checks
        let snakeBodyCount = engine.snake.body.count
        #expect(snakeBodyCount > 0)
        
        let foodPosition = engine.food.position
        #expect(foodPosition.isWithinBounds(gridSize: 20))
    }
    
    @Test func testGameViewModelCreationDelayed() async throws {
        // Add a small delay before accessing properties
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let viewModel = GameViewModel()
        
        // Access properties one at a time with defensive checks
        let gameState = viewModel.gameState
        #expect(gameState == .menu)
        
        let score = viewModel.score
        #expect(score == 0)
        
        // Access snake carefully
        let snake = viewModel.snake
        #expect(snake.body.count > 0)
        
        // Access food carefully
        let food = viewModel.food
        #expect(food.position.isWithinBounds(gridSize: GameConstants.gridSize))
    }
}

