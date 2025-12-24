//
//  Food.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Foundation

struct Food: Equatable {
    var position: Position
    
    // Explicit Equatable implementation to avoid metadata issues
    static func == (lhs: Food, rhs: Food) -> Bool {
        return lhs.position == rhs.position
    }
    
    static func generateRandomPosition(gridSize: Int, avoiding snake: Snake) -> Position {
        var position: Position
        repeat {
            position = Position(
                x: Int.random(in: 0..<gridSize),
                y: Int.random(in: 0..<gridSize)
            )
        } while snake.contains(position)
        return position
    }
}

