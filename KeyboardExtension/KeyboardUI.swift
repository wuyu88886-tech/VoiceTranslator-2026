import SwiftUI

struct KeyboardUI: View {
    let hasFullAccess: () -> Bool
    let onInsertText: (String) -> Void
    let onNextKeyboard: () -> Void
    let onOpenURL: (URL) -> Void

    @State private var prefs = AppGroupStore.shared.loadPreferences()
    @State private var sourceText = ""
    @State private var translatedText = ""
    @State private var isRecording = false
    @State private var isCancelling = false
    @State private var statusMessage = "就绪"

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Picker("目标语言", selection: $prefs.targetLanguageCode) {
                    ForEach(LanguageConfig.supportedLanguages) { lang in
                        Text(lang.label).tag(lang.code)
                    }
                }
                .pickerStyle(.menu)
                Spacer()
                Text(statusMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button(action: onNextKeyboard) {
                    Image(systemName: "globe")
                }
            }

            HStack(spacing: 8) {
                TextField("中文原文（可编辑）", text: $sourceText)
                    .textFieldStyle(.roundedBorder)
                TextField("外语译文", text: $translatedText)
                    .textFieldStyle(.roundedBorder)
                Button("插入") {
                    if !translatedText.isEmpty { onInsertText(translatedText) }
                }
                .buttonStyle(.borderedProminent)
            }

            Text(isCancelling ? "松开取消录音" : isRecording ? "正在录音，松开识别…" : "按住说话，上滑取消")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(isCancelling ? Color.red : isRecording ? Color.blue.opacity(0.85) : Color.blue)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            if !hasFullAccess() {
                                if let url = URL(string: "voxkey://record?lang=\(prefs.targetLanguageCode)") {
                                    onOpenURL(url)
                                }
                                return
                            }
                            if !isRecording { isRecording = true }
                            isCancelling = value.translation.height < -56
                        }
                        .onEnded { _ in
                            let cancelled = isCancelling
                            isRecording = false
                            isCancelling = false
                            statusMessage = cancelled ? "已取消" : "识别中…"
                        }
                )
        }
        .padding(10)
        .onAppear {
            if let pending = AppGroupStore.shared.consumePendingTranscript() {
                sourceText = pending
            }
        }
    }
}