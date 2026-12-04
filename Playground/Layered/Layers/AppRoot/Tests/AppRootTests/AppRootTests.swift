import Testing

@Suite
struct AppRootTestsTests {
    @Test("AppRootTests tests")
    func example() {
        #expect(42 == 17 + 25)
    }
}
