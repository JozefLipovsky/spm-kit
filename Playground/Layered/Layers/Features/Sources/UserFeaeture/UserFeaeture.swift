import PersistanceStore
import ProviderSync
import SharedViews
import SwiftUI

public struct UserFeaeture {
    public let name: String
    public let test1: String
    public let test2: String
    public let test3: String

    public init(name: String = "UserFeaeture") {
        self.name = name
        self.test1 = SharedViews().name
        self.test2 = ProviderSync().name
        self.test3 = PersistanceStore().test
    }
}

public struct UserFeaetureView: View {
    private let feature: UserFeaeture

    public init(feature: UserFeaeture = UserFeaeture()) {
        self.feature = feature
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(feature.name)
            Text(feature.test1)
            Text(feature.test2)
            Text(feature.test3)
        }
    }
}

private extension UserFeaeture {
    func shouldNotBeAccessible() {
        print("do something")
    }
}
