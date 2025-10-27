//
//  CameraModel2.swift
//  Believe.
//
//  Created by 泉七海 on 2025/10/26.
//

import SwiftUI
import AVFoundation
internal import Combine

class CameraModel2: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    
    @Published var isTaken = false
    @Published var session = AVCaptureSession()
    @Published var alert = false
    @Published var videoOutput = AVCaptureVideoDataOutput()
    @Published var preview : AVCaptureVideoPreviewLayer!
    @Published var isSaved = false
    @Published var picData = Data(count: 0)
    private var captureNextFrame = false
    
    //カメラチェック
    func Check() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setUp()
            return
            
            //許可ないなら求める
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { (status) in
                if status {
                    self.setUp()
                }
            }
        case .denied:
            self.alert.toggle()
            return
            
        default:
            return
        }
    }
    
    func setUp() {
        do {
            self.session.beginConfiguration()
            
            let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) //ここが凄い！！
            let input = try AVCaptureDeviceInput (device: device!)
            
            if self.session.canAddInput(input){
                self.session.addInput(input)
            }
            
            self.videoOutput.alwaysDiscardsLateVideoFrames = true
            let queue = DispatchQueue(label: "CameraModel2.videoQueue")
            self.videoOutput.setSampleBufferDelegate(self, queue: queue)
            if self.session.canAddOutput(self.videoOutput) {
                self.session.addOutput(self.videoOutput)
            }
            // フロントカメラのミラーリング（プレビュー）
            if let connection = self.videoOutput.connection(with: .video) {
                if connection.isVideoMirroringSupported {
                    connection.isVideoMirrored = true
                }
            }
            
            self.session.commitConfiguration()
        }
        catch {
            print(error.localizedDescription)
        }
    }
    
    //撮影術
    func takePic(){
        // 次のフレームを1回だけ保存するフラグを立てる
        captureNextFrame = true
        // 少し待ってからUIを更新（プレビュー停止は任意。ここでは従来動作に合わせて停止）
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.session.stopRunning()
            withAnimation { self.isTaken.toggle() }
        }
    }
    
    //再撮影術
    func reTake(){
        DispatchQueue.global(qos: .background).async {
            self.session.startRunning()
            DispatchQueue.main.async {
                withAnimation{self.isTaken.toggle()}
                
                self.isSaved = false
            }
        }
    }
    
    // ビデオフレームから静止画を1枚だけ取得
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard captureNextFrame else { return }
        captureNextFrame = false
        
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let context = CIContext()
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return }
        let image = UIImage(cgImage: cgImage, scale: UIScreen.main.scale, orientation: .leftMirrored)
        let rotatedImage = self.rotate180(image: image) ?? image
        // 左右反転は orientation で .leftMirrored を指定済み + 180度回転を適用した上でデータ化
        if let data = rotatedImage.jpegData(compressionQuality: 0.9) {
            DispatchQueue.main.async {
                self.picData = data
            }
        }
    }
    
    // 画像を180度回転, 左右反転
    func rotate180(image: UIImage) -> UIImage? {
        let size = image.size
        UIGraphicsBeginImageContextWithOptions(size, false, image.scale)
        guard let ctx = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return nil
        }
        
        // 中心に移動してからπラジアン回転（180度）
        ctx.translateBy(x: size.width / 2, y: size.height / 2)
        ctx.rotate(by: .pi)
        
        // 左右反転
        ctx.scaleBy(x: -1.0, y: 1.0)
        
        // 回転後、元のサイズで描画（原点を左上に戻すためにマイナス半分）
        image.draw(in: CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height))
        let rotated = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return rotated
    }
    
    //保存術
    func savePic(){
        guard let image = UIImage(data: self.picData) else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        self.isSaved = true
        print("インカメラ保存成功(静音)")
    }
}

