/// Counts the taps on the button of the main screen.
struct Counter: Equatable {
  private(set) var count = 0

  /// The text of the label on the main screen.
  var label: String {
    "Taps: \(count)"
  }

  mutating func increment() {
    count += 1
  }
}
