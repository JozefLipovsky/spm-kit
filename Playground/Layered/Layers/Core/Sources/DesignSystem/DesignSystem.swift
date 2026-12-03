public struct DesignSystem {
    public let name: String

    public init(name: String = "DesignSystem") {
        self.name = name
    }
}

private extension DesignSystem {
    func shouldNotBeAccessible() {
        print("do something")
    }
}
