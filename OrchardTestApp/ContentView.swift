import SwiftUI

/// The only screen: a label with the tap count, and a button that adds one.
struct ContentView: View {
  @State private var counter = Counter()

  var body: some View {
    VStack(spacing: 24) {
      Text(counter.label)
        .font(.largeTitle)
        .monospacedDigit()
        .accessibilityIdentifier(AccessibilityID.tapCount)
      Button("Tap me") {
        counter.increment()
      }
      .buttonStyle(.borderedProminent)
      .controlSize(.large)
      .accessibilityIdentifier(AccessibilityID.tapButton)
    }
    .padding()
  }
}

/// Identifiers that the UI tests use to find the views.
enum AccessibilityID {
  static let tapCount = "tapCount"
  static let tapButton = "tapButton"
}

#Preview {
  ContentView()
}
