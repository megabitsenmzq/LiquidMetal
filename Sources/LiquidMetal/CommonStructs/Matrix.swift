import QuartzCore

public struct Matrix4x4: Sendable {
    public let m11: CGFloat, m12: CGFloat, m13: CGFloat, m14: CGFloat
    public let m21: CGFloat, m22: CGFloat, m23: CGFloat, m24: CGFloat
    public let m31: CGFloat, m32: CGFloat, m33: CGFloat, m34: CGFloat
    public let m41: CGFloat, m42: CGFloat, m43: CGFloat, m44: CGFloat

    public init(rowMajorValues: [CGFloat]) {
        guard rowMajorValues.count > 15 else {
            fatalError("Tried to initialize a 4x4 matrix with fewer than 16 values")
        }

        self.m11 = rowMajorValues[0]
        self.m12 = rowMajorValues[1]
        self.m13 = rowMajorValues[2]
        self.m14 = rowMajorValues[3]

        self.m21 = rowMajorValues[4]
        self.m22 = rowMajorValues[5]
        self.m23 = rowMajorValues[6]
        self.m24 = rowMajorValues[7]

        self.m31 = rowMajorValues[8]
        self.m32 = rowMajorValues[9]
        self.m33 = rowMajorValues[10]
        self.m34 = rowMajorValues[11]

        self.m41 = rowMajorValues[12]
        self.m42 = rowMajorValues[13]
        self.m43 = rowMajorValues[14]
        self.m44 = rowMajorValues[15]
    }

    public static let identity = Matrix4x4(rowMajorValues: [
        1.0, 0.0, 0.0, 0.0,
        0.0, 1.0, 0.0, 0.0,
        0.0, 0.0, 1.0, 0.0,
        0.0, 0.0, 0.0, 1.0,
    ])
}

public struct Matrix3x3 : Sendable{
    public let m11: CGFloat, m12: CGFloat, m13: CGFloat
    public let m21: CGFloat, m22: CGFloat, m23: CGFloat
    public let m31: CGFloat, m32: CGFloat, m33: CGFloat

    public init(rowMajorValues: [CGFloat]) {
        guard rowMajorValues.count > 8 else {
            fatalError("Tried to initialize a 3x3 matrix with fewer than 9 values")
        }

        self.m11 = rowMajorValues[0]
        self.m12 = rowMajorValues[1]
        self.m13 = rowMajorValues[2]

        self.m21 = rowMajorValues[3]
        self.m22 = rowMajorValues[4]
        self.m23 = rowMajorValues[5]

        self.m31 = rowMajorValues[6]
        self.m32 = rowMajorValues[7]
        self.m33 = rowMajorValues[8]
    }

    public static let identity = Matrix3x3(rowMajorValues: [
        1.0, 0.0, 0.0,
        0.0, 1.0, 0.0,
        0.0, 0.0, 1.0,
    ])

    public static let centerOnly = Matrix3x3(rowMajorValues: [
        0.0, 0.0, 0.0,
        0.0, 1.0, 0.0,
        0.0, 0.0, 0.0,
    ])
}

func orthographicMatrix(
    _ left: CGFloat, right: CGFloat, bottom: CGFloat, top: CGFloat, near: CGFloat, far: CGFloat,
    anchorTopLeft: Bool = false
) -> Matrix4x4 {
    let r_l = right - left
    let t_b = top - bottom
    let f_n = far - near
    var tx = -(right + left) / (right - left)
    var ty = -(top + bottom) / (top - bottom)
    let tz = -(far + near) / (far - near)

    let scale: CGFloat
    if anchorTopLeft {
        scale = 4.0
        tx = -1.0
        ty = -1.0
    } else {
        scale = 2.0
    }

    return Matrix4x4(rowMajorValues: [
        scale / r_l, 0.0, 0.0, tx,
        0.0, scale / t_b, 0.0, ty,
        0.0, 0.0, scale / f_n, tz,
        0.0, 0.0, 0.0, 1.0,
    ])
}

extension Matrix4x4 {
    public init(_ transform3D: CATransform3D) {
        self.m11 = CGFloat(transform3D.m11)
        self.m12 = CGFloat(transform3D.m12)
        self.m13 = CGFloat(transform3D.m13)
        self.m14 = CGFloat(transform3D.m14)

        self.m21 = CGFloat(transform3D.m21)
        self.m22 = CGFloat(transform3D.m22)
        self.m23 = CGFloat(transform3D.m23)
        self.m24 = CGFloat(transform3D.m24)

        self.m31 = CGFloat(transform3D.m31)
        self.m32 = CGFloat(transform3D.m32)
        self.m33 = CGFloat(transform3D.m33)
        self.m34 = CGFloat(transform3D.m34)

        self.m41 = CGFloat(transform3D.m41)
        self.m42 = CGFloat(transform3D.m42)
        self.m43 = CGFloat(transform3D.m43)
        self.m44 = CGFloat(transform3D.m44)
    }

    public init(_ transform: CGAffineTransform) {
        self.init(CATransform3DMakeAffineTransform(transform))
    }
}
