//
//  TransparentSpriteView.swift
//  Nuggets-Hall
//
//


import SwiftUI
import SpriteKit

struct TransparentSpriteView: UIViewRepresentable {
    let scene: SKScene

    func makeUIView(context: Context) -> SKView {
        let view = SKView()
        view.allowsTransparency = true
        view.isOpaque = false
        view.backgroundColor = .clear
        view.ignoresSiblingOrder = true

        scene.scaleMode = .resizeFill
        scene.size = UIScreen.main.bounds.size          // ⬅️ ключ
        view.presentScene(scene)
        return view
    }

    func updateUIView(_ uiView: SKView, context: Context) {
        if uiView.scene !== scene { uiView.presentScene(scene) }
        uiView.allowsTransparency = true
        uiView.isOpaque = false
        uiView.backgroundColor = .clear

        scene.size = UIScreen.main.bounds.size 
        
    }
}
