//
//  CameraView.swift
//  LiquidMetalDemo
//
//  Created by Jinyu Meng on 2025/08/24.
//

import SwiftUI
import AVFoundation
import Combine
import LiquidMetal

struct CameraView: View {
    @StateObject var cameraFeed = CameraFeed()
    
    var body: some View {
        VStack {
            if let texture = cameraFeed.texture {
                RenderViewWrapper(texture: texture)
                    .aspectRatio(
                        CGFloat(texture.width) / CGFloat(texture.height), contentMode: .fit)
            }
            EmptyView()
        }
    }
}


@MainActor
class CameraFeed: NSObject, ObservableObject {
    @Published var texture: MTLTexture?
    
    let captureQueue = DispatchQueue(label: "capture")
    var captureSession = AVCaptureSession()
    
    var currentDevice: AVCaptureDevice?
    
    var videoInput: AVCaptureDeviceInput?
    var audioInput: AVCaptureDeviceInput?
    var videoOutput: AVCaptureVideoDataOutput?
    var audioOutput: AVCaptureAudioDataOutput?
    
    override init() {
        super.init()
        let deviceDiscoverySession = AVCaptureDevice.DiscoverySession(deviceTypes: [.builtInWideAngleCamera], mediaType: .video, position: .back)
        guard let device = deviceDiscoverySession.devices.first else { return }
        
        guard let videoInput = try? AVCaptureDeviceInput(device: device) else { return }
        self.videoInput = videoInput
        
        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: captureQueue)
        captureSession.beginConfiguration()
        defer {
            captureSession.commitConfiguration()
        }
        guard captureSession.canAddInput(videoInput) else { return }
        guard captureSession.canAddOutput(videoOutput) else { return }
        captureSession.addInput(videoInput)
        captureSession.addOutput(videoOutput)
        captureSession.commitConfiguration()
        captureQueue.async {
            self.captureSession.startRunning()
        }
    }
}

extension CameraFeed: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let texture = try? TextureFactory.createTexture(from: pixelBuffer)
//        DispatchQueue.main.async {
            print("texture")
            self.texture = texture
//        }
    }
}
