import SwiftUI

/// How risky it is to delete a storage item.
enum RiskLevel: String, CaseIterable, Identifiable, Hashable, Sendable {
    /// Freely deletable — recreated automatically.
    case safe
    /// Deletable, but you should know what you lose.
    case review
    /// Proceed carefully — meaningful data or workflow impact.
    case attention
    /// Do not delete unless you fully understand the consequences.
    case caution

    var id: String { rawValue }

    /// Short badge title shown next to items.
    var label: String {
        switch self {
        case .safe:
            String(localized: "Safe to delete", comment: "Risk badge label: safe risk level")
        case .review:
            String(localized: "Safe, with attention", comment: "Risk badge label: review risk level")
        case .attention:
            String(localized: "Attention to delete", comment: "Risk badge label: attention risk level")
        case .caution:
            String(localized: "Not safe to delete", comment: "Risk badge label: caution risk level")
        }
    }

    var symbolName: String {
        switch self {
        case .safe: "checkmark.shield.fill"
        case .review: "exclamationmark.triangle.fill"
        case .attention: "eye.trianglebadge.exclamationmark.fill"
        case .caution: "hand.raised.fill"
        }
    }

    var color: Color {
        switch self {
        case .safe: .green
        /// Distinct from `.safe` green — still in the “safe” family, without the alert feel of yellow.
        case .review: .mint
        case .attention: .orange
        case .caution: .red
        }
    }

    /// Whether this level should visually stand out with a filled, saturated badge.
    /// `.safe` and `.review` read as calm/neutral labels; strong color is reserved
    /// for `.attention` and `.caution`, where it actually needs to grab attention.
    var isEmphasized: Bool {
        switch self {
        case .safe, .review: false
        case .attention, .caution: true
        }
    }

    /// One-line legend entry used on the dashboard and in tooltips.
    var legendTitle: String {
        switch self {
        case .safe:
            String(localized: "Safe to delete", comment: "Risk legend title: safe risk level")
        case .review:
            String(localized: "Safe to delete, with attention", comment: "Risk legend title: review risk level")
        case .attention:
            String(localized: "Attention to delete", comment: "Risk legend title: attention risk level")
        case .caution:
            String(localized: "Not safe to delete", comment: "Risk legend title: caution risk level")
        }
    }

    var shortExplanation: String {
        switch self {
        case .safe:
            String(localized: "You can delete this freely. The system or the owning app recreates it automatically.", comment: "Risk explanation: safe risk level")
        case .review:
            String(localized: "You can delete this, but pay attention to what you lose — for example archives, crash symbols or cached data you may still need.", comment: "Risk explanation: review risk level")
        case .attention:
            String(localized: "Delete with care. This removes meaningful data or state (for example simulator apps and documents) that will not come back.", comment: "Risk explanation: attention risk level")
        case .caution:
            String(localized: "Do not delete this unless you know exactly what you are doing. Removing it can break tools or lose data permanently.", comment: "Risk explanation: caution risk level")
        }
    }

    /// Used for sorting: higher = safer.
    var sortRank: Int {
        switch self {
        case .safe: 4
        case .review: 3
        case .attention: 2
        case .caution: 1
        }
    }
}
