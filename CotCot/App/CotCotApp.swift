import SwiftUI

@main
struct CotCotApp: App {
    @StateObject private var gameModel = GameModel()

    var body: some Scene {
        WindowGroup {
            AppRouterView()
                .environmentObject(gameModel)
                .preferredColorScheme(.light)
                .onAppear { gameModel.bootstrap() }
        }
    }
}
