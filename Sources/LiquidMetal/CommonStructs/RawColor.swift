import Foundation

public struct RawColor: Sendable {
    public let redComponent: CGFloat
    public let greenComponent: CGFloat
    public let blueComponent: CGFloat
    public let alphaComponent: CGFloat

    public init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat = 1.0) {
        self.redComponent = red
        self.greenComponent = green
        self.blueComponent = blue
        self.alphaComponent = alpha
    }

    public static let black = RawColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 1.0)
    public static let white = RawColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
    public static let red = RawColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0)
    public static let green = RawColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0)
    public static let blue = RawColor(red: 0.0, green: 0.0, blue: 1.0, alpha: 1.0)
    public static let transparent = RawColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
}
