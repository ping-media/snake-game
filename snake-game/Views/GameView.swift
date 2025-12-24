//
//  GameView.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import SwiftUI

struct GameView: View {
    @ObservedObject var viewModel: GameViewModel
    @Environment(\.dismiss) var dismiss
    @State private var dragStart: CGPoint?
    @State private var currentSnake: Snake?
    @State private var currentFood: Food?
    
    var body: some View {
        // Use local state to avoid metadata issues during body evaluation
        if let safeSnake = currentSnake, let safeFood = currentFood {
            gameContent(snake: safeSnake, food: safeFood)
        } else {
            Color(GameColors.backgroundColor)
                .ignoresSafeArea()
                .onAppear {
                    currentSnake = viewModel.snake
                    currentFood = viewModel.food
                }
        }
    }
    
    @ViewBuilder
    private func gameContent(snake: Snake, food: Food) -> some View {
        ZStack {
            GeometryReader { geometry in
                // Calculate available space for game board (square, above controls)
                let availableWidth = geometry.size.width
                let availableHeight = geometry.size.height
                let controlsHeight: CGFloat = 200 // Approximate height for controls area
                let topUISpace: CGFloat = 80 // Space for score and pause button
                
                // Calculate square game board size
                // Use the smaller of: available width or (available height - controls - top UI)
                let gameBoardSize = min(availableWidth, availableHeight - controlsHeight - topUISpace)
                
                VStack(spacing: 0) {
                    // Top UI
                    HStack {
                        // Score
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Score")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                            Text("\(viewModel.score)")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                        
                        // Pause Button
                        if viewModel.gameState == .playing {
                            Button(action: {
                                viewModel.pauseGame()
                                HapticFeedback.impact(style: .medium)
                            }) {
                                Image(systemName: "pause.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.primary)
                                    .frame(width: 44, height: 44)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(12)
                            }
                            .buttonStyle(.plain)
                        } else if viewModel.gameState == .paused {
                            Button(action: {
                                viewModel.resumeGame()
                                HapticFeedback.impact(style: .medium)
                            }) {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.primary)
                                    .frame(width: 44, height: 44)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(12)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .frame(height: topUISpace)
                    
                    // Game Board (square, constrained size)
                    GameBoardView(
                        snake: snake,
                        food: food,
                        gridSize: GameConstants.gridSize
                    )
                    .frame(width: gameBoardSize, height: gameBoardSize)
                    .frame(maxWidth: .infinity) // Center horizontally
                    
                    Spacer()
                    
                    // Controls
                    ControlsView { direction in
                        viewModel.changeDirection(direction)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(GameColors.backgroundColor)
            }
            
            // Paused Overlay - Removed since play button already indicates paused state
            
            // Game Over Overlay
            if viewModel.gameState == .gameOver {
                GameOverView(
                    score: viewModel.score,
                    highScore: viewModel.highScore,
                    onRestart: {
                        viewModel.resetGame()
                        viewModel.startGame()
                        // Start game loop after a brief delay
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            viewModel.startGameLoop()
                        }
                    },
                    onMenu: {
                        viewModel.resetGame()
                        dismiss()
                    }
                )
            }
        }
        .gesture(
            DragGesture(minimumDistance: 20)
                .onChanged { value in
                    if dragStart == nil {
                        dragStart = value.startLocation
                    }
                }
                .onEnded { value in
                    guard let start = dragStart else { return }
                    let deltaX = value.location.x - start.x
                    let deltaY = value.location.y - start.y
                    
                    let absX = abs(deltaX)
                    let absY = abs(deltaY)
                    
                    if absX > absY {
                        // Horizontal swipe
                        viewModel.changeDirection(deltaX > 0 ? .right : .left)
                    } else {
                        // Vertical swipe
                        viewModel.changeDirection(deltaY > 0 ? .down : .up)
                    }
                    
                    dragStart = nil
                }
        )
        .onAppear {
            // Initialize local state with a small delay to allow metadata resolution
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
                currentSnake = viewModel.snake
                currentFood = viewModel.food
                
                // Start the game loop only when view is ready
                // This ensures the view is fully rendered before the timer starts
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    viewModel.startGameLoop()
                }
            }
        }
        .onChange(of: viewModel.snake) { _, newSnake in
            currentSnake = newSnake
        }
        .onChange(of: viewModel.food) { _, newFood in
            currentFood = newFood
        }
    }
}

#Preview {
    GameView(viewModel: GameViewModel())
}

