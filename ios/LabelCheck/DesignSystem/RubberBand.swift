import CoreGraphics

enum RubberBand {
    /// Resistance past `limit` — mimics elastic edge (release snaps back).
    static func translation(_ value: CGFloat, limit: CGFloat, resistance: CGFloat = 0.32) -> CGFloat {
        let sign: CGFloat = value < 0 ? -1 : 1
        let magnitude = abs(value)
        let cap = abs(limit)
        guard magnitude > cap else { return value }
        let excess = magnitude - cap
        return sign * (cap + excess * resistance)
    }
}