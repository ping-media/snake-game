//
//  GameBoardView.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import SwiftUI

struct GameBoardView: View {
    let snake: Snake
    let food: Food
    let gridSize: Int
    @State private var foodScale: CGFloat = 1.0
    
    var body: some View {
        GeometryReader { geometry in
            let cellSize = min(geometry.size.width, geometry.size.height) / CGFloat(gridSize)
            
            ZStack {
                // Background
                GameColors.backgroundColor
                
                // Optional: Grid lines
                Path { path in
                    for i in 0...gridSize {
                        // Vertical lines
                        path.move(to: CGPoint(x: CGFloat(i) * cellSize, y: 0))
                        path.addLine(to: CGPoint(x: CGFloat(i) * cellSize, y: geometry.size.height))
                        
                        // Horizontal lines
                        path.move(to: CGPoint(x: 0, y: CGFloat(i) * cellSize))
                        path.addLine(to: CGPoint(x: geometry.size.width, y: CGFloat(i) * cellSize))
                    }
                }
                .stroke(GameColors.gridLineColor, lineWidth: 0.5)
                
                // Food
                Circle()
                    .fill(GameColors.foodColor)
                    .frame(width: cellSize * 0.8, height: cellSize * 0.8)
                    .scaleEffect(foodScale)
                    .position(
                        x: CGFloat(food.position.x) * cellSize + cellSize / 2,
                        y: CGFloat(food.position.y) * cellSize + cellSize / 2
                    )
                    .animation(.easeInOut(duration: 0.2), value: food.position)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                            foodScale = 1.15
                        }
                    }
                
                // Snake
                ForEach(Array(snake.body.enumerated()), id: \.offset) { index, position in
                    RoundedRectangle(cornerRadius: cellSize * 0.2)
                        .fill(GameColors.snakeColor)
                        .frame(width: cellSize * 0.9, height: cellSize * 0.9)
                        .position(
                            x: CGFloat(position.x) * cellSize + cellSize / 2,
                            y: CGFloat(position.y) * cellSize + cellSize / 2
                        )
                        .opacity(index == 0 ? 1.0 : 0.8) // Head is fully opaque
                        .animation(.easeInOut(duration: 0.1), value: position)
                }
            }
        }
    }
}

#Preview {
    let center = 10
    let snake = Snake(initialPosition: Position(x: center, y: center))
    let food = Food(position: Position(x: 15, y: 15))
    
    return GameBoardView(snake: snake, food: food, gridSize: 20)
        .frame(width: 400, height: 400)
}

