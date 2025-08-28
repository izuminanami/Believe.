//
//  IconComponent.swift
//  Believe.
//
//  Created by 泉七海 on 2024/09/09.
//

import SwiftUI

public enum ButtonType {
    case circle
    case notFill
}

public struct IconComponent: View {
    private var image: Image
    private let action: () -> Void
    public let buttonType: ButtonType
    
    public init(buttonType: ButtonType, image: Image, action: @escaping () -> Void) {
        self.buttonType = buttonType
        self.image = image
        self.action = action
    }
    
    public var body: some View {
        if buttonType == .circle {
            image
                .foregroundColor(.base)
                .padding()
                .background(Color("ButtonColor"))
                .clipShape(Circle())
        } else {
            Button(action: action, label: {
                image
                    .foregroundColor(Color("ButtonColor"))
                    .fontWeight(.regular)
                    .font(.system(size: 30))
            })
        }
    }
}
