//
//  CameraView.swift
//  Believe.
//
//  Created by 泉七海 on 2025/10/26.
//

import SwiftUI
import AVFoundation
import AudioToolbox
import StoreKit

struct CameraView: View {
    
    @StateObject var camera = CameraModel()
    @StateObject var camera2 = CameraModel2()
    @StateObject private var store = Store()
    @State private var isButtonEnabled = true //ボタン連打禁止
    @State private var isSavedd = false //Save判定
    @State private var labelAlpha: Double = 0.2 // インカメラ初期alpha値
    @State private var labelAlpha2: Double = 0.2 // アウトカメラ初期alpha値
    @State public var Logo: Bool = true
    @State public var Same: Bool = false
    @AppStorage("hasSeenCameraGuide") private var hasSeenCameraGuide = false
    
    var body: some View {
        
        NavigationStack {
            
            ZStack {
                //アウトカメラ表示
                CameraPreview(camera: camera)
                    .ignoresSafeArea(.all, edges: .all)
                
                //再撮影ボタン
                if camera2.isTaken {
                    
                    Button(action: {
                        
                        withAnimation {
                            labelAlpha2 = 0.2
                        }
                        
                    }, label: {
                        Color(UIColor(red: 0/255, green: 0/255, blue: 0/255, alpha: labelAlpha2))
                            .ignoresSafeArea(.all, edges: .all)
                    })
                    .simultaneousGesture(
                        LongPressGesture(minimumDuration: 0.675) //長押し時間
                            .onEnded { _ in
                                // 長押しが完了したときのアクション
                                if self.isButtonEnabled {
                                    
                                    camera2.reTake()
                                    
                                    // 卍 アウトカメラ固まり解消 卍
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        camera.reTake()
                                        self.isButtonEnabled = false //ボタンを無効にする
                                        self.isSavedd = false
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.25) {
                                        self.isButtonEnabled = true //1.75秒後にボタンを有効にする
                                    }
                                }
                            }
                    )
                }
                
                HStack{
                    
                    Spacer()
                        .frame(width: 5)
                    
                    VStack{
                        ZStack{
                            
                            
                            if camera.takee {
                                //インカメラ表示
                                CameraPreview2(camera2: camera2)
                                    .frame(width: UIScreen.main.bounds.width / 2.75, height: UIScreen.main.bounds.height / 3.25)
                            }
                            
                            if camera2.isTaken {
                                
                                //インカメラのみ再撮影ボタン
                                Button(action: {
                                    
                                    withAnimation {
                                        labelAlpha = 0.2
                                    }
                                    
                                }, label: {
                                    Color(UIColor(red: 0/255, green: 0/255, blue: 0/255, alpha: labelAlpha))
                                        .frame(width: UIScreen.main.bounds.width / 2.75, height: UIScreen.main.bounds.height / 3.25)
                                        .cornerRadius(30)
                                })
                                .simultaneousGesture(
                                    LongPressGesture(minimumDuration: 0.675) //長押し時間
                                        .onEnded { _ in
                                            // 長押しが完了したときのアクション
                                            if self.isButtonEnabled {
                                                camera2.reTake()
                                                self.isButtonEnabled = false //ボタンを無効にする
                                                self.isSavedd = false
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.25) {
                                                    self.isButtonEnabled = true //1.75秒後にボタンを有効にする
                                                }
                                            }
                                        }
                                )
                            }
                        }
                        
                        Spacer()
                            .frame(height: 3)
                        
                        if camera2.isTaken{
                            //インカメラSaveボタン
                            Button(action: {if !camera2.isSaved{camera2.savePic()}}, label: {
                                Text(camera2.isSaved ? " ✔︎       " : .frontCameraSave)
                                    .foregroundColor(.base)
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .padding(.vertical,5)
                                    .padding(.horizontal,15)
                                    .background(Color("ButtonColor"))
                                    .clipShape(Capsule())
                            })
                        }
                        Spacer()
                    }
                    Spacer()
                }
                
                VStack {
                    
                    HStack {
                        
                        Spacer()
                        if camera.isTaken{}
                        else {
                            
                            HStack {
                                // プレミアム（広告削除）ボタン
                                if !store.isPurchased {
                                    NavigationLink {
                                        PremiumView()
                                    } label: {
                                        IconComponent(buttonType: .circle, image: Image(systemName: "crown")) {}
                                    }
                                }
                                
                                //写真ボタン
                                NavigationLink {
                                    StorageView()
                                } label: {
                                    IconComponent(buttonType: .circle, image: Image(systemName: "photo")) {}
                                }
                            }
                        }
                    }
                    
                    Spacer()
                    
                    HStack {
                        
                        if camera2.isTaken{
                            VStack{
                                //Saveボタン
                                Button(action: {if !isSavedd{cbSave()}}, label: {
                                    Text(isSavedd ? " ✔︎     " : .compositeImageSave)
                                        .foregroundColor(.base)
                                        .fontWeight(.semibold)
                                        .padding(.vertical,10)
                                        .padding(.horizontal,20)
                                        .background(Color("ButtonColor"))
                                        .clipShape(Capsule())
                                })
                            }
                            .padding(.leading)
                            
                            Spacer()
                            
                            //共有ボタン
                            IconComponent(buttonType: .notFill, image: Image(systemName: "square.and.arrow.up"), action: shareImage)
                            
                            Spacer()
                                .frame(width: 30)
                        }
                        //シャッターボタン
                        else {
                            Button(action: {
                                if self.Same {
                                    
                                    // 1度のタップで同時撮影
                                    if self.isButtonEnabled {
                                        triggerShutterFeedback()
                                        // インカメラのみ再撮影時用
                                        if camera.isTaken {
                                            self.isButtonEnabled = false // ボタンを無効にする
                                            camera2.takePic()
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.25) {
                                                self.isButtonEnabled = true // 1.25秒後にボタンを有効にする
                                            }
                                        }
                                        
                                        else {
                                            self.isButtonEnabled = false // ボタンを無効にする
                                            camera.takePic()
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.75) {
                                                camera2.takePic() // 1.75秒後に撮影
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.25) {
                                                    self.isButtonEnabled = true // 1.25秒後にボタンを有効にする
                                                }
                                            }
                                        }
                                    }
                                }
                                
                                else {
                                    
                                    // 2度タップして撮影
                                    if self.isButtonEnabled {
                                        triggerShutterFeedback()
                                        self.isButtonEnabled = false // ボタンを無効にする
                                        self.takePictwo()
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.25) {
                                            self.isButtonEnabled = true // 1.25秒後にボタンを有効にする
                                        }
                                    }
                                }
                            }, label: {
                                ZStack {
                                    Capsule()
                                        .fill(Color.clear)
                                        .frame(width: 250, height: 55)
                                    
                                    Capsule()
                                        .stroke(Color.white,lineWidth: 2)
                                        .frame(width: 260, height: 65)
                                }
                            })
                        }
                    }
                    .frame(height: 75)
                    
                    if !store.isPurchased {
                        AdBannerContainerView()
                    }
                }

                if !hasSeenCameraGuide {
                    CameraGuideView {
                        withAnimation {
                            hasSeenCameraGuide = true
                        }
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    .zIndex(10)
                }
            }
            .onAppear(perform: {
                camera2.Check()
                camera.Check()
            })
        }
    }
}

