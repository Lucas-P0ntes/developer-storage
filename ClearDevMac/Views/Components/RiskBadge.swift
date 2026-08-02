import SwiftUI

/// Colored capsule showing the risk level of an item.
struct RiskBadge: View {
    let risk: RiskLevel
    var compact = false

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: risk.symbolName)
                .imageScale(.small)
                .foregroundStyle(risk.color)
            if !compact {
                Text(risk.label)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                    .foregroundStyle(risk.isEmphasized ? risk.color : .secondary)
            }
        }
        .padding(.horizontal, compact ? 5 : 8)
        .padding(.vertical, 3)
        .overlay {
            Capsule()
                .strokeBorder(risk.isEmphasized ? risk.color.opacity(0.4) : .secondary.opacity(0.25), lineWidth: 1)
        }
        .help(risk.shortExplanation)
        .accessibilityLabel(risk.legendTitle)
        .accessibilityHint(risk.shortExplanation)
    }
}

/// Legend explaining what each risk level means.
struct RiskLegend: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Safety Legend")
                .font(.subheadline.weight(.semibold))

            ForEach(RiskLevel.allCases) { risk in
                HStack(alignment: .top, spacing: 10) {
                    RiskBadge(risk: risk)
                    Text(risk.shortExplanation)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(.separator, lineWidth: 0.5)
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Safety legend")
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 16) {
        RiskBadge(risk: .safe)
        RiskBadge(risk: .review)
        RiskBadge(risk: .attention)
        RiskBadge(risk: .caution, compact: true)
        RiskLegend()
    }
    .padding()
    .frame(width: 480)
}
