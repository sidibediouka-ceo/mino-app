import Foundation

/// The invisible copilot: the parent's swaps nudge preferences, nothing is ever asked.
public enum PreferenceLearning {
    /// How far a preference can weigh in the choice of an outfit. It settles between garments
    /// that suit the day equally well; it never outweighs the weather (rain boots beat the
    /// favourite sneakers by 1.5 on a rainy day).
    public static let limit = 0.5

    /// Affinity deltas once an outfit was worn. Only a swap says something: the chosen garment
    /// gains, the rejected one loses. A suggestion left as it was teaches nothing, since past
    /// outfits are assumed worn without asking the parent.
    public static func affinityChanges(proposed: [OutfitPiece], worn: [OutfitPiece]) -> [UUID: Double] {
        let proposedIDs = Set(proposed.map(\.itemID))
        let wornIDs = Set(worn.map(\.itemID))
        var changes: [UUID: Double] = [:]
        for id in wornIDs.subtracting(proposedIDs) { changes[id] = 0.3 }
        for id in proposedIDs.subtracting(wornIDs) { changes[id] = -0.3 }
        return changes
    }

    public static func applying(_ delta: Double, to affinity: Double) -> Double {
        bounded(bounded(affinity) + delta)
    }

    /// Affinities stored by earlier versions could reach ±2: they are brought back in range.
    static func bounded(_ affinity: Double) -> Double {
        min(limit, max(-limit, affinity))
    }
}
