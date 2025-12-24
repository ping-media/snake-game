//
//  GameViewModelTests.swift
//  snake-gameTests
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Testing
import Combine
@testable import snake_game

struct GameViewModelTests {
    
    // MARK: - Initialization Tests
    
    @Test func testGameViewModelInitialization() async throws {
        // Add small delay to allow metadata resolution
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let viewModel = GameViewModel()
        
        // Access properties one at a time with defensive checks
        let gameState = viewModel.gameState
        #expect(gameState == .menu)
        
        let score = viewModel.score
        #expect(score == 0)
        
        let snake = viewModel.snake
        #expect(snake.body.count > 0)
        
        let food = viewModel.food
        #expect(food.position.isWithinBounds(gridSize: GameConstants.gridSize))
        
        let currentDirection = viewModel.currentDirection
        #expect(currentDirection == .right)
        
        let difficulty = viewModel.difficulty
        #expect(difficulty == .medium)
    }
    
    @Test func testGameViewModelInitialStateValid() async throws {
        // Add small delay to allow metadata resolution
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let viewModel = GameViewModel()
        
        // Access properties with defensive checks
        let snake = viewModel.snake
        #expect(snake.body.isEmpty == false)
        #expect(snake.head.isWithinBounds(gridSize: GameConstants.gridSize))
        
        let food = viewModel.food
        #expect(food.position.isWithinBounds(gridSize: GameConstants.gridSize))
    }
    
    // MARK: - Start Game Tests
    
    @Test func testStartGame() async throws {
        // Add small delay to allow metadata resolution
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        
        // Wait a bit for state to sync
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        let gameState = viewModel.gameState
        #expect(gameState == .playing)
        
        let score = viewModel.score
        #expect(score == 0)
        
        viewModel.resetGame()
    }
    
    @Test func testStartGameCreatesGameEngine() async throws {
        // Add small delay to allow metadata resolution
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        
        // Wait for state sync
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        // After startGame, state should be synced from engine
        let snake = viewModel.snake
        #expect(snake.body.count > 0)
        
        let food = viewModel.food
        #expect(food.position.isWithinBounds(gridSize: GameConstants.gridSize))
        
        viewModel.resetGame()
    }
    
    @Test func testStartGameSyncsInitialState() async throws {
        // Add small delay to allow metadata resolution
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let viewModel = GameViewModel()
        let initialSnake = viewModel.snake
        
        viewModel.startGame()
        
        // Wait for state sync
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        // State should be synced from GameEngine
        let snake = viewModel.snake
        #expect(snake.body.count == initialSnake.body.count)
        
        viewModel.resetGame()
    }
    
    // MARK: - Combine Subscription Tests
    
    @Test func testCombineSubscriptionsEstablished() async throws {
        let viewModel = GameViewModel()
        var snakeUpdates = 0
        var foodUpdates = 0
        var scoreUpdates = 0
        
        viewModel.startGame()
        
        // Create test subscriptions to verify Combine is working
        let snakeCancellable = viewModel.$snake
            .sink { _ in snakeUpdates += 1 }
        
        let foodCancellable = viewModel.$food
            .sink { _ in foodUpdates += 1 }
        
        let scoreCancellable = viewModel.$score
            .sink { _ in scoreUpdates += 1 }
        
        // Wait a bit for subscriptions to initialize
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // Subscriptions should have received initial values
        #expect(snakeUpdates > 0)
        #expect(foodUpdates > 0)
        #expect(scoreUpdates > 0)
        
        snakeCancellable.cancel()
        foodCancellable.cancel()
        scoreCancellable.cancel()
        
        viewModel.resetGame()
    }
    
    // MARK: - State Synchronization Tests
    
    @Test func testStateSynchronization() async throws {
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        
        // Wait for initial sync
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        // Verify state is consistent
        #expect(viewModel.snake.body.isEmpty == false)
        #expect(viewModel.food.position.isWithinBounds(gridSize: GameConstants.gridSize))
        
        viewModel.resetGame()
    }
    
    // MARK: - Pause/Resume Tests
    
    @Test func testPauseGame() {
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        #expect(viewModel.gameState == .playing)
        
        viewModel.pauseGame()
        #expect(viewModel.gameState == .paused)
    }
    
    @Test func testResumeGame() {
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        viewModel.pauseGame()
        #expect(viewModel.gameState == .paused)
        
        viewModel.resumeGame()
        #expect(viewModel.gameState == .playing)
    }
    
    // MARK: - Reset Game Tests
    
    @Test func testResetGame() {
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        viewModel.score = 100
        
        viewModel.resetGame()
        
        #expect(viewModel.gameState == .menu)
        #expect(viewModel.score == 0)
        #expect(viewModel.snake.body.count > 0)
    }
    
    @Test func testResetGameClearsSubscriptions() {
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        viewModel.resetGame()
        
        // After reset, should be able to start again without issues
        viewModel.startGame()
        #expect(viewModel.gameState == .playing)
        
        viewModel.resetGame()
    }
    
    // MARK: - Direction Change Tests
    
    @Test func testChangeDirection() {
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        viewModel.changeDirection(.up)
        
        #expect(viewModel.currentDirection == .up)
    }
    
    @Test func testChangeDirectionPrevents180DegreeTurn() {
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        viewModel.changeDirection(.right)
        #expect(viewModel.currentDirection == .right)
        
        // Try to turn 180 degrees
        viewModel.changeDirection(.left)
        #expect(viewModel.currentDirection == .right) // Should remain right
        
        viewModel.resetGame()
    }
    
    // MARK: - Difficulty Tests
    
    @Test func testSetDifficulty() {
        let viewModel = GameViewModel()
        
        viewModel.setDifficulty(.easy)
        #expect(viewModel.difficulty == .easy)
        
        viewModel.setDifficulty(.hard)
        #expect(viewModel.difficulty == .hard)
    }
}

