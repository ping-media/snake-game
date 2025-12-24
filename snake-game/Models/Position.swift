//
//  Position.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Foundation

struct Position: Equatable, Hashable {
    let x: Int
    let y: Int
    
    func isWithinBounds(gridSize: Int) -> Bool {
        return x >= 0 && x < gridSize && y >= 0 && y < gridSize
    }
}

