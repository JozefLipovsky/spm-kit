import Testing

@Suite
struct RootFeatureTestsTests {
    @Test("RootFeatureTests tests")
    func example() {
        #expect(42 == 17 + 25)
    }
}
