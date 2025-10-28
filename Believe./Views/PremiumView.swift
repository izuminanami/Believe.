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
                    
                    Text (.believePremiumDescription)
                        .foregroundColor(.white)
                    
                    Text(product.displayPrice)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    ButtonComponent(image: nil, text: String(localized: .believePremiumPurchase)) {
                        Task {
                            await store.purchase(product: product)
                        }
                    }
                    
                    Button {
                        Task {
                            await store.restorePurchase()
                        }
                    } label: {
                        Text(.believePremiumRestorePurchases)
                            .foregroundColor(.gray)
                    }
                } else {
                    ProgressView(.believePremiumLoading)
                }
                
                if !store.isPurchased {
                    AdBannerContainerView()
                }
            }
            .padding()
        }
        .task {
            await store.loadProducts()
        }
    }
}

#Preview {
    PremiumView()
}