private struct CameraGuideView: View {
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.65)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text(.cameraGuideTitle)
                    .font(.title2.bold())

                VStack(alignment: .leading, spacing: 20) {
                    guideRow(
                        icon: "camera.circle.fill",
                        text: String(localized: .cameraGuideTakePhoto)
                    )
                    guideRow(
                        icon: "hand.tap.fill",
                        text: String(localized: .cameraGuideRetake)
                    )
                }

                Button(action: onDismiss) {
                    Text(.cameraGuideStart)
                        .fontWeight(.semibold)
                        .foregroundColor(.base)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color("ButtonColor"))
                        .clipShape(Capsule())
                }
            }
            .foregroundColor(.white)
            .padding(28)
            .background(Color.black.opacity(0.8))
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay {
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
            }
            .padding(24)
        }
    }

    private func guideRow(icon: String, text: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .frame(width: 32)

            Text(text)
                .font(.body)
        }
    }
}



extension CameraView {
    // シャッター時のフィードバック
    func triggerShutterFeedback() {
        // 振動
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
    }
    
    //シャッターボタン使い回し術
    public func takePictwo() {
        if camera.isTaken{
            camera2.takePic()
        }
        else {
            camera.takePic()
        }
    }
    
    //画像合成
    func compositeImage(image1: UIImage, image2: UIImage) -> UIImage? {
        
        let customScale: CGFloat = 1.0
        let size = CGSize(width: image1.size.width, height: image1.size.height)
        UIGraphicsBeginImageContextWithOptions(size, false, customScale)
        
        image1.draw(in: CGRect(x: 0, y: 0, width: image1.size.width, height: image1.size.height))
        
        //テキスト
        if self.Logo {
            
            let text = "Believe."
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 100),
                .foregroundColor: UIColor.white.withAlphaComponent(0.6)
            ]
            let textSize = text.size(withAttributes: attributes)
            //画像の中心に配置
            let textRect = CGRect(x: (size.width - textSize.width) / 2, y: (size.height - textSize.height) - 100 , width: textSize.width, height: textSize.height)
            
