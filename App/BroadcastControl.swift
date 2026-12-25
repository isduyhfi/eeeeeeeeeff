import SwiftUI
import ReplayKit
import UIKit

struct BroadcastControl: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("屏幕广播").font(.headline)
            if #available(iOS 12.0, *) {
                BroadcastPickerRepresentable()
                    .frame(width: 64, height: 64)
            }
            Text("点击系统广播按钮，选择 YoujinBroadcastExtension，并确认开始广播。")
                .font(.caption).foregroundStyle(.secondary)
        }.padding().frame(maxWidth: .infinity, alignment: .leading)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

struct BroadcastPickerRepresentable: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let picker = RPSystemBroadcastPickerView(frame: .zero)
        picker.preferredExtension = "com.example.youjinmahjongai.broadcast"
        picker.showsMicrophoneButton = false
        return picker
    }

    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}
