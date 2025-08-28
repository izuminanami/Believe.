//
//  CameraModel.swift
//  Believe.
//
//  Created by 泉七海 on 2024/09/05.
//

import SwiftUI
import AVFoundation

class CameraModel: NSObject,ObservableObject,AVCapturePhotoCaptureDelegate {
    
    @Published var isTaken = false
    @Published var session = AVCaptureSession()
    @Published var alert = false
    @Published var output = AVCapturePhotoOutput()
    @Published var preview : AVCaptureVideoPreviewLayer!
    @Published var isSaved = false
    @Published var picData = Data(count: 0)
    @Published var takee = false //インカメラ非表示
    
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
            
            let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) //ここが凄い！！
            let input = try AVCaptureDeviceInput (device: device!)
            
            if self.session.canAddInput(input){
                self.session.addInput(input)
            }
            
            if self.session.canAddOutput(self.output){
                self.session.addOutput(self.output)
            }
            
            self.session.commitConfiguration()
        }
        catch {
            print(error.localizedDescription)
        }
    }
    
    //撮影術
    func takePic(){
        DispatchQueue.global(qos: .background).async {
            
            self.output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
            
            //過去にエラー出現
            DispatchQueue.main.asyncAfter(deadline: .now()+0.5) {
                self.session.stopRunning()
                
                withAnimation{self.isTaken.toggle()}
                
                self.takee = true
            }
        }
    }
    
    //再撮影術
    func reTake(){
        DispatchQueue.global(qos: .background).async {
            self.session.startRunning()
            DispatchQueue.main.async {
                withAnimation{self.isTaken.toggle()}
                
                self.isSaved = false
                
                self.takee = false
            }
        }
    }
    
    //出力術
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if error != nil {
            return
        }
        print("アウトカメラ写真撮影")
        
        guard let imageData = photo.fileDataRepresentation() else{return}
        self.picData = imageData
    }
    
    //保存術
    func savePic(){
        let image = UIImage(data: self.picData)!
        
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        
        self.isSaved = true
        
        print("アウトカメラ保存成功")
    }
}

