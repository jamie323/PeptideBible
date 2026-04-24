import Foundation

enum CurrentUsageSelection {
    static func toggled(_ peptide: String, in selection: Set<String>) -> Set<String> {
        var updated = selection
        if updated.contains(peptide) {
            updated.remove(peptide)
        } else {
            updated.insert(peptide)
        }
        return updated
    }

    static func noneYet(from selection: Set<String>) -> Set<String> {
        _ = selection
        return []
    }
}
