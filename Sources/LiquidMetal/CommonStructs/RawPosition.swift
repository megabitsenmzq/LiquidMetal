import Foundation

public struct RawPosition: Sendable {
    public let x: CGFloat
    public let y: CGFloat
    public let z: CGFloat?

    public init(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat? = nil) {
        self.x = x
        self.y = y
        self.z = z
    }

    public static let center = RawPosition(0.5, 0.5)
    public static let zero = RawPosition(0.0, 0.0)
}

public struct Position2D {
    public let x: CGFloat
    public let y: CGFloat

    public init(_ x: CGFloat, _ y: CGFloat) {
        self.x = x
        self.y = y
    }

    public static let center = RawPosition(0.5, 0.5)
    public static let zero = RawPosition(0.0, 0.0)
}
