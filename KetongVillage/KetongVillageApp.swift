import SwiftUI

enum AppStage { case splash, login, main }

final class AppSession: ObservableObject {
    @Published var stage: AppStage = .splash
    @Published var token: String = ""
    private let kToken = "kt_app_token"
    private let kUser = "kt_last_user"

    var lastUser: String { UserDefaults.standard.string(forKey: kUser) ?? "" }

    func restore() {
        if let t = UserDefaults.standard.string(forKey: kToken), !t.isEmpty {
            token = t
            Net.request(method: "GET", path: "/api/me?sharecode=" + AppConfig.shareCode, token: t) { res in
                let ok = (try? res.get())?["ok"] as? Bool ?? false
                DispatchQueue.main.async { self.stage = ok ? .main : .login }
            }
        } else {
            DispatchQueue.main.async { self.stage = .login }
        }
    }

    func signIn(token: String, user: String) {
        self.token = token
        UserDefaults.standard.set(token, forKey: kToken)
        UserDefaults.standard.set(user, forKey: kUser)
        DispatchQueue.main.async { self.stage = .main }
    }

    func signOut() {
        token = ""
        UserDefaults.standard.removeObject(forKey: kToken)
        DispatchQueue.main.async { self.stage = .login }
    }
}

@main
struct KetongVillageApp: App {
    @StateObject private var session = AppSession()
    var body: some Scene {
        WindowGroup {
            Group {
                switch session.stage {
                case .splash: SplashView(session: session)
                case .login:  LoginView(session: session)
                case .main:   MainWebView(session: session)
                }
            }
            .edgesIgnoringSafeArea(.all)
        }
    }
}
