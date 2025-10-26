//
//  ContentView.swift
//  ClashLayout3DAutoSceneKit
//
//  Created by Nima Salehi on 10/26/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject var engine = GameEngine()
    
    var body: some View {
        VStack {
            Text("🏰 Clash Layout 3D — SceneKit Version")
                .font(.title3)
                .bold()
                .padding(.top)
            
            SceneKitView(engine: engine)
                .frame(height: 420)
                .cornerRadius(12)
                .padding()
            
            Button("Generate Layout") {
                engine.generateLayout()
            }
            .buttonStyle(.borderedProminent)
            .padding(.bottom)
        }
    }
}


struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
