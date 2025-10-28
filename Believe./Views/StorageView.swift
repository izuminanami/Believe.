//
//  StorageView.swift
//  Believe.
//
//  Created by 泉七海 on 2025/10/26.
//

import SwiftUI
// UIImageをIdentifiableにするためのラッパー
struct IdentifiableImage: Identifiable {
    let id = UUID()
    let image: UIImage
}

struct StorageView: View {
    
    @StateObject private var store = Store()
    @State private var photos: [(UIImage, String, String)] = [] // (画像, ファイル名, 撮影日)
    let photosKey = "savedPhotos"
    
    @State private var showDeleteAlert = false
    @State private var selectedPhoto: (UIImage, String)? = nil
    @State private var fullScreenImage: IdentifiableImage? = nil // 拡大表示用の画像
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("BaseColor").ignoresSafeArea()
                
                VStack(spacing: 20) {
                    if photos.isEmpty {
                        Text(.storageNoPhoto)
                            .foregroundColor(.gray)
                            .padding()
                    } else {
                        ScrollView {
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                                ForEach(photos, id: \.1) { photo, filename, date in
                                    VStack {
                                        Image(uiImage: photo)
                                            .resizable()
                                            .scaledToFill()
                                            .clipped()
                                            .cornerRadius(10)
                                            .onTapGesture {
                                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                                    fullScreenImage = IdentifiableImage(image: photo) // **ズームイン + フェードイン**
                                                }
                                            }
                                            .onLongPressGesture {
                                                selectedPhoto = (photo, filename)
                                                showDeleteAlert = true
                                            }
                                        
                                        Text(date) // **撮影日を表示**
                                            .font(.caption)
                                            .foregroundColor(.white)
                                            .padding(2)
                                    }
                                }
                            }
                            .padding()
                        }
                    }
                    if !store.isPurchased {
                        AdBannerContainerView()
                    }
                }
            }
            .navigationTitle("Your Believe.")
            .onAppear {
                loadPhotos()
            }
            .alert(.storagePhotoDeleteAlert, isPresented: $showDeleteAlert) {
                Button(.storagePhotoDelete, role: .destructive) {
                    if let selected = selectedPhoto {
                        deletePhoto(selected.1)
                    }
                }
                Button(.storagePhotoDeleteCancel, role: .cancel) {}
            }
            .overlay(
                // フルスクリーン表示をoverlayに変更
                Group {
                    if let imageWrapper = fullScreenImage {
                        FullScreenImageView(image: imageWrapper.image, onDismiss: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                fullScreenImage = nil // **ズームアウト + フェードアウト**
                            }
                        })
                        .transition(.asymmetric(
                            insertion: .scale(scale: 0.9).combined(with: .opacity), // **ズームイン + フェードイン**
                            removal: .scale(scale: 1.05).combined(with: .opacity) // **ズームアウト + フェードアウト**
                        ))
                    }
                }
            )
        }
    }
    
    // 保存された写真を読み込む
    func loadPhotos() {
        photos.removeAll()
        let savedPhotos = UserDefaults.standard.array(forKey: photosKey) as? [[String: String]] ?? []
        
        for item in savedPhotos {
            if let filename = item["filename"], let date = item["date"] {
                let path = getDocumentsDirectory().appendingPathComponent(filename)
                if let imageData = try? Data(contentsOf: path), let image = UIImage(data: imageData) {
                    photos.append((image, filename, date))
                }
            }
        }
    }
    
    // 写真を削除
    func deletePhoto(_ filename: String) {
        photos.removeAll { $0.1 == filename }
        
        var savedPhotos = UserDefaults.standard.array(forKey: photosKey) as? [[String: String]] ?? []
        savedPhotos.removeAll { $0["filename"] == filename }
        UserDefaults.standard.set(savedPhotos, forKey: photosKey)
        
        let path = getDocumentsDirectory().appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: path) // ファイル削除
    }
    
    // ドキュメントディレクトリのパスを取得
    func getDocumentsDirectory() -> URL {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }
}

// フルスクリーン画像表示用の View
struct FullScreenImageView: View {
    let image: UIImage
    var onDismiss: () -> Void
    
    var body: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .onTapGesture {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    onDismiss()
                }
            }
    }
}
