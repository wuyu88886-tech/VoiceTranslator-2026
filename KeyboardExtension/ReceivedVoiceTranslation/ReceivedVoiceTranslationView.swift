import SwiftUI

struct ReceivedVoiceTranslationView: View {
    @Binding var state: ReceivedVoiceState
    @Binding var recognizedText: String
    @Binding var translatedZh: String
    let elapsedText: String
    let volumeLabel: String
    let headphoneConnected: Bool
    let errorMessage: String?

    let onStart: () -> Void
    let onStop: () -> Void
    let onCancel: () -> Void
    let onRetryASR: () -> Void
    let onRetryTranslate: () -> Void
    let onPlayChinese: () -> Void
    let onCopyChinese: () -> Void
    let onReplyWithChinese: (String) -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button("返回", action: onClose).font(.caption)
                Spacer()
                Text("听语音翻译").font(.subheadline.weight(.semibold))
                Spacer()
            }

            if headphoneConnected {
                Text("当前可能连接了耳机。请拔掉耳机或关闭蓝牙，改用手机扬声器播放。")
                    .font(.caption2)
                    .foregroundStyle(.orange)
            }

            switch state {
            case .idle, .cancelled, .permissionCheck:
                Text("请切回 TikTok，使用扬声器播放对方语音。请不要使用耳机，不要静音。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("开始收音", action: onStart)
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)

            case .recording:
                Text("正在收音，请播放对方语音……").font(.caption.weight(.medium))
                HStack {
                    Text("录音时长：\(elapsedText)")
                    Spacer()
                    Text("音量状态：\(volumeLabel)")
                }
                .font(.caption2.monospacedDigit())
                HStack {
                    Button("停止并识别", action: onStop).buttonStyle(.borderedProminent)
                    Button("取消", action: onCancel).buttonStyle(.bordered)
                }

            case .processingASR:
                ProgressView("正在识别语音……").frame(maxWidth: .infinity)

            case .translating:
                ProgressView("正在翻译为中文……").frame(maxWidth: .infinity)

            case .error:
                Text(errorMessage ?? "处理失败，请重试。").font(.caption).foregroundStyle(.red)
                HStack {
                    Button("重试识别", action: onRetryASR).buttonStyle(.bordered)
                    Button("重新录音", action: onStart).buttonStyle(.borderedProminent)
                }

            case .result:
                TextField("对方原文", text: $recognizedText).textFieldStyle(.roundedBorder)
                TextField("中文翻译", text: $translatedZh).textFieldStyle(.roundedBorder)
                HStack(spacing: 6) {
                    Button("重识别", action: onRetryASR)
                    Button("重翻译", action: onRetryTranslate)
                    Button("播中文", action: onPlayChinese)
                    Button("复制", action: onCopyChinese)
                }
                .font(.caption2)
                Button("用这句话回复") { onReplyWithChinese(translatedZh) }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(10)
    }
}