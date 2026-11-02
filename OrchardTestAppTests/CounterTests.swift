import Testing

@testable import OrchardTestApp

struct CounterTests {
  @Test func startsAtZero() {
    let counter = Counter()
    #expect(counter.count == 0)
    #expect(counter.label == "Taps: 0")
  }

  @Test func incrementAddsOne() {
    var counter = Counter()
    counter.increment()
    #expect(counter.count == 1)
    #expect(counter.label == "Taps: 1")
  }
}
