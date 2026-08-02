import SwiftUI

/// Thin horizontal bar showing an item's size relative to the largest item.
struct SizeBar: View {
    let fraction: Double
    var tint: Color = .accentColor

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.quaternary)
                Capsule()
                    .fill(tint.gradient)
                    .frame(width: max(3, proxy.size.width * fraction.clamped(to: 0...1)))
            }
        }
        .frame(height: 5)
        .animation(.smooth(duration: 0.4), value: fraction)
        .accessibilityHidden(true)
    }
}

extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}

#Preview {
    VStack(spacing: 10) {
        SizeBar(fraction: 0.8)
        SizeBar(fraction: 0.25, tint: .green)
        SizeBar(fraction: 0.02)
    }
    .padding()
    .frame(width: 240)
}
