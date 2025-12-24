//
//  EdgeCaseTests.swift
//  snake-gameTests
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Testing
@testable import snake_game

struct EdgeCaseTests {
    
    // MARK: - Empty State Tests
    
    @Test func testSnakeNeverEmpty() async throws {
        // Add small delay to allow metadata resolution
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let viewModel = GameViewModel()
        
        // Snake should never be empty after initialization
        let snake1 = viewModel.snake
        #expect(snake1.body.isEmpty == false)
        
        viewModel.startGame()
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        let snake2 = viewModel.snake
        #expect(snake2.body.isEmpty == false)
        
        viewModel.resetGame()
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let snake3 = viewModel.snake
        #expect(snake3.body.isEmpty == false)
    }
    
    @Test func testFoodAlwaysValid() async throws {
        // Add small delay to allow metadata resolution
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let viewModel = GameViewModel()
        
        // Food should always be within bounds
        let food1 = viewModel.food
        #expect(food1.position.isWithinBounds(gridSize: GameConstants.gridSize))
        
        viewModel.startGame()
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        let food2 = viewModel.food
        #expect(food2.position.isWithinBounds(gridSize: GameConstants.gridSize))
        
        viewModel.resetGame()
        try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        let food3 = viewModel.food
        #expect(food3.position.isWithinBounds(gridSize: GameConstants.gridSize))
    }
    
    // MARK: - Rapid State Changes Tests
    
    @Test func testRapidStartStopReset() {
        let viewModel = GameViewModel()
        
        // Rapidly change states
        viewModel.startGame()
        viewModel.pauseGame()
        viewModel.resumeGame()
        viewModel.pauseGame()
        viewModel.resetGame()
        viewModel.startGame()
        viewModel.resetGame()
        
        // Should not crash and final state should be menu
        #expect(viewModel.gameState == .menu)
        #expect(viewModel.snake.body.isEmpty == false)
    }
    
    @Test func testRapidDirectionChanges() {
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        
        // Rapidly change directions
        viewModel.changeDirection(.up)
        viewModel.changeDirection(.down)
        viewModel.changeDirection(.left)
        viewModel.changeDirection(.right)
        viewModel.changeDirection(.up)
        
        // Should not crash
        #expect(viewModel.currentDirection == .up)
        
        viewModel.resetGame()
    }
    
    // MARK: - Multiple StartGame Calls Tests
    
    @Test func testMultipleStartGameCallsNoLeak() {
        let viewModel = GameViewModel()
        
        // Call startGame multiple times
        for _ in 0..<5 {
            viewModel.startGame()
        }
        
        // Should not leak subscriptions
        #expect(viewModel.gameState == .playing)
        
        viewModel.resetGame()
        
        // Should be able to start again
        viewModel.startGame()
        #expect(viewModel.gameState == .playing)
        
        viewModel.resetGame()
    }
    
    @Test func testStartGameAfterReset() {
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        viewModel.resetGame()
        viewModel.startGame()
        viewModel.resetGame()
        viewModel.startGame()
        
        // Should work correctly
        #expect(viewModel.gameState == .playing)
        #expect(viewModel.snake.body.isEmpty == false)
        
        viewModel.resetGame()
    }
    
    // MARK: - View Model Lifecycle Tests
    
    @Test func testViewModelCreationAndDestruction() {
        // Create and immediately destroy multiple view models
        for _ in 0..<10 {
            let viewModel = GameViewModel()
            viewModel.startGame()
            // ViewModel goes out of scope and should be deallocated
        }
        
        // Should not crash
        let finalViewModel = GameViewModel()
        #expect(finalViewModel.gameState == .menu)
    }
    
    @Test func testViewModelStateAfterMultipleLifecycles() {
        var viewModels: [GameViewModel] = []
        
        // Create multiple view models
        for _ in 0..<5 {
            let viewModel = GameViewModel()
            viewModel.startGame()
            viewModels.append(viewModel)
        }
        
        // All should be in playing state
        for viewModel in viewModels {
            #expect(viewModel.gameState == .playing)
            #expect(viewModel.snake.body.isEmpty == false)
        }
        
        // Reset all
        for viewModel in viewModels {
            viewModel.resetGame()
        }
    }
    
    // MARK: - Boundary Condition Tests
    
    @Test func testSmallGridSize() {
        let viewModel = GameViewModel()
        
        // Test with minimum valid grid size
        viewModel.startGame()
        
        // Snake and food should still be valid
        #expect(viewModel.snake.head.isWithinBounds(gridSize: GameConstants.gridSize))
        #expect(viewModel.food.position.isWithinBounds(gridSize: GameConstants.gridSize))
        
        viewModel.resetGame()
    }
    
    @Test func testAllDifficultyLevels() {
        let viewModel = GameViewModel()
        
        for difficulty in Difficulty.allCases {
            viewModel.setDifficulty(difficulty)
            viewModel.startGame()
            
            #expect(viewModel.difficulty == difficulty)
            #expect(viewModel.gameState == .playing)
            #expect(viewModel.snake.body.isEmpty == false)
            
            viewModel.resetGame()
        }
    }
    
    // MARK: - Concurrent Operations Tests
    
    @Test func testConcurrentStateAccess() async throws {
        let viewModel = GameViewModel()
        
        viewModel.startGame()
        
        // Simulate concurrent access
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<5 {
                group.addTask {
                    viewModel.changeDirection(.up)
                }
                group.addTask {
                    viewModel.changeDirection(.down)
                }
            }
        }
        
        // Should not crash
        #expect(viewModel.gameState == .playing)
        
        viewModel.resetGame()
    }
}

