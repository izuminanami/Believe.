//
//  CameraModel.swift
//  Believe.
//
//  Created by 泉七海 on 2025/10/26.
//

import SwiftUI
import AVFoundation
internal import Combine

class CameraModel: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    
    @Published var isTaken = false
    @Published var session = AVCaptureSession()
    @Published var alert = false
    @Published var preview: AVCaptureVideoPreviewLayer!
    @Published var isSaved = false
    @Published var picData = Data()
    @Published var takee = false // インカメラ非表示用フラグ
    
    private let videoOutput = AVCaptureVideoDataOutput()
    private let context = CIContext()
    private var latestFrame: UIImage?
    private var captureNextFrame = false
    
    // MARK: - カメラ許可チェック
    func Check() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setUp()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { status in
                if status {
                    self.setUp()
                }
            }
        case .denied:
            DispatchQueue.main.async {
                self.alert.toggle()
            }
        default:
            break
        }
    }
    
    // MARK: - セッション設定
    func setUp() {
        do {
            self.session.beginConfiguration()
            // 1080p (1920x1080) に設定（非対応なら高品質にフォールバック）
            if self.session.canSetSessionPreset(.hd1920x1080) {
                self.session.sessionPreset = .hd1920x1080
            } else if self.session.canSetSessionPreset(.high) {
                self.session.sessionPreset = .high
            } else {
                self.session.sessionPreset = .photo
            }
            
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
                print("カメラが見つかりません")
                return
            }
            
            let input = try AVCaptureDeviceInput(device: device)
            if self.session.canAddInput(input) {
                self.session.addInput(input)
            }
            
            // VideoDataOutput 設定
            videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoQueue"))
            if self.session.canAddOutput(videoOutput) {
                self.session.addOutput(videoOutput)
            }
            
            self.session.commitConfiguration()
            
        } catch {
            print("カメラ設定エラー: \(error.localizedDescription)")
        }
    }
    
    // MARK: - 撮影
    func takePic() {
        // 次のフレームを1回だけ保存する
        captureNextFrame = true
        // 少し待ってからUIを更新（従来動作に合わせて停止）
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.session.stopRunning()
            withAnimation { self.isTaken.toggle() }
            self.takee = true
            print("フレームから写真取得リクエスト")
        }
    }
    
    // MARK: - 再撮影
    func reTake() {
        DispatchQueue.global(qos: .background).async {
            self.session.startRunning()
            DispatchQueue.main.async {
                withAnimation { self.isTaken.toggle() }
                self.isSaved = false
                self.takee = false
            }
        }
    }
    
    // MARK: - 保存
    func savePic() {
        guard let image = UIImage(data: self.picData) else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        self.isSaved = true
        print("アウトカメラ保存成功")
    }
    
    // MARK: - フレーム更新（毎フレーム呼ばれる）
    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        if let cgImage = context.createCGImage(ciImage, from: ciImage.extent) {
            let image = UIImage(cgImage: cgImage)
            latestFrame = image
            if captureNextFrame {
                captureNextFrame = false
                let rotatedImage = self.rotateRight90(image: image) ?? image
                if let jpeg = rotatedImage.jpegData(compressionQuality: 0.9) {
                    DispatchQueue.main.async {
                        self.picData = jpeg
                        print("フレームから写真取得成功(静音)")
                    }
                }
            }
        }
    }
    
    // 右に90度回転（時計回り）
    func rotateRight90(image: UIImage) -> UIImage? {
        let newSize = CGSize(width: image.size.height, height: image.size.width)
        UIGraphicsBeginImageContextWithOptions(newSize, false, image.scale)
        guard let ctx = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return nil
        }
        // 新しいキャンバスの中心に移動し、時計回りに90度回転
        ctx.translateBy(x: newSize.width / 2, y: newSize.height / 2)
        ctx.rotate(by: .pi / 2)
        // 回転後、元画像を中心に描画
        image.draw(in: CGRect(x: -image.size.width / 2,
                              y: -image.size.height / 2,
                              width: image.size.width,
                              height: image.size.height))
        let rotated = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return rotated
    }
}