            text.draw(in: textRect, withAttributes: attributes)
            
        }
        
        //image2のフレームサイズ
        let frameSize = CGSize(width: image2.size.width / 2.75, height: image2.size.height / 2.75)
        
        //描画領域を計算
        let image2Rect: CGRect
        if image2.size.width / image2.size.height > frameSize.width / frameSize.height {
            //幅をフレームに合わせる
            let newWidth = frameSize.width
            let newHeight = newWidth * image2.size.height / image2.size.width
            image2Rect = CGRect(x: image1.size.width, y: (frameSize.height - newHeight) / 2, width: newWidth, height: newHeight)
        } else {
            //高さをフレームに合わせる
            let newHeight = frameSize.height
            let newWidth = newHeight * image2.size.width / image2.size.height
            
            image2Rect = CGRect(x: 10, y: 10, width: newWidth, height: newHeight)
        }
        
        //黒いフレーム
        let framePath = UIBezierPath(roundedRect: image2Rect, cornerRadius: 90)
        UIColor.base.setStroke()
        framePath.lineWidth = 15.0
        framePath.stroke()
        
        //角を丸く
        let image2Path = UIBezierPath(roundedRect: image2Rect, cornerRadius: 90)
        image2Path.addClip()
        
        
        image2.draw(in: image2Rect)
        
        guard let compositeImage = UIGraphicsGetImageFromCurrentImageContext() else {
            UIGraphicsEndImageContext()
            return nil
        }
        
        UIGraphicsEndImageContext()
        return compositeImage
    }
    
    //保存
    func saveImage(_ image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
    }
    
    //共有
    func shareImage(_ image: UIImage) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController
        else {
            return
        }
        
        let activityViewController = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        rootViewController.present(activityViewController, animated: true, completion: nil)
    }
    
    // StorageViewに写真と日付を保存
    func saveImageToStorage(_ image: UIImage) {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            print("画像のJPEG変換に失敗")
            return
        }
        
        let filename = UUID().uuidString + ".jpg"
        let path = getDocumentsDirectory().appendingPathComponent(filename)
        
        do {
            try imageData.write(to: path)
            print("画像保存成功: \(filename)")
            
            // 撮影した日時を取得
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy/MM/dd HH:mm"
            let timestamp = formatter.string(from: Date()) // 現在時刻
            
            // UserDefaultsにファイル名と日付をセットで保存
            var savedPhotos = UserDefaults.standard.array(forKey: "savedPhotos") as? [[String: String]] ?? []
            savedPhotos.append(["filename": filename, "date": timestamp])
            UserDefaults.standard.set(savedPhotos, forKey: "savedPhotos")
            
            print("`UserDefaults` に追加: \(savedPhotos)")
            
        } catch {
            print("写真の保存に失敗: \(error.localizedDescription)")
        }
    }
    
    // ドキュメントディレクトリのパスを取得
    func getDocumentsDirectory() -> URL {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }
    
    // 最終画像保存（StorageView にも保存）
    func cbSave() {
        guard let image1 = UIImage(data: camera.picData),
              let image2 = UIImage(data: camera2.picData),
              let compositeImage = compositeImage(image1: image1, image2: image2) else {
            return
        }
        
        saveImage(compositeImage)  // 端末のフォトライブラリに保存
        saveImageToStorage(compositeImage) // StorageView に保存
        
        self.isSavedd = true
        print("合成画像保存成功")
    }
    
    //最終画像共有（StorageView にも保存）
    func shareImage() {
        
        DispatchQueue.global().async {
            
            guard let image1 = UIImage(data: camera.picData),
                  let image2 = UIImage(data: camera2.picData),
                  let compositeImage = compositeImage(image1: image1, image2: image2)
            else {
                return
            }
            
            // メインスレッドでUI更新
            DispatchQueue.main.async {
                
                shareImage(compositeImage)
                saveImageToStorage(compositeImage) // StorageView に保存
                print("共有成功")
            }
        }
    }
}

