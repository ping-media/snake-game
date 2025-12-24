//
//  Snake.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Foundation

struct Snake: Equatable {
    var body: [Position] // Head is at index 0
    var direction: Direction
    
    // Explicit Equatable implementation to avoid metadata issues
    static func == (lhs: Snake, rhs: Snake) -> Bool {
        return lhs.body == rhs.body && lhs.direction == rhs.direction
    }
    
    init(initialPosition: Position, length: Int = 3, direction: Direction = .right) {
        self.direction = direction
        self.body = []
        
        // Initialize snake body horizontally
        for i in 0..<length {
            let delta = direction.delta()
            let pos = Position(
                x: initialPosition.x - (length - 1 - i) * delta.x,
                y: initialPosition.y - (length - 1 - i) * delta.y
            )
            self.body.append(pos)
        }
        
        // Validate that all body segments are unique (no overlaps)
        let uniquePositions = Set(body)
        if uniquePositions.count != body.count {
            print("❌ ERROR: Snake initialized with overlapping segments!")
            print("   Body positions: \(body)")
            // This should never happen, but if it does, we'll log it
        }
    }
    
    var head: Position {
        guard !body.isEmpty else {
            // Fallback position if body is empty (shouldn't happen)
            return Position(x: 0, y: 0)
        }
        return body[0]
    }
    
    mutating func move() {
        guard !body.isEmpty else { return }
        let newHead = direction.nextPosition(from: head)
        body.insert(newHead, at: 0)
        body.removeLast()
    }
    
    mutating func grow() {
        guard let tail = body.last else { return }
        let delta = direction.delta()
        let newTail = Position(x: tail.x - delta.x, y: tail.y - delta.y)
        body.append(newTail)
    }
    
    func checkSelfCollision() -> Bool {
        guard body.count > 1 else { return false }
        let head = self.head
        // Check if head position appears in the rest of the body (excluding head itself)
        // Use dropFirst() to skip the head, then check if head position is in the remaining body
        let bodyWithoutHead = body.dropFirst()
        
        // Count how many times the head position appears in the body
        // If it appears more than once (including the head itself), it's a collision
        let headOccurrences = bodyWithoutHead.filter { $0 == head }.count
        let hasCollision = headOccurrences > 0
        
        if hasCollision {
            print("⚠️ Snake self-collision detected:")
            print("   Head position: \(head)")
            print("   Body positions: \(body)")
            print("   Body without head: \(Array(bodyWithoutHead))")
            print("   Head appears \(headOccurrences) time(s) in body (excluding head itself)")
        }
        
        return hasCollision
    }
    
    func contains(_ position: Position) -> Bool {
        return body.contains(position)
    }
}

