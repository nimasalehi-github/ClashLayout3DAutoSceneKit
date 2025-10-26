//
//  Node.swift
//  ClashLayout3DAutoSceneKit
//
//  Created by Nima Salehi on 10/26/25.
//

import Foundation

struct Node: Identifiable {
    let id = UUID()
    var name: String
    var type: NodeType
    var number: Int
    var x: Int
    var y: Int
    var width: Int
    var height: Int
}
