//
//  OptionView.swift
//  Believe.
//
//  Created by 泉七海 on 2024/06/21.
//

import SwiftUI

struct OptionView: View {
    // UserDefaultsで保存するキーを定義
    let LogoKey = "LogoKey"
    let SameKey = "SameKey"
    // 状態を管理するためのプロパティ
    @Binding var Logo: Bool
    @Binding var Same: Bool
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                
                Color("BaseColor")
                    .ignoresSafeArea()
                
                VStack {
                    
                    Spacer()
                    
                    HStack{
                        Text("ロゴを表示　：")
                            .foregroundColor(Color("ButtonColor"))
                        
                        // トグルボタン
                        Toggle(isOn: $Logo, label: {
                            
                        })
                        .labelsHidden()
                        .padding()
                    }
                    
                    HStack{
                        Text("　同時撮影　：")
                            .foregroundColor(Color("ButtonColor"))
                        
                        // トグルボタン
                        Toggle(isOn: $Same, label: {
                            
                        })
                        .labelsHidden()
                        .padding()
                        
                    }
                    
                    Spacer()
                    
                    AdMobBannerView()
                        .frame(width: 320, height: 50)
                    
                }
                .onAppear {
                    // アプリが起動したときにUserDefaultsから状態を読み込む
                    self.Logo = UserDefaults.standard.bool(forKey: self.LogoKey)
                    self.Same = UserDefaults.standard.bool(forKey: self.SameKey)
                }
                .onDisappear {
                    // アプリが閉じられるときにUserDefaultsに状態を保存する
                    UserDefaults.standard.set(self.Logo, forKey: self.LogoKey)
                    UserDefaults.standard.set(self.Same, forKey: self.SameKey)
                }
            }
        }
        .navigationTitle("Option")
    }
}
