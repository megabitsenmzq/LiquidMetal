//
//  ContentView.swift
//  LiquidMetalDemo
//
//  Created by Jinyu Meng on 2025/08/23.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Rotation Demo") {
                    RotationView()
                }
                NavigationLink("Composite Demo") {
                    CompositeView()
                }
                NavigationLink("Camera Demo") {
                    CameraView()
                }
            }
            .navigationTitle("LiquidMetal Demos")
        }
    }
}

#Preview {
    ContentView()
}
