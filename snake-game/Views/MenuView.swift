//
//  MenuView.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import SwiftUI

struct MenuView: View {
    @StateObject private var viewModel = GameViewModel()
    @State private var showSettings = false
    @State private var showGame = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Title
            VStack(spacing: 8) {
                Text("SNAKE")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text("Game")
                    .font(.system(size: 24, weight: .light))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Difficulty Selector
            VStack(spacing: 16) {
                Text("Difficulty")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.secondary)
                
                Picker("Difficulty", selection: $viewModel.difficulty) {
                    ForEach(Difficulty.allCases, id: \.self) { difficulty in
                        Text(difficulty.rawValue).tag(difficulty)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: viewModel.difficulty) { _, newValue in
                    viewModel.setDifficulty(newValue)
                }
                
                // High Score Display
                VStack(spacing: 4) {
                    Text("High Score")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    Text("\(viewModel.highScore)")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            // New Game Button
            Button(action: {
                viewModel.startGame()
                // Delay to ensure game engine and subscriptions are ready
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    showGame = true
                }
            }) {
                Text("New Game")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.blue)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 20)
            
            // Settings Button
            Button(action: {
                showSettings = true
            }) {
                Text("Settings")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(GameColors.backgroundColor)
        .sheet(isPresented: $showSettings) {
            NavigationStack {
                SettingsView(viewModel: viewModel)
            }
        }
        .fullScreenCover(isPresented: $showGame) {
            GameViewWrapper(viewModel: viewModel)
        }
        .onChange(of: viewModel.gameState) { _, newState in
            if newState == .menu {
                showGame = false
            }
        }
    }
}

#Preview {
    MenuView()
}

