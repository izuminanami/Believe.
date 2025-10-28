//
//  AdMobBannerView.swift
//  Believe.
//
//  Created by 泉七海 on 2025/10/26.
//

import SwiftUI
import GoogleMobileAds

struct AdMobBannerView: UIViewRepresentable {
    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: AdSizeBanner)
        
        #if DEBUG
        banner.adUnitID = "ca-app-pub-3940256099942544/2934735716"
        #else
        banner.adUnitID = "ca-app-pub-3453173920554262/1014707616"
        #endif
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            if let rootViewController = windowScene.windows.first?.rootViewController {
                banner.rootViewController = rootViewController
            }
        }
        banner.load(Request())
        return banner
    }
    
    func updateUIView(_ uiView: BannerView, context: Context) {
        
    }
}

struct AdBannerContainerView: View {
    var body: some View {
        AdMobBannerView()
            .frame(width: 320, height: 50)
    }
}
