import SwiftUI

struct SplashView: View {
    @ObservedObject var session: AppSession
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.055, green: 0.541, blue: 0.416),
                                    Color(red: 0.043, green: 0.431, blue: 0.333),
                                    Color(red: 0.027, green: 0.275, blue: 0.227)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .edgesIgnoringSafeArea(.all)
            VStack(spacing: 14) {
                Text("科")
                    .font(.system(size: 42, weight: .bold))
                    .foregroundColor(Color(red: 0.043, green: 0.431, blue: 0.333))
                    .frame(width: 96, height: 96)
                    .background(Color.white)
                    .cornerRadius(26)
                    .shadow(radius: 14)
                Text("许村镇科同村")
                    .font(.system(size: 23, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 16)
                Text("智慧村务驾驶舱")
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.82))
                    .tracking(4)
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .padding(.top, 30)
                Text("正在启动应用…")
                    .font(.system(size: 11))
                    .foregroundColor(Color.white.opacity(0.72))
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            session.restore()
        }
    }
}
