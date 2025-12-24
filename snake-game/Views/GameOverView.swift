//
//  GameOverView.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import SwiftUI

struct GameOverView: View {
    let score: Int
    let highScore: Int
    let onRestart: () -> Void
    let onMenu: () -> Void
    
    var isNewHighScore: Bool {
        score > 0 && score >= highScore
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("Game Over")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                
                VStack(spacing: 12) {
                    VStack(spacing: 4) {
                        Text("Score")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        Text("\(score)")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    VStack(spacing: 4) {
                        Text("High Score")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        Text("\(highScore)")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
                
                if isNewHighScore {
                    Text("🎉 New High Score! 🎉")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.yellow)
                        .padding(.top, 8)
                }
                
                VStack(spacing: 12) {
                    Button(action: onRestart) {
                        Text("Play Again")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                    
                    Button(action: onMenu) {
                        Text("Main Menu")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(.systemGray))
                            .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 40)
                .padding(.top, 20)
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
                    .shadow(radius: 20)
            )
            .padding(40)
        }
    }
}

#Preview {
    GameOverView(
        score: 150,
        highScore: 200,
        onRestart: {},
        onMenu: {}
    )
}

