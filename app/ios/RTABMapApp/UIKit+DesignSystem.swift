//
//  UIKit+DesignSystem.swift
//  RTABMapApp
//
//  Design tokens and reusable styles for the app.
//

import UIKit

// MARK: - Color Tokens (primaryBlue, darkBlue, lightBlue are in UIColor+Extension.swift)

extension UIColor {
    static let surfaceWhite    = UIColor.white
    static let backgroundLight = UIColor(red: 0.961, green: 0.961, blue: 0.961, alpha: 1) // #F5F5F5
}

// MARK: - Font Tokens

extension UIFont {
    static func appStatus() -> UIFont {
        .systemFont(ofSize: 12)
    }
    static func appToast() -> UIFont {
        .systemFont(ofSize: 17, weight: .medium)
    }
    static func appButton() -> UIFont {
        .systemFont(ofSize: 15, weight: .medium)
    }
}

// MARK: - Shadow Styles

extension CALayer {
    func applySoftShadow() {
        shadowColor = UIColor.black.cgColor
        shadowOffset = CGSize(width: 0, height: 3)
        shadowRadius = 8
        shadowOpacity = 0.12
        masksToBounds = false
    }

    func applyHardShadow() {
        shadowColor = UIColor.black.cgColor
        shadowOffset = CGSize(width: 4, height: 4)
        shadowRadius = 3
        shadowOpacity = 1.0
        masksToBounds = false
    }
}

// MARK: - Button Styles

extension UIButton {
    func applyModernIconStyle() {
        backgroundColor = .clear
        layer.cornerRadius = 12
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 1)
        layer.shadowRadius = 4
        layer.shadowOpacity = 0.35
        layer.masksToBounds = false
    }

    func applyModernTextButtonStyle() {
        backgroundColor = UIColor.black.withAlphaComponent(0.35)
        setTitleColor(.white, for: .normal)
        titleLabel?.font = .appButton()
        layer.cornerRadius = 12
        clipsToBounds = true

        if #available(iOS 15.0, *) {
            var config = UIButton.Configuration.plain()
            config.imagePadding = 6
            configuration = config
        } else {
            titleEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 0)
        }
    }

    func addTapAnimation() {
        addTarget(self, action: #selector(handleTouchDown), for: .touchDown)
        addTarget(self, action: #selector(handleTouchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    @objc private func handleTouchDown() {
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform(scaleX: 0.94, y: 0.94)
        }
    }

    @objc private func handleTouchUp() {
        UIView.animate(withDuration: 0.1) {
            self.transform = .identity
        }
    }
}
