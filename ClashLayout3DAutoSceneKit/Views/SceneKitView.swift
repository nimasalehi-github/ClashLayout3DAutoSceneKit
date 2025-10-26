//
//  SceneKitView.swift
//  ClashLayout3DAutoSceneKit
//
//  Created by Nima Salehi on 10/26/25.
//

import Foundation
import SwiftUI
import SceneKit

struct SceneKitView: UIViewRepresentable {
    @ObservedObject var engine: GameEngine
    
    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.allowsCameraControl = true
        view.backgroundColor = UIColor.systemTeal.withAlphaComponent(0.15)
        view.autoenablesDefaultLighting = true
        view.scene = makeScene()
        return view
    }
    
    func updateUIView(_ view: SCNView, context: Context) {
        view.scene = makeScene()
    }
    
    private func makeScene() -> SCNScene {
        let scene = SCNScene()
        
        // نور و دوربین
        let light = SCNLight()
        light.type = .omni
        light.intensity = 1200
        let lightNode = SCNNode()
        lightNode.light = light
        lightNode.position = SCNVector3(0, 30, 40)
        scene.rootNode.addChildNode(lightNode)
        
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 300
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)
        
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(0, 35, 55)
        cameraNode.eulerAngles = SCNVector3(-0.6, 0, 0)
        scene.rootNode.addChildNode(cameraNode)
        
        // زمین
        let ground = SCNFloor()
        ground.reflectivity = 0
        ground.firstMaterial?.diffuse.contents = UIColor.systemGreen.withAlphaComponent(0.5)
        scene.rootNode.addChildNode(SCNNode(geometry: ground))
        
        // مدل‌ها
        for node in engine.nodes {
            let modelNode = createNode(for: node, gridSize: engine.gridSize)
            scene.rootNode.addChildNode(modelNode)
        }
        
        return scene
    }
    
    private func createNode(for node: Node, gridSize: Int) -> SCNNode {
        let modelNode: SCNNode
        
        if node.type == .wall {
            let box = SCNBox(width: 1, height: 1, length: 1, chamferRadius: 0.05)
            box.firstMaterial?.diffuse.contents = UIColor.gray
            modelNode = SCNNode(geometry: box)
        } else if node.name.contains("Cannon") {
            let base = SCNCylinder(radius: 0.5, height: 0.3)
            base.firstMaterial?.diffuse.contents = UIColor.darkGray
            let baseNode = SCNNode(geometry: base)
            baseNode.position = SCNVector3(0, 0.15, 0)
            
            let barrel = SCNCylinder(radius: 0.2, height: 1.0)
            barrel.firstMaterial?.diffuse.contents = UIColor.black
            let barrelNode = SCNNode(geometry: barrel)
            barrelNode.eulerAngles = SCNVector3(-Float.pi / 2, 0, 0)
            barrelNode.position = SCNVector3(0, 0.5, 0.3)
            
            modelNode = SCNNode()
            modelNode.addChildNode(baseNode)
            modelNode.addChildNode(barrelNode)
        } else if node.name.contains("Archer Tower") {
            let towerBase = SCNBox(width: 0.8, height: 2.0, length: 0.8, chamferRadius: 0.05)
            towerBase.firstMaterial?.diffuse.contents = UIColor.brown
            let towerNode = SCNNode(geometry: towerBase)
            towerNode.position = SCNVector3(0, 1.0, 0)
            
            let roof = SCNPyramid(width: 1.2, height: 0.7, length: 1.2)
            roof.firstMaterial?.diffuse.contents = UIColor.orange
            let roofNode = SCNNode(geometry: roof)
            roofNode.position = SCNVector3(0, 2.35, 0)
            
            modelNode = SCNNode()
            modelNode.addChildNode(towerNode)
            modelNode.addChildNode(roofNode)
        } else {
            let box = SCNBox(width: CGFloat(node.width),
                             height: 2.5,
                             length: CGFloat(node.height),
                             chamferRadius: 0.1)
            box.firstMaterial?.diffuse.contents = UIColor.systemBlue
            modelNode = SCNNode(geometry: box)
        }
        
        modelNode.position = SCNVector3(Float(node.x - gridSize/2), 0, Float(node.y - gridSize/2))
        return modelNode
    }
}
