//
//  CameraModel2.swift
//  Believe.
//
//  Created by 泉七海 on 2024/09/05.
//

import SwiftUI
import AVFoundation

class CameraModel2: NSObject,ObservableObject,AVCapturePhotoCaptureDelegate {
    
    @Published var isTaken = false
    @Published var session = AVCaptureSession()
    @Published var alert = false
    @Published var output = AVCapturePhotoOutput()
    @Published var preview : AVCaptureVideoPreviewLayer!
    @Published var isSaved = false
    @Published var picData = Data(count: 0)
    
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
            }
        }
    }
    
    //出力術
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        
        if error != nil {
            return
        }
        print("インカメラ写真撮影")
        
        guard let imageData2 = photo.fileDataRepresentation() else{return}
        
        self.picData = imageData2
    }
    
    //インカメラ左右反転
    func flipImage(image: UIImage) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(image.size, false, image.scale)
        let context = UIGraphicsGetCurrentContext()!
        
        //左右反転
        context.translateBy(x: image.size.width, y: 0)
        context.scaleBy(x: -1, y: 1)
        
        image.draw(in: CGRect(x: 0, y: 0, width: image.size.width, height: image.size.height))
        
        let flippedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return flippedImage
    }
    
    //保存術
    func savePic(){
        let image22 = UIImage(data: self.picData)!
        
        guard let image2 = flipImage(image: image22) else {
            print("画像の左右反転失敗")
            return
        }
        
        UIImageWriteToSavedPhotosAlbum(image2, nil, nil, nil)
        self.isSaved = true
        print("インカメラ保存成功")
    }
}

//CameraPreview
struct CameraPreview: UIViewRepresentable {
    
    @ObservedObject var camera : CameraModel
    
    func makeUIView(context: Context) -> UIView {
        
        let view = UIView(frame: UIScreen.main.bounds)
        
        camera.preview = AVCaptureVideoPreviewLayer(session: camera.session)
        camera.preview.frame = view.frame
        
        camera.preview.videoGravity = .resizeAspectFill
        view.layer.addSublayer(camera.preview)
        
        camera.session.startRunning()
        
        return view
    }
    func updateUIView(_ uiView: UIView, context: Context) {
    }
}

//CameraPreview 2
struct CameraPreview2: UIViewRepresentable {
    
    @ObservedObject var camera2 : CameraModel2
    
    func makeUIView(context: Context) -> UIView {
        
        //インカメラプレビュー調整
        let view = UIView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width / 2.75, height: UIScreen.main.bounds.height / 3.25))
        
        camera2.preview = AVCaptureVideoPreviewLayer(session: camera2.session)
        camera2.preview.frame = view.frame
        
        camera2.preview.videoGravity = .resizeAspectFill
        view.layer.addSublayer(camera2.preview)
        
        //角の丸み
        view.layer.cornerRadius = 30
        view.layer.masksToBounds = true
        
        //黒枠
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor.black.cgColor
        
        camera2.session.startRunning()
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
    }
}

class ViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // ボタンの作成
        let button = UIButton(type: .system)
        button.setTitle("長押しボタン", for: .normal)
        button.frame = CGRect(x: 100, y: 100, width: 50, height: 50)
        view.addSubview(button)
        
        // UILongPressGestureRecognizerの追加
        let longPressRecognizer = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress))
        longPressRecognizer.minimumPressDuration = 1.0 // 長押しの時間
        button.addGestureRecognizer(longPressRecognizer)
    }
    
    @objc func handleLongPress(sender: UILongPressGestureRecognizer) {
        if sender.state == .began {
            print("ボタンが長押しされました")
        }
    }
}
