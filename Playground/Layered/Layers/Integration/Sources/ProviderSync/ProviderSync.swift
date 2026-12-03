public struct ProviderSync {
    public let name: String

    public init(name: String = "ProviderSync") {
        self.name = name
    }
}

private extension ProviderSync {
    func shouldNotBeAccessible() {
        print("do something")
    }
}
