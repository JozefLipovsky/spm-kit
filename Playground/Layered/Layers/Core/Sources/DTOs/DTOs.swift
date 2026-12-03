public struct DTOs {
    public let name: String

    public init(name: String = "DTOs") {
        self.name = name
    }
}

private extension DTOs {
    func shouldNotBeAccessible() {
        print("do something")
    }
}
