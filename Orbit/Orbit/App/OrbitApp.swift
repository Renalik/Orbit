import SwiftUI
import SwiftData

@main
struct OrbitApp: App {
    @State private var themeManager = ThemeManager()
    @State private var languageManager = LanguageManager()

    private let container: ModelContainer

    init() {
        let container = OrbitModelContainer.make()
        self.container = container
        DataBootstrap.run(in: container.mainContext)
        DayMaintenance.run(in: container.mainContext)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(themeManager)
                .environment(languageManager)
        }
        .modelContainer(container)
    }
}
