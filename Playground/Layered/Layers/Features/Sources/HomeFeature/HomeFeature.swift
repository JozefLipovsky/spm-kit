import SwiftUI

public struct HomeFeature {
    public let name: String

    public init(name: String = "HomeFeature") {
        self.name = name
    }
}

public struct HomeFeatureView: View {
    private let feature: HomeFeature

    public init(feature: HomeFeature = HomeFeature()) {
        self.feature = feature
    }

    public var body: some View {
        Text(feature.name)
    }
}

private extension HomeFeature {
    func shouldNotBeAccessible() {
        print("do something")
    }
}
