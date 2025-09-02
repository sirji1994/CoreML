import SwiftUI

struct ImagePlaceholderView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .strokeBorder(.secondary, style: StrokeStyle(lineWidth: 1, dash: [6]))
            .frame(maxWidth: .infinity)
            .frame(height: 240)
            .overlay(
                VStack(spacing: 8) {
                    Image(systemName: "photo")
                        .resizable()
                        .imageScale(.large)
                        .foregroundStyle(.secondary)
                        .frame(width: 90, height: 70)
                    Text("No photo selected")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
            )
            .accessibilityLabel(Text("No photo selected"))
    }
}


