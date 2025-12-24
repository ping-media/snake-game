//
//  GameViewWrapper.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import SwiftUI

struct GameViewWrapper: View {
    let viewModel: GameViewModel
    @State private var isReady = false
    
    var body: some View {
        Group {
            if isReady {
                GameView(viewModel: viewModel)
            } else {
                Color(GameColors.backgroundColor)
                    .ignoresSafeArea()
                    .onAppear {
                        // Ensure view model and metadata are ready
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            isReady = true
                        }
                    }
            }
        }
    }
}

#Preview {
    GameViewWrapper(viewModel: GameViewModel())
}

