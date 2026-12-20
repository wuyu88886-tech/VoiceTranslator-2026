import SwiftUI

@main
struct VoiceTranslatorApp: App {
    @State private var pendingRecordLang: String?

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                OnboardingPermissionsView()
                    .navigationTitle("声译键盘")
            }
            .onOpenURL { url in
                guard url.scheme == "voxkey", url.host == "record" else { return }
                let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
                pendingRecordLang = components?.queryItems?.first(where: { $0.name == "lang" })?.value ?? "fr-FR"
            }
        }
    }
}
