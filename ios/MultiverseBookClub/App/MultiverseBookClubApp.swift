import SwiftUI

@main
struct MultiverseBookClubApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            DemoView()
        }
    }
}
