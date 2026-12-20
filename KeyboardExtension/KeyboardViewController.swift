import UIKit
import Shared

class KeyboardViewController: UIInputViewController {
    private let recordButton = UIButton(type: .system)
    private let statusLabel = UILabel()
    private let resultTextView = UITextView()
    private var currentText = ""
    
    private let speechManager = SpeechRecognitionManager.shared
    private let translationService = TranslationService.shared
    private let ttsService = TTSService.shared
    
    // 目标语言，后续可做成选择器
    private var targetLanguage = "fr-FR"
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupSpeech()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // 状态标签
        statusLabel.text = "按住说话"
        statusLabel.textAlignment = .center
        statusLabel.font = .systemFont(ofSize: 14)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)
        
        // 结果显示
        resultTextView.isEditable = true
        resultTextView.font = .systemFont(ofSize: 16)
        resultTextView.layer.borderWidth = 0.5
        resultTextView.layer.borderColor = UIColor.separator.cgColor
        resultTextView.layer.cornerRadius = 8
        resultTextView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(resultTextView)
        
        // 录音按钮
        recordButton.setTitle("按住说话", for: .normal)
        recordButton.backgroundColor = .systemGreen
        recordButton.setTitleColor(.white, for: .normal)
        recordButton.layer.cornerRadius = 12
        recordButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(recordButton)
        
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleRecordPress(_:)))
        recordButton.addGestureRecognizer(longPress)
        
        NSLayoutConstraint.activate([
            statusLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 8),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            resultTextView.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 8),
            resultTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            resultTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            resultTextView.heightAnchor.constraint(equalToConstant: 60),
            
            recordButton.topAnchor.constraint(equalTo: resultTextView.bottomAnchor, constant: 12),
            recordButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            recordButton.widthAnchor.constraint(equalToConstant: 200),
            recordButton.heightAnchor.constraint(equalToConstant: 50),
            recordButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -16)
        ])
        
        // 添加基础字母键盘
        addAlphabetKeyboard()
    }
    
    private func setupSpeech() {
        speechManager.onResult = { [weak self] text in
            DispatchQueue.main.async {
                self?.currentText = text
                self?.resultTextView.text = text
            }
        }
        
        speechManager.onFinal = { [weak self] text in
            guard let self = self else { return }
            self.translateAndSpeak(text: text)
        }
        
        speechManager.onError = { [weak self] error in
            DispatchQueue.main.async {
                self?.statusLabel.text = "识别失败：\(error.localizedDescription)"
            }
        }
    }
    
    @objc private func handleRecordPress(_ gesture: UILongPressGestureRecognizer) {
        switch gesture.state {
        case .began:
            statusLabel.text = "正在录音..."
            speechManager.startRecording()
        case .ended, .cancelled:
            statusLabel.text = "正在识别..."
            speechManager.stopRecording()
        default:
            break
        }
    }
    
    private func translateAndSpeak(text: String) {
        statusLabel.text = "正在翻译..."
        translationService.translate(text: text, to: targetLanguage) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let translated):
                self.statusLabel.text = "翻译完成"
                self.resultTextView.text = translated
                self.ttsService.speak(text: translated, language: self.targetLanguage)
                // 自动插入到输入框
                self.textDocumentProxy.insertText(translated)
            case .failure(let error):
                self.statusLabel.text = "翻译失败：\(error.localizedDescription)"
            }
        }
    }
    
    // 基础字母键盘，保证打字可用
    private func addAlphabetKeyboard() {
        let keys = ["QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"]
        let keyHeight: CGFloat = 42
        let spacing: CGFloat = 6
        
        for (rowIndex, row) in keys.enumerated() {
            let stackView = UIStackView()
            stackView.axis = .horizontal
            stackView.distribution = .fillEqually
            stackView.spacing = spacing
            stackView.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(stackView)
            
            for char in row {
                let btn = UIButton(type: .system)
                btn.setTitle(String(char), for: .normal)
                btn.titleLabel?.font = .systemFont(ofSize: 18)
                btn.backgroundColor = .secondarySystemBackground
                btn.layer.cornerRadius = 6
                btn.addTarget(self, action: #selector(keyPressed(_:)), for: .touchUpInside)
                stackView.addArrangedSubview(btn)
            }
            
            NSLayoutConstraint.activate([
                stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: spacing),
                stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -spacing),
                stackView.topAnchor.constraint(equalTo: view.topAnchor, constant: CGFloat(rowIndex) * (keyHeight + spacing) + 8),
                stackView.heightAnchor.constraint(equalToConstant: keyHeight)
            ])
        }
        
        // 默认先显示键盘，录音区可加切换按钮控制显示
        resultTextView.isHidden = true
        recordButton.isHidden = true
        statusLabel.isHidden = true
    }
    
    @objc private func keyPressed(_ sender: UIButton) {
        guard let text = sender.title(for: .normal) else { return }
        textDocumentProxy.insertText(text.lowercased())
    }
}
