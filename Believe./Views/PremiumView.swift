//
//  PremiumView.swift
//  Believe.
//
//  Created by 泉七海 on 2025/10/28.
//

import SwiftUI
import StoreKit

struct PremiumView: View {
    @StateObject private var store = Store()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color("BaseColor").ignoresSafeArea()
            VStack(spacing: 24) {
                if let product = store.removeAdsProduct {
                    Text("【Believe. Premium】")
                        .font(.title)
                        .foregroundColor(.white)
                    
                    Text ("「プレミアム機能：広告の削除」\n一度の購入で、永続的に広告を非表示にできます")
                        .foregroundColor(.white)
                    
                    Text(product.displayPrice)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    ButtonComponent(image: nil, text: "購入") {
                        Task {
                            await store.purchase(product: product)
                        }
                    }
                    
                    Button {
                        Task {
                            await store.restorePurchase()
                        }
                    } label: {
                        Text("購入を復元")
                            .foregroundColor(.gray)
                    }
                } else {
                    ProgressView("loading...")
                }
                
                if !store.isPurchased {
                    AdBannerContainerView()
                }
            }
        }
        .task {
            await store.loadProducts()
        }
    }
}

#Preview {
    PremiumView()
}
