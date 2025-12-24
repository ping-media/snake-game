//
//  GameState.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Foundation

enum GameState {
    case menu
    case playing
    case paused
    case gameOver
}

enum Difficulty: String, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var speed: TimeInterval {
        switch self {
        case .easy: return 0.15
        case .medium: return 0.10
        case .hard: return 0.07
        }
    }
    
    var scoreMultiplier: Int {
        switch self {
        case .easy: return 1
        case .medium: return 2
        case .hard: return 3
        }
    }
}

