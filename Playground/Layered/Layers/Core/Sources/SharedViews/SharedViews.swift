public struct SharedViews {
    public let name: String

    public init(name: String = "SharedViews") {
        self.name = name
    }
}

private extension SharedViews {
    func shouldNotBeAccessible() {
        print("do something")
    }
}
