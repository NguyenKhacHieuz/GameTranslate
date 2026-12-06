import SwiftUI
import ReplayKit
import UserNotifications

@main
struct GameTranslateApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Dịch màn hình khi chơi game")
                .font(.title2).bold()
            Text("1. Bấm Cho phép thông báo\n2. Bấm biểu tượng bên dưới → Bắt đầu phát sóng\n3. Mở game. Bản dịch hiện bằng thông báo.")
                .multilineTextAlignment(.leading)
            Button("Cho phép thông báo") {
                UNUserNotificationCenter.current()
                    .requestAuthorization(options: [.alert, .sound]) { _, _ in }
            }
            .buttonStyle(.borderedProminent)
            BroadcastPicker()
                .frame(width: 80, height: 80)
        }
        .padding()
    }
}

struct BroadcastPicker: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let v = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        v.preferredExtension = (Bundle.main.bundleIdentifier ?? "") + ".broadcast"
        v.showsMicrophoneButton = false
        return v
    }
    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}
