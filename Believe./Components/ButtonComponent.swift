//
//  ButtonComponent.swift
//  Believe.
//
//  Created by 泉七海 on 2024/09/09.
//

import SwiftUI

public struct ButtonComponent: View {
    private var image: Image?
    private var text: String?
    private let action: () -> Void
    
    public init(image: Image?, text: String?, action: @escaping () -> Void) {
        self.image = image
        self.text = text
        self.action = action
    }
    
    public var body: some View {
        Button(action: action) {
            HStack {
                image
                Text(text ?? "hey!")
                    .foregroundColor(.base)
                    .fontWeight(.semibold)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 20)
            .background(Color("ButtonColor"))
            .clipShape(Capsule())
        }
        .padding(.leading)
    }
}
