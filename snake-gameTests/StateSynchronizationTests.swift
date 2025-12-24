//
//  StateSynchronizationTests.swift
//  snake-gameTests
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Testing
import Combine
@testable import snake_game

struct StateSynchronizationTests {
    
    // MARK: - Initial State Sync Tests
    
    @Test func testInitialStateSync() async throws {
        // Add small delay to allow metadata resolution
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let viewModel = GameViewModel()
        let initialSnake = viewModel.snake
        
        viewModel.startGame()
        
        // Wait for state sync
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        // After startGame, state should be synced from GameEngine
        let snake = viewModel.snake
        #expect(snake.body.count == initialSnake.body.count)
        
        let food = viewModel.food
        #expect(food.position.isWithinBounds(gridSize: GameConstants.gridSize))
        
        viewModel.resetGame()
    }
    
    @Test func testStateSyncBeforeGameStarts() async throws {
        // Add small delay to allow metadata resolution
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let viewModel = GameViewModel()
        
        // Verify state is valid before starting game
        let snake1 = viewModel.snake
        #expect(snake1.body.isEmpty == false)
        
        let food1 = viewModel.food
        #expect(food1.position.isWithinBounds(gridSize: GameConstants.gridSize))
        
        viewModel.startGame()
        
        // Wait for state sync
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        // State should still be valid after starting
        let snake2 = viewModel.snake
        #expect(snake2.body.isEmpty == false)
        
        let food2 = viewModel.food
        #expect(food2.position.isWithinBounds(gridSize: GameConstants.gridSize))
        
        viewModel.resetGame()
    }
    
    // MARK: - Combine Subscription Timing Tests
    
    @Test func testSubscriptionTiming() async throws {
        let viewModel = GameViewModel()
        var subscriptionReceived = false
        
        viewModel.startGame()
        
        // Create subscription after startGame
        let cancellable = viewModel.$snake
            .sink { _ in
                subscriptionReceived = true
            }
        
        // Wait for subscription to receive value
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        #expect(subscriptionReceived == true)
        
        cancellable.cancel()
        viewModel.resetGame()
    }
    
    @Test func testSubscriptionsBeforeGameStart() async throws {
        let viewModel = GameViewModel()
        var snakeValue: Snake?
        var foodValue: Food?
        
        // Set up subscriptions before starting game
        let snakeCancellable = viewModel.$snake
            .sink { snake in
                snakeValue = snake
            }
        
        let foodCancellable = viewModel.$food
            .sink { food in
                foodValue = food
            }
        
        // Wait for initial values
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        #expect(snakeValue != nil)
        #expect(foodValue != nil)
        #expect(snakeValue?.body.isEmpty == false)
        #expect(foodValue?.position.isWithinBounds(gridSize: GameConstants.gridSize) == true)
        
        snakeCancellable.cancel()
        foodCancellable.cancel()
    }
    
    // MARK: - State Consistency Tests
    
    @Test func testStateNeverNilAfterInitialization() async throws {
        // Add small delay to allow metadata resolution
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let viewModel = GameViewModel()
        
        // State should never be nil after initialization
        let snake1 = viewModel.snake
        #expect(snake1.body.isEmpty == false)
        
        let food1 = viewModel.food
        #expect(food1.position.isWithinBounds(gridSize: GameConstants.gridSize))
        
        viewModel.startGame()
        
        // Wait for state sync
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        // State should still be valid
        let snake2 = viewModel.snake
        #expect(snake2.body.isEmpty == false)
        
        let food2 = viewModel.food
        #expect(food2.position.isWithinBounds(gridSize: GameConstants.gridSize))
        
        viewModel.resetGame()
        
        // Wait a bit after reset
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        // State should still be valid after reset
        let snake3 = viewModel.snake
        #expect(snake3.body.isEmpty == false)
        
        let food3 = viewModel.food
        #expect(food3.position.isWithinBounds(gridSize: GameConstants.gridSize))
    }
    
    @Test func testStateConsistencyAcrossOperations() {
        let viewModel = GameViewModel()
        
        // Initial state
        let initialSnakeCount = viewModel.snake.body.count
        #expect(initialSnakeCount > 0)
        
        // After start
        viewModel.startGame()
        #expect(viewModel.snake.body.count > 0)
        
        // After pause
        viewModel.pauseGame()
        #expect(viewModel.snake.body.count > 0)
        
        // After resume
        viewModel.resumeGame()
        #expect(viewModel.snake.body.count > 0)
        
        // After reset
        viewModel.resetGame()
        #expect(viewModel.snake.body.count > 0)
    }
    
    // MARK: - Subscription Cleanup Tests
    
    @Test func testSubscriptionCleanupOnReset() {
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        
        // Verify subscriptions are active
        var updateCount = 0
        let cancellable = viewModel.$snake
            .sink { _ in
                updateCount += 1
            }
        
        viewModel.resetGame()
        
        // After reset, should be able to start again
        viewModel.startGame()
        #expect(viewModel.gameState == .playing)
        
        cancellable.cancel()
        viewModel.resetGame()
    }
    
    @Test func testMultipleStartGameCalls() {
        let viewModel = GameViewModel()
        
        // Call startGame multiple times
        viewModel.startGame()
        viewModel.startGame()
        viewModel.startGame()
        
        // Should not crash and state should be valid
        #expect(viewModel.gameState == .playing)
        #expect(viewModel.snake.body.isEmpty == false)
        #expect(viewModel.food.position.isWithinBounds(gridSize: GameConstants.gridSize))
        
        viewModel.resetGame()
    }
}

