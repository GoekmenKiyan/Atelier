import SwiftUI

enum GalleryTheme {
    static let canvas = Color("Canvas")
    static let surface = Color("Surface")
    static let ink = Color("Ink")
    static let mutedInk = Color("MutedInk")
    static let accent = Color("AccentColor")
    static let rule = Color("Rule")

    static let pageInset: CGFloat = 24
    static let cornerRadius: CGFloat = 20
    static let contentWidth: CGFloat = 560

    static func editorial(_ style: Font.TextStyle) -> Font {
        .system(style, design: .serif)
    }
}
