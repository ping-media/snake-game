//
//  PersistenceManager.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import Foundation

class PersistenceManager {
    static let shared = PersistenceManager()
    
    private let defaults = UserDefaults.standard
    
    private init() {}
    
    func saveHighScore(_ score: Int, for difficulty: Difficulty) {
        let key = "highScore_\(difficulty.rawValue.lowercased())"
        defaults.set(score, forKey: key)
    }
    
    func getHighScore(for difficulty: Difficulty) -> Int {
        let key = "highScore_\(difficulty.rawValue.lowercased())"
        return defaults.integer(forKey: key)
    }
}

