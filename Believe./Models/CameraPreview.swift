//
//  CameraPreview.swift
//  Believe.
//
//  Created by 泉七海 on 2025/10/26.
//

import SwiftUI
import AVFoundation
internal import Combine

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
