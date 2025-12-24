//
//  Direction.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Foundation

enum Direction: CaseIterable, Equatable {
    case up
    case down
    case left
    case right
    
    var opposite: Direction {
        switch self {
        case .up: return .down
        case .down: return .up
        case .left: return .right
        case .right: return .left
        }
    }
    
    func delta() -> (x: Int, y: Int) {
        switch self {
        case .up: return (0, -1)
        case .down: return (0, 1)
        case .left: return (-1, 0)
        case .right: return (1, 0)
        }
    }
    
    func nextPosition(from position: Position) -> Position {
        let delta = self.delta()
        return Position(x: position.x + delta.x, y: position.y + delta.y)
    }
}

