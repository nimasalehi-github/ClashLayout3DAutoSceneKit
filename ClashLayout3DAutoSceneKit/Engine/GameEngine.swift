//
//  GameEngine.swift
//  ClashLayout3DAutoSceneKit
//
//  Created by Nima Salehi on 10/26/25.
//

import Foundation
import SwiftUI

final class GameEngine: ObservableObject {
    @Published var nodes: [Node] = []
    @Published var nodeCounter: Int = 0
    @Published var gridSize: Int = 44
    
    func generateLayout() {
        nodes.removeAll()
        nodeCounter = 0
        let center = gridSize / 2
        addCoreBase(center: center)
        addStrategicWalls(center: center)
        addBuildings(center: center)
    }
    
    private func addCoreBase(center: Int) {
        let coreSize = 4
        for x in (center - coreSize)...(center + coreSize) {
            for y in (center - coreSize)...(center + coreSize) {
                addNode(name: "Core", type: .building, x: x, y: y, width: 1, height: 1)
            }
        }
    }
    
    private func addStrategicWalls(center: Int) {
        var wallsRemaining = 300
        let coreRadius = 6
        let componentRadius = 10
        let outerRadius = 16
        
        wallsRemaining -= addSquareWall(centerX: center, radius: coreRadius, wallsRemaining: wallsRemaining)
        
        for (dx, dy) in [(+componentRadius, +componentRadius),
                         (-componentRadius, +componentRadius),
                         (+componentRadius, -componentRadius),
                         (-componentRadius, -componentRadius)] {
            let compX = center + dx
            let compY = center + dy
            wallsRemaining -= addSquareWall(centerX: compX, centerY: compY, radius: 3, wallsRemaining: wallsRemaining)
        }
        
        wallsRemaining -= addSquareWall(centerX: center, radius: outerRadius, wallsRemaining: wallsRemaining, isComplete: false)
    }
    
    private func addBuildings(center: Int) {
        let buildings = [
            ("Gold Storage", .building, 2, 2),
            ("Elixir Storage", .building, 2, 2),
            ("Barracks", .building, 1, 1),
            ("Army Camp", .building, 3, 3),
            ("Cannon", .building, 1, 1),
            ("Archer Tower", .building, 1, 1),
            ("Air Defense", .building, 2, 2),
            ("Wizard Tower", .building, 2, 2)
        ]
        
        let midPositions = [
            (center + 8, center),
            (center - 8, center),
            (center, center + 8),
            (center, center - 8),
            (center + 12, center),
            (center - 12, center),
            (center, center + 12),
            (center, center - 12)
        ]
        
        for (index, spec) in buildings.enumerated() where index < midPositions.count {
            addNode(name: "\(spec.0) \(index + 1)",
                    type: spec.1,
                    x: midPositions[index].0,
                    y: midPositions[index].1,
                    width: spec.2,
                    height: spec.3)
        }
    }
    
    private func addNode(name: String, type: NodeType, x: Int, y: Int, width: Int, height: Int) {
        if !checkCollision(x: x, y: y, width: width, height: height) {
            nodes.append(Node(name: name, type: type, number: nodeCounter,
                              x: x, y: y, width: width, height: height))
            nodeCounter += 1
        }
    }
    
    private func checkCollision(x: Int, y: Int, width: Int, height: Int) -> Bool {
        for node in nodes {
            let overlapX = (x < node.x + node.width) && (x + width > node.x)
            let overlapY = (y < node.y + node.height) && (y + height > node.y)
            if overlapX && overlapY { return true }
        }
        return false
    }
    
    private func addWall(x: Int, y: Int) {
        if !nodes.contains(where: { $0.x == x && $0.y == y && $0.type == .wall }) {
            nodes.append(Node(name: "Wall", type: .wall,
                              number: nodeCounter, x: x, y: y,
                              width: 1, height: 1))
            nodeCounter += 1
        }
    }
    
    private func addSquareWall(centerX: Int,
                               centerY: Int? = nil,
                               radius: Int,
                               wallsRemaining: Int,
                               isComplete: Bool = true) -> Int {
        let actualCenterY = centerY ?? centerX
        var usedWalls = 0
        
        for i in (centerX - radius)...(centerX + radius) {
            if usedWalls < wallsRemaining { addWall(x: i, y: actualCenterY - radius); usedWalls += 1 }
            if usedWalls < wallsRemaining { addWall(x: i, y: actualCenterY + radius); usedWalls += 1 }
        }
        if isComplete {
            for j in (actualCenterY - radius + 1)...(actualCenterY + radius - 1) {
                if usedWalls < wallsRemaining { addWall(x: centerX - radius, y: j); usedWalls += 1 }
                if usedWalls < wallsRemaining { addWall(x: centerX + radius, y: j); usedWalls += 1 }
            }
        }
        return usedWalls
    }
}
