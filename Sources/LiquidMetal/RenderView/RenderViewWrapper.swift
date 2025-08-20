//
//  RenderViewWrapper.swift
//  LinearCCD
//
//  Created by Jinyu Meng on 2025/08/19.
//

import SwiftUI

#if os(iOS)
import UIKit

public struct RenderViewWrapper: UIViewRepresentable {
    var texture: MTLTexture?
    
    public init(texture: MTLTexture? = nil) {
        self.texture = texture
    }
    
    public func makeUIView(context: Context) -> RenderView {
        let viewFinder = RenderView()
        return viewFinder
    }
    
    public func updateUIView(_ uiView: RenderView, context: Context) {
        if let texture {
            uiView.displayTexture(texture)
        }
    }
}

#else
import Cocoa

public struct RenderViewWrapper: NSViewRepresentable {
    var texture: MTLTexture?
    
    public init(texture: MTLTexture? = nil) {
        self.texture = texture
    }
    
    public func makeNSView(context: Context) -> RenderView {
        let viewFinder = RenderView()
        return viewFinder
    }
    
    public func updateNSView(_ nsView: RenderView, context: Context) {
        if let texture {
            nsView.newTextureAvailable(texture, fromSourceIndex: 0)
        }
    }
}
#endif
