//
//  ContentView.swift
//  Rune Keeper
//
//  Created by David Rodriguez on 3/22/26.
//

import SwiftUI
import VaultModels

struct ContentView: View {
    var body: some View {
        VStack {
            Text("Rune Keeper")
                .font(.largeTitle)
            Text("VaultModels is linked!")
                .font(.subheadline)
            Button("Create dummy item") {
                let item = VaultItem(kind: .password, title: "Test")
                print("""
                Created item: \(item.title)
                Created id: \(item.id)
                """)
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
