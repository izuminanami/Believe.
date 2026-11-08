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
    
    var body: some View {
        ZStack {
            Color("BaseColor").ignoresSafeArea()
            VStack(spacing: 24) {
                switch store.productLoadState {
                case .loaded:
                    if let product = store.removeAdsProduct {
                        Text("【Believe. Premium】")
                            .font(.title)
                            .foregroundColor(.white)

                        Text(.believePremiumDescription)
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
                    }
                case .failed:
                    VStack(spacing: 16) {
                        Text(.believePremiumLoadFailed)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)

                        ButtonComponent(image: nil, text: String(localized: .believePremiumRetry)) {
                            Task {
                                await store.loadProducts()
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
                    }
                case .idle, .loading:
                    ProgressView(.believePremiumLoading)
                        .tint(.white)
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

