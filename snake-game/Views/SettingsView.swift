//
//  SettingsView.swift
//  snake-game
//
//  Created by Deep Prakash Goyal on 21/12/25.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: GameViewModel
    @Environment(\.dismiss) var dismiss
    @AppStorage("showControls") private var showControls = true
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Game Settings") {
                    Picker("Difficulty", selection: $viewModel.difficulty) {
                        ForEach(Difficulty.allCases, id: \.self) { difficulty in
                            Text(difficulty.rawValue).tag(difficulty)
                        }
                    }
                    .onChange(of: viewModel.difficulty) { _, newValue in
                        viewModel.setDifficulty(newValue)
                    }
                }
                
                Section("Controls") {
                    Toggle("Show Directional Buttons", isOn: $showControls)
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Grid Size")
                        Spacer()
                        Text("\(GameConstants.gridSize) × \(GameConstants.gridSize)")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView(viewModel: GameViewModel())
}

