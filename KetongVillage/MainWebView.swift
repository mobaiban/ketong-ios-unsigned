import SwiftUI
import WebKit

struct MainWebView: View {
    @ObservedObject var session: AppSession
    @State private var progress: Double = 0
    var body: some View {
        ZStack(alignment: .top) {
            WebViewContainer(token: session.token, progress: $progress)
            if progress < 1.0 {
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: Color(red: 0.051, green: 0.478, blue: 0.373)))
                    .frame(height: 3)
            }
        }
    }
}

struct WebViewContainer: UIViewRepresentable {
    let token: String
    @Binding var progress: Double

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> WKWebView {
        let cfg = WKWebViewConfiguration()
        cfg.preferences.javaScriptEnabled = true
        cfg.preferences.javaScriptCanOpenWindowsAutomatically = true
        let js = "try{localStorage.setItem('kt_token','" + token + "');" +
                 "localStorage.setItem('wb_sharecode','" + AppConfig.shareCode + "');}catch(e){}"
        cfg.userContentController.addUserScript(
            WKUserScript(source: js, injectionTime: .atDocumentStart, forMainFrameOnly: true)
        )
        let web = WKWebView(frame: .zero, configuration: cfg)
        web.backgroundColor = UIColor(red: 0.957, green: 0.965, blue: 0.976, alpha: 1)
        web.scrollView.bounces = false
        web.scrollView.pinchGestureRecognizer?.isEnabled = false
        web.allowsBackForwardNavigationGestures = true
        web.uiDelegate = context.coordinator
        context.coordinator.web = web
        if let url = URL(string: AppConfig.home) {
            web.load(URLRequest(url: url))
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKUIDelegate, WKNavigationDelegate {
        weak var web: WKWebView?
        let parent: WebViewContainer
        var pickerDelegate: FilePickerDelegate?
        init(_ parent: WebViewContainer) { self.parent = parent }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            DispatchQueue.main.async { self.parent.progress = 1.0 }
        }
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            DispatchQueue.main.async { self.parent.progress = 1.0 }
        }
        // 支持 <input type="file"> 上传（如视频制作）；仅在 iOS 18.4+ SDK（Swift 6.1+）中编译
        #if compiler(>=6.1)
        @available(iOS 18.4, *)
        func webView(_ webView: WKWebView,
                     runOpenPanelWith parameters: WKOpenPanelParameters,
                     initiatedByFrame frame: WKFrameInfo,
                     completionHandler: @escaping ([URL]?) -> Void) {
            let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)
            picker.allowsMultipleSelection = parameters.allowsMultipleSelection
            let dlg = FilePickerDelegate(handler: completionHandler)
            pickerDelegate = dlg
            dlg.onDone = { [weak self] in self?.pickerDelegate = nil }
            picker.delegate = dlg
            let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
            scene?.windows.first?.rootViewController?.present(picker, animated: true)
        }
        #endif
    }

    final class FilePickerDelegate: NSObject, UIDocumentPickerDelegate {
        let handler: ([URL]?) -> Void
        var onDone: (() -> Void)?
        init(handler: @escaping ([URL]?) -> Void) { self.handler = handler }
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            handler(urls); onDone?()
        }
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            handler(nil); onDone?()
        }
    }
}
