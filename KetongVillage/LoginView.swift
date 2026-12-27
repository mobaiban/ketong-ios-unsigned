import SwiftUI

struct LoginView: View {
    @ObservedObject var session: AppSession
    @State private var username = ""
    @State private var password = ""
    @State private var showPwd = false
    @State private var errorMsg = ""
    @State private var busy = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.055, green: 0.545, blue: 0.420),
                                    Color(red: 0.043, green: 0.431, blue: 0.333),
                                    Color(red: 0.027, green: 0.275, blue: 0.227)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .edgesIgnoringSafeArea(.all)
            ScrollView {
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("科")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 58, height: 58)
                            .background(Color(red: 0.051, green: 0.478, blue: 0.373))
                            .cornerRadius(16)
                        Text("许村镇科同村")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundColor(Color(red: 0.075, green: 0.231, blue: 0.196))
                        Text("智慧村务 · 数字乡村平台")
                            .font(.system(size: 12))
                            .foregroundColor(Color(red: 0.42, green: 0.54, blue: 0.50))
                            .padding(.bottom, 10)

                        TextField("请输入用户名", text: $username)
                            .textContentType(.username)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                            .font(.system(size: 15))
                            .padding(.horizontal, 14).padding(.vertical, 12)
                            .background(Color.white)
                            .overlay(RoundedRectangle(cornerRadius: 9)
                                        .stroke(Color(red: 0.84, green: 0.89, blue: 0.88), lineWidth: 1))
                            .cornerRadius(9)

                        HStack {
                            Group {
                                if showPwd {
                                    TextField("请输入密码", text: $password)
                                } else {
                                    SecureField("请输入密码", text: $password)
                                }
                            }
                            .textContentType(.password)
                            .font(.system(size: 15))
                            Button(showPwd ? "隐藏" : "显示") { showPwd.toggle() }
                                .font(.system(size: 12))
                                .foregroundColor(Color(red: 0.42, green: 0.54, blue: 0.50))
                        }
                        .padding(.horizontal, 14).padding(.vertical, 12)
                        .background(Color.white)
                        .overlay(RoundedRectangle(cornerRadius: 9)
                                    .stroke(Color(red: 0.84, green: 0.89, blue: 0.88), lineWidth: 1))
                        .cornerRadius(9)

                        HStack {
                            Button("用户协议与隐私政策") {
                                if let url = URL(string: AppConfig.privacy) { UIApplication.shared.open(url) }
                            }
                            .font(.system(size: 11))
                            .foregroundColor(Color(red: 0.051, green: 0.478, blue: 0.373))
                            Spacer()
                        }

                        Text(errorMsg)
                            .font(.system(size: 12))
                            .foregroundColor(Color(red: 0.75, green: 0.22, blue: 0.17))
                            .frame(minHeight: 20)

                        Button(action: doLogin) {
                            HStack {
                                if busy { ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white)) }
                                Text(busy ? "登录中…" : "登 录")
                                    .font(.system(size: 15, weight: .bold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(red: 0.051, green: 0.478, blue: 0.373))
                            .cornerRadius(10)
                            .foregroundColor(.white)
                        }
                        .disabled(busy)
                    }
                    .padding(26)
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(radius: 12)
                    .frame(maxWidth: 420)

                    Text("数据实时同步 · 多人共享\n版本 1.0.0")
                        .font(.system(size: 10))
                        .multilineTextAlignment(.center)
                        .foregroundColor(Color.white.opacity(0.75))
                        .padding(.top, 22)
                }
                .padding(20)
                .frame(maxWidth: .infinity, minHeight: UIScreen.main.bounds.height)
            }
        }
        .onAppear { username = session.lastUser }
    }

    private func doLogin() {
        let u = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !u.isEmpty && !password.isEmpty else {
            errorMsg = "请输入用户名和密码"; return
        }
        busy = true
        errorMsg = ""
        Net.request(method: "POST",
                    path: "/api/login?sharecode=" + AppConfig.shareCode,
                    body: ["username": u, "password": password]) { result in
            DispatchQueue.main.async {
                busy = false
                switch result {
                case .success(let obj):
                    if obj["ok"] as? Bool == true,
                       let data = obj["data"] as? [String: Any],
                       let token = data["token"] as? String {
                        session.signIn(token: token, user: u)
                    } else {
                        errorMsg = (obj["msg"] as? String) ?? "用户名或密码不正确"
                    }
                case .failure:
                    errorMsg = "无法连接服务器，请检查网络"
                }
            }
        }
    }
}
