//
//  ControlsView.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import SwiftUI

struct ControlsView: View {
    let onDirectionChange: (Direction) -> Void
    @AppStorage("showControls") private var showControls = true
    
    var body: some View {
        if showControls {
            VStack(spacing: 8) {
                // Up button
                Button(action: {
                    onDirectionChange(.up)
                }) {
                    Image(systemName: "arrow.up")
                        .gameButtonStyle()
                }
                .buttonStyle(.plain)
                
                HStack(spacing: 8) {
                    // Left button
                    Button(action: {
                        onDirectionChange(.left)
                    }) {
                        Image(systemName: "arrow.left")
                            .gameButtonStyle()
                    }
                    .buttonStyle(.plain)
                    
                    // Spacer
                    Spacer()
                        .frame(width: 60, height: 60)
                    
                    // Right button
                    Button(action: {
                        onDirectionChange(.right)
                    }) {
                        Image(systemName: "arrow.right")
                            .gameButtonStyle()
                    }
                    .buttonStyle(.plain)
                }
                
                // Down button
                Button(action: {
                    onDirectionChange(.down)
                }) {
                    Image(systemName: "arrow.down")
                        .gameButtonStyle()
                }
                .buttonStyle(.plain)
            }
            .padding(20)
            .background(
                Color(.systemBackground)
                    .opacity(0.9)
                    .blur(radius: 10)
            )
        }
    }
}

#Preview {
    ControlsView(onDirectionChange: { _ in })
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.gray.opacity(0.2))
}

