//
//  RotationView.swift
//  LiquidMetalDemo
//
//  Created by Jinyu Meng on 2025/08/23.
//

import LiquidMetal
import SwiftUI

struct RotationView: View {
    @State private var texture: MTLTexture?
    @State private var orientation: ImageOrientation = .portrait
    var body: some View {
        VStack(spacing: 28) {
            if let texture {
                ZStack {
                    Color.clear
                    RenderViewWrapper(texture: texture)
                        .aspectRatio(CGFloat(texture.width) / CGFloat(texture.height), contentMode: .fit)
                }
                .aspectRatio(1, contentMode: .fit)
            }
            VStack(alignment: .leading) {
                Text("Parameters")
                    .font(.headline)
                Picker("Orientation", selection: $orientation) {
                    // 基础旋转状态
                    Text("Portrait").tag(ImageOrientation.portrait)
                    Text("Landscape Right").tag(ImageOrientation.landscapeRight)
                    Text("Portrait Upside Down").tag(ImageOrientation.portraitUpsideDown)
                    Text("Landscape Left").tag(ImageOrientation.landscapeLeft)
                    
                    // 水平翻转 + 旋转状态
                    Text("Portrait Flipped H").tag(ImageOrientation.portraitFlippedH)
                    Text("Landscape Right Flipped H").tag(ImageOrientation.landscapeRightFlippedH)
                    Text("Portrait Upside Down Flipped H").tag(ImageOrientation.portraitUpsideDownFlippedH)
                    Text("Landscape Left Flipped H").tag(ImageOrientation.landscapeLeftFlippedH)
                    
                    // 垂直翻转 + 旋转状态
                    Text("Portrait Flipped V").tag(ImageOrientation.portraitFlippedV)
                    Text("Landscape Right Flipped V").tag(ImageOrientation.landscapeRightFlippedV)
                    Text("Portrait Upside Down Flipped V").tag(ImageOrientation.portraitUpsideDownFlippedV)
                    Text("Landscape Left Flipped V").tag(ImageOrientation.landscapeLeftFlippedV)
                    
                    // 双向翻转 + 旋转状态
                    Text("Portrait Flipped Both").tag(ImageOrientation.portraitFlippedBoth)
                    Text("Landscape Right Flipped Both").tag(ImageOrientation.landscapeRightFlippedBoth)
                    Text("Portrait Upside Down Flipped Both").tag(ImageOrientation.portraitUpsideDownFlippedBoth)
                    Text("Landscape Left Flipped Both").tag(ImageOrientation.landscapeLeftFlippedBoth)
                }
                .pickerStyle(.inline)
                Spacer()
            }
            .padding()
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .foregroundStyle(.thinMaterial)
            }
        }
        .navigationTitle("Composite")
        .onAppear {
            renderImage()
        }
        .onChange(of: orientation) {
            renderImage()
        }
        .padding()
    }
    
    func renderImage() {
        let image1 = UIImage(resource: .test1).cgImage!
        do {
            let texture1 = try TextureFactory.createTexture(from: image1)
            let result = try MetalRendering.renderResult(from: [texture1], use: Passthrough(), toOrientation: orientation)
            texture = result
        } catch {
            print(error)
        }
    }
}

#Preview {
    RotationView()
}
