import SwiftUI

@main
struct LensLingoApp: App {
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var wikiService = WikipediaService()
    @StateObject private var translator = Translator()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(cameraManager)
                .environmentObject(wikiService)
                .environmentObject(translator)
        }
    }
}
