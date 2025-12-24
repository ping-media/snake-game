//
//  GameViewModel.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Foundation
import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    @Published var gameState: GameState = .menu
    @Published var score: Int = 0
    @Published var snake: Snake
    @Published var food: Food
    @Published var currentDirection: Direction = .right
    @Published var difficulty: Difficulty = .medium
    @Published var highScore: Int = 0
    
    private var gameEngine: GameEngine?
    private let persistenceManager = PersistenceManager.shared
    private let gridSize = GameConstants.gridSize
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        let center = gridSize / 2
        let initialPosition = Position(x: center, y: center)
        let initialSnake = Snake(initialPosition: initialPosition)
        self.snake = initialSnake
        self.food = Food(position: Food.generateRandomPosition(gridSize: gridSize, avoiding: initialSnake))
        loadHighScore()
    }
    
    func startGame() {
        print("🎮 GameViewModel: startGame() called")
        // Clean up any existing game engine
        gameEngine?.stop()
        cancellables.removeAll()
        
        gameState = .playing
        score = 0
        
        gameEngine = GameEngine(gridSize: gridSize, difficulty: difficulty)
        print("🎮 GameViewModel: GameEngine created")
        
        // Sync initial state from game engine
        if let engine = gameEngine {
            snake = engine.snake
            food = engine.food
            score = engine.score
        }
        
        // Bind game engine updates to view model using sink instead of assign
        gameEngine?.$snake
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newSnake in
                self?.snake = newSnake
            }
            .store(in: &cancellables)
        
        gameEngine?.$food
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newFood in
                self?.food = newFood
            }
            .store(in: &cancellables)
        
        gameEngine?.$score
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newScore in
                self?.score = newScore
            }
            .store(in: &cancellables)
        
        // Don't start the timer here - wait for view to be ready
        // Timer will be started in startGameLoop() when view is ready
    }
    
    func startGameLoop() {
        print("🎮 GameViewModel: startGameLoop() called")
        // Validate game state before starting
        guard gameState == .playing else {
            print("⚠️ GameViewModel: Cannot start game loop - gameState is \(gameState)")
            return
        }
        
        guard let engine = gameEngine else {
            print("⚠️ GameViewModel: Cannot start game loop - gameEngine is nil")
            return
        }
        
        // Now start the actual game timer
        engine.start { [weak self] in
            DispatchQueue.main.async {
                self?.gameOver()
            }
        }
        print("✅ GameViewModel: Game loop started")
    }
    
    func pauseGame() {
        gameState = .paused
        gameEngine?.stop()
    }
    
    func resumeGame() {
        guard gameState == .paused else {
            print("⚠️ GameViewModel: Cannot resume - gameState is \(gameState)")
            return
        }
        gameState = .playing
        // Use resume() instead of start() to avoid resetting game state flags
        gameEngine?.resume()
    }
    
    func gameOver() {
        print("🛑 GameViewModel: gameOver() called, current score: \(score)")
        gameState = .gameOver
        gameEngine?.stop()
        
        // Check for new high score
        if score > highScore {
            highScore = score
            persistenceManager.saveHighScore(score, for: difficulty)
            HapticFeedback.notification(type: .success)
        } else {
            HapticFeedback.notification(type: .error)
        }
    }
    
    func changeDirection(_ newDirection: Direction) {
        guard gameState == .playing else { return }
        
        // Prevent 180-degree turns
        if newDirection != currentDirection.opposite {
            currentDirection = newDirection
            gameEngine?.changeDirection(newDirection)
            HapticFeedback.impact(style: .light)
        }
    }
    
    func resetGame() {
        gameEngine?.stop()
        gameEngine?.reset()
        cancellables.removeAll()
        gameEngine = nil
        gameState = .menu
        score = 0
        
        let center = gridSize / 2
        let initialPosition = Position(x: center, y: center)
        snake = Snake(initialPosition: initialPosition)
        food.position = Food.generateRandomPosition(gridSize: gridSize, avoiding: snake)
        currentDirection = .right
    }
    
    func setDifficulty(_ newDifficulty: Difficulty) {
        difficulty = newDifficulty
        loadHighScore()
    }
    
    private func loadHighScore() {
        highScore = persistenceManager.getHighScore(for: difficulty)
    }
}

