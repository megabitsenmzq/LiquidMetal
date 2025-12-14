//
//  CompositeView.swift
//  LiquidMetalDemo
//
//  Created by Jinyu Meng on 2025/08/23.
//

import LiquidMetal
@preconcurrency import SwiftUI

struct CompositeView: View {
    @State private var texture: MTLTexture?
    @State private var scale: CGFloat = 1.0
    @State private var positionX: CGFloat = 0
    @State private var positionY: CGFloat = 0
    @State private var cropX: CGFloat = 0
    @State private var cropY: CGFloat = 0
    @State private var cropWidth: CGFloat = 444
    @State private var cropHeight: CGFloat = 689
    var body: some View {
        VStack(spacing: 28) {
            if let texture {
                RenderViewWrapper(texture: texture)
                    .aspectRatio(
                        CGFloat(texture.width) / CGFloat(texture.height), contentMode: .fit)
            }
            ScrollView {
                VStack(alignment: .leading) {
                    Text("Parameters")
                        .font(.headline)
                    HStack {
                        Text("Scale")
                        Slider(value: $scale, in: 0.1...2.0) {
                            EmptyView()
                        } minimumValueLabel: {
                            Text("0.1")
                        } maximumValueLabel: {
                            Text("2.0")
                        }
                    }
                    HStack {
                        Text("Position X")
                        Slider(value: $positionX, in: 0.0...1024) {
                            EmptyView()
                        } minimumValueLabel: {
                            Text("0.0")
                        } maximumValueLabel: {
                            Text("1.0")
                        }
                    }
                    HStack {
                        Text("Position Y")
                        Slider(value: $positionY, in: 0.0...768) {
                            EmptyView()
                        } minimumValueLabel: {
                            Text("0.0")
                        } maximumValueLabel: {
                            Text("1.0")
                        }
                    }

                    Divider()

                    Text("Crop Settings")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Text(
                        "Current Crop: (\(Int(cropX)), \(Int(cropY))) - \(Int(cropWidth))×\(Int(cropHeight))"
                    )
                    .font(.caption)
                    .foregroundColor(.secondary)

                    HStack {
                        Text("Crop X")
                            .frame(width: 80, alignment: .leading)
                        Slider(value: $cropX, in: 0.0...444) {
                            EmptyView()
                        } minimumValueLabel: {
                            Text("0")
                        } maximumValueLabel: {
                            Text("444")
                        }
                    }

                    HStack {
                        Text("Crop Y")
                            .frame(width: 80, alignment: .leading)
                        Slider(value: $cropY, in: 0.0...689) {
                            EmptyView()
                        } minimumValueLabel: {
                            Text("0")
                        } maximumValueLabel: {
                            Text("689")
                        }
                    }

                    HStack {
                        Text("Width")
                            .frame(width: 80, alignment: .leading)
                        Slider(value: $cropWidth, in: 1.0...444) {
                            EmptyView()
                        } minimumValueLabel: {
                            Text("1")
                        } maximumValueLabel: {
                            Text("444")
                        }
                    }

                    HStack {
                        Text("Height")
                            .frame(width: 80, alignment: .leading)
                        Slider(value: $cropHeight, in: 1.0...689) {
                            EmptyView()
                        } minimumValueLabel: {
                            Text("1")
                        } maximumValueLabel: {
                            Text("689")
                        }
                    }


                }
                .padding()
                .background {
                    RoundedRectangle(cornerRadius: 12)
                        .foregroundStyle(.thinMaterial)
                }
            }
        }
        .navigationTitle("Composite")
        .onAppear {
            renderImage()
        }
        .onChange(of: scale) {
            renderImage()
        }
        .onChange(of: positionX) {
            renderImage()
        }
        .onChange(of: positionY) {
            renderImage()
        }
        .onChange(of: cropX) {
            renderImage()
        }
        .onChange(of: cropY) {
            renderImage()
        }
        .onChange(of: cropWidth) {
            renderImage()
        }
        .onChange(of: cropHeight) {
            renderImage()
        }
        .padding()
    }

    func renderImage() {
        let image1 = UIImage(resource: .test1).cgImage!
        let image2 = UIImage(resource: .test2).cgImage!
        Task { @RenderActor in
            let texture1 = try TextureFactory.createTexture(from: image1)
            let texture2 = try TextureFactory.createTexture(from: image2)
            let composite = CompositeIgnoreAlpha()
            composite.overlayScale = await scale
            composite.overlayPosition = await RawPosition(positionX, positionY)
            composite.cropPosition = await RawPosition(cropX, cropY)
            composite.cropSize = await RawSize(width: cropWidth, height: cropHeight)
            let newTexture = try await MetalRendering.renderResult(
                from: [texture1, texture2], use: composite)
            await MainActor.run {
                self.texture = newTexture
            }
        }
    }
}

#Preview {
    CompositeView()
}
