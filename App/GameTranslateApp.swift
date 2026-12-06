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
    @StateObject private var holder = PickerHolder()

    var body: some View {
        VStack(spacing: 20) {
            Text("Dịch màn hình khi chơi game")
                .font(.title2).bold()
            Text("1. Bấm Cho phép thông báo (làm một lần)\n2. Bấm Bắt đầu dịch, rồi chọn Bắt đầu phát sóng\n3. Mở game. Bản dịch hiện bằng thông báo.")
                .multilineTextAlignment(.leading)
            Button("Cho phép thông báo") {
                UNUserNotificationCenter.current()
                    .requestAuthorization(options: [.alert, .sound]) { _, _ in }
            }
            .buttonStyle(.bordered)
            Button("Bắt đầu dịch") {
                holder.trigger()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
        .background(PickerHost(holder: holder).frame(width: 1, height: 1).opacity(0.02))
    }
}

final class PickerHolder: ObservableObject {
    let picker: RPSystemBroadcastPickerView

    init() {
        picker = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
        picker.preferredExtension = (Bundle.main.bundleIdentifier ?? "") + ".broadcast"
        picker.showsMicrophoneButton = false
    }

    func trigger() {
        for case let b as UIButton in picker.subviews {
            b.sendActions(for: .allTouchEvents)
        }
    }
}

struct PickerHost: UIViewRepresentable {
    let holder: PickerHolder
    func makeUIView(context: Context) -> UIView { holder.picker }
    func updateUIView(_ uiView: UIView, context: Context) {}
}
