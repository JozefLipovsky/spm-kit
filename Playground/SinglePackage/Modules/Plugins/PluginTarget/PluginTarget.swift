import PackagePlugin

@main
struct PluginTarget: CommandPlugin {
    func performCommand(context: PluginContext, arguments: [String]) async throws {
        print("Hello from PluginTarget!")
    }
}
