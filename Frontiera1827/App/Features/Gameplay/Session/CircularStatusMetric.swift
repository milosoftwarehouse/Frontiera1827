import SwiftUI

struct CircularStatusMetric: View {
    let title: String
    let value: Double
    let icon: String
    var inverse = false
    var valueDescription: String?

    private var clampedValue: Double { min(max(value, 0), 100) }
    private var darkInk: Color { Color(red: 0.055, green: 0.045, blue: 0.03) }
    private var parchmentLight: Color { Color(red: 0.94, green: 0.86, blue: 0.70) }
    private var gold: Color { Color(red: 0.66, green: 0.45, blue: 0.21) }

    private var tint: Color {
        inverse ? gold : Color(red: 0.35, green: 0.48, blue: 0.28)
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(darkInk.opacity(0.12), lineWidth: 5)

                Circle()
                    .trim(from: 0, to: clampedValue / 100)
                    .stroke(tint, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(darkInk)
            }
            .frame(width: 42, height: 42)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 10, weight: .bold, design: .serif))
                    .tracking(0.5)
                    .foregroundStyle(darkInk)

                Text(valueDescription ?? "\(Int(clampedValue))%")
                    .font(.system(size: 12, weight: .semibold, design: .serif))
                    .foregroundStyle(darkInk.opacity(0.75))
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(parchmentLight.opacity(0.6), in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(valueDescription ?? "\(Int(clampedValue)) percent")")
    }
}
