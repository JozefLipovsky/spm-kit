import DTOs

public struct PersistanceStore {
    public let name: String
    public let test: String

    public init(name: String = "PersistanceStore") {
        self.name = name
        self.test = DTOs().name
    }
}

private extension PersistanceStore {
    func shouldNotBeAccessible() {
        print("do something")
    }
}
