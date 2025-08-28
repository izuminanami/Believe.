//
//  AdMobBannerView.swift
//  Believe.
//
//  Created by 泉七海 on 2025/02/01.
//

import SwiftUI
import GoogleMobileAds

struct AdMobBannerView: UIViewRepresentable {
    func makeUIView(context: Context) -> GADBannerView {
        let banner = GADBannerView(adSize: GADAdSizeBanner)
        banner.adUnitID = //"ca-app-pub-3453173920554262/1014707616" // 広告ID
            "ca-app-pub-3940256099942544/2934735716" //テスト用
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            if let rootViewController = windowScene.windows.first?.rootViewController {
                banner.rootViewController = rootViewController
            }
        }
        banner.load(GADRequest())
        return banner
    }
    
    func updateUIView(_ uiView: GADBannerView, context: Context) {
        
    }
}
