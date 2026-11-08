//
//  AdRemoveManagers.swift
//  Believe.
//
//  Created by 泉七海 on 2025/10/28.
//

import SwiftUI
import StoreKit
internal import Combine

@MainActor
class Store: ObservableObject {
    private enum ProductLoadError: Error {
        case productNotFound
        case timedOut
    }

    enum ProductLoadState {
        case idle
        case loading
        case loaded
        case failed
    }

    @Published var removeAdsProduct: Product?
    @Published var isPurchased: Bool = false
    @Published private(set) var productLoadState: ProductLoadState = .idle
    private let removeAdsProductID = "com.NanamiIzumi.Believe.removeAds"
    
    init() {
        self.isPurchased = UserDefaults.standard.bool(forKey: removeAdsProductID)
    }
    
    func loadProducts() async {
        guard productLoadState != .loading else { return }

        productLoadState = .loading
        removeAdsProduct = nil

        do {
            let product = try await fetchRemoveAdsProduct()
            removeAdsProduct = product
            productLoadState = .loaded
        } catch {
            productLoadState = .failed
            print("商品読み込みエラー: \(error)")
        }

        await checkPurchaseStatus()
    }

    private func fetchRemoveAdsProduct() async throws -> Product {
        let productID = removeAdsProductID

        return try await withThrowingTaskGroup(of: Product.self) { group in
            group.addTask {
                let products = try await Product.products(for: [productID])
                guard let product = products.first else {
                    throw ProductLoadError.productNotFound
                }
                return product
            }
            group.addTask {
                try await Task.sleep(nanoseconds: 15_000_000_000)
                throw ProductLoadError.timedOut
            }

            guard let product = try await group.next() else {
                throw ProductLoadError.productNotFound
            }
            group.cancelAll()
            return product
        }
    }
    
    func checkPurchaseStatus() async {
        for await result in Transaction.currentEntitlements {
            switch result {
            case .verified(let transaction):
                if transaction.productID == removeAdsProductID {
                    await MainActor.run {
                        self.isPurchased = true
                    }
                    return
                }
            default:
                continue
            }
        }
        
        // 未購入の場合
        await MainActor.run {
            self.isPurchased = false
        }
    }
    
    func purchase(product: Product) async {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    print("購入成功")
                    await transaction.finish()
                    UserDefaults.standard.set(true, forKey: removeAdsProductID)
                    self.isPurchased = true
                case .unverified:
                    print("検証失敗")
                }
            case .userCancelled:
                print("キャンセル")
            case .pending:
                print("保留中")
            @unknown default:
                print("未知の状態")
            }
        } catch {
            print("購入エラー: \(error)")
        }
    }
    
    func checkPurchased() async -> Bool {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == removeAdsProductID {
                return true
            }
        }
        return false
    }
    
    func restorePurchase() async {
        do {
            try await AppStore.sync()
            await checkPurchaseStatus()
            print("復元処理完了")
        } catch {
            print("復元エラー: \(error)")
        }
    }
}
