import CoreGraphics

/// 4pt spacing scale — reuse across layout.
enum LCSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32

    /// HIG minimum touch target.
    static let minTouchTarget: CGFloat = 44
}