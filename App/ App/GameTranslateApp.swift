import ReplayKit
import Vision
import UserNotifications

class SampleHandler: RPBroadcastSampleHandler {
    // ===== CHỈNH Ở ĐÂY =====
    private let targetLang = "vi"          // ngôn ngữ muốn dịch sang
    private let interval: TimeInterval = 2 // giây giữa 2 lần quét
    // Vùng quét (0-1, gốc ở góc dưới-trái). Mặc định: 40% phía dưới màn hình (phụ đề/hội thoại)
    private let region = CGRect(x: 0, y: 0, width: 1, height: 0.4)
    // =======================

    private var last = Date.distantPast
    private var lastText = ""
    private var busy = false

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {}

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer,
                                      with type: RPSampleBufferType) {
        guard type == .video, !busy,
              Date().timeIntervalSince(last) > interval,
              let pb = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        last = Date()
        busy = true

        let req = VNRecognizeTextRequest { [weak self] r, _ in
            guard let self else { return }
            let text = (r.results as? [VNRecognizedTextObservation])?
                .compactMap { $0.topCandidates(1).first?.string }
                .joined(separator: " ") ?? ""
            guard text.count >= 3, text != self.lastText else {
                self.busy = false
                return
            }
            self.lastText = text
            self.translate(text)
        }
        req.recognitionLevel = .fast
        req.usesLanguageCorrection = false
        req.regionOfInterest = region

        let handler = VNImageRequestHandler(cvPixelBuffer: pb, options: [:])
        DispatchQueue.global(qos: .utility).async { [weak self] in
            do { try handler.perform([req]) } catch { self?.busy = false }
        }
    }

    private func translate(_ text: String) {
        var comps = URLComponents(string: "https://translate.googleapis.com/translate_a/single")!
        comps.queryItems = [
            .init(name: "client", value: "gtx"),
            .init(name: "sl", value: "auto"),
            .init(name: "tl", value: targetLang),
            .init(name: "dt", value: "t"),
            .init(name: "q", value: text)
        ]
        guard let url = comps.url else { busy = false; return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            defer { self?.busy = false }
            guard let data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [Any],
                  let parts = json.first as? [[Any]] else { return }
            let result = parts.compactMap { $0.first as? String }.joined()
            if !result.isEmpty { self?.notify(result) }
        }.resume()
    }

    private func notify(_ text: String) {
        let c = UNMutableNotificationContent()
        c.title = "Bản dịch"
        c.body = text
        let req = UNNotificationRequest(identifier: "tr", content: c, trigger: nil)
        UNUserNotificationCenter.current().add(req)
    }
}
