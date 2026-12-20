import AVFoundation
import Speech
import SwiftUI

struct OnboardingPermissionsView: View {
    @State private var micGranted = false
    @State private var speechGranted = false

    var body: some View {
        List {
            Section("权限状态") {
                HStack {
                    Text("麦克风权限")
                    Spacer()
                    Button(micGranted ? "已授权" : "去授权") {
                        AVAudioApplication.requestRecordPermission { granted in
                            DispatchQueue.main.async { micGranted = granted }
                        }
                    }
                }
                HStack {
                    Text("语音识别权限")
                    Spacer()
                    Button(speechGranted ? "已授权" : "去授权") {
                        SFSpeechRecognizer.requestAuthorization { status in
                            DispatchQueue.main.async { speechGranted = (status == .authorized) }
                        }
                    }
                }
                Button("打开 iPhone 系统设置（启用键盘与完全访问）") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            }
            Section("隐私说明") {
                Text("仅在您主动按住录音或翻译时处理当前语句，绝不后台监听或收集密码输入。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("权限与启用引导")
    }
}