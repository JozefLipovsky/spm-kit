import HomeFeature
import SwiftUI
import UserFeaeture

public struct AppRoot {
    public let name: String

    public init(name: String = "AppRoot") {
        self.name = name
    }
}

public struct AppRootView: View {
    public init() {}

    public var body: some View {
        TabView {
            HomeFeatureView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }

            UserFeaetureView()
                .tabItem {
                    Label("User", systemImage: "person")
                }
        }
    }
}

private extension AppRoot {
    func shouldNotBeAccessible() {
        print("do something")
    }
}
