import SwiftUI
import AVFoundation
import Speech

class VoiceSearchService: NSObject, ObservableObject, SFSpeechRecognizerDelegate {
    // MARK: - Published Properties
    @Published var recognizedText: String = ""
    @Published var isRecording: Bool = false
    @Published var errorMessage: String?
    @Published var isPressed: Bool = false
    
    // MARK: - Private Properties
    private let speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private var audioSession: AVAudioSession { AVAudioSession.sharedInstance() }
    
    // MARK: - Permission Properties
    var hasMicrophonePermission: Bool {
        audioSession.recordPermission == .granted
    }
    
    var hasSpeechRecognitionPermission: Bool {
        SFSpeechRecognizer.authorizationStatus() == .authorized
    }
    
    var allPermissionsGranted: Bool {
        hasMicrophonePermission && hasSpeechRecognitionPermission
    }
    
    // MARK: - Initialization
    override init() {
        // Ініціалізуємо розпізнавач для англійської мови
        self.speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        super.init()
        
        // Налаштовуємо делегат
        speechRecognizer?.delegate = self
        
        // Перевіряємо доступність
        checkAvailability()
        
        // Запитуємо дозволи при ініціалізації
        requestPermissionsIfNeeded()
    }
    
    deinit {
        stopRecording()
    }
    
    // MARK: - Public Methods
    
    /// Почати запис голосу
    func startRecording() -> Bool {
        // Перевірка доступності
        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            DispatchQueue.main.async {
                self.errorMessage = "Speech recognition is not available"
            }
            return false
        }
        
        // Перевірка дозволів
        guard hasMicrophonePermission else {
            DispatchQueue.main.async {
                self.errorMessage = "Microphone permission is required"
            }
            return false
        }
        
        guard hasSpeechRecognitionPermission else {
            DispatchQueue.main.async {
                self.errorMessage = "Speech recognition permission is required"
            }
            return false
        }
        
        // Зупинити попередній запис
        stopRecording()
        
        // Налаштування аудіосесії
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Audio session setup failed: \(error.localizedDescription)"
            }
            return false
        }
        
        // Створення запиту на розпізнавання
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else {
            DispatchQueue.main.async {
                self.errorMessage = "Unable to create recognition request"
            }
            return false
        }
        
        recognitionRequest.shouldReportPartialResults = true
        
        // Створення завдання розпізнавання
        recognitionTask = recognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let result = result {
                    let newText = result.bestTranscription.formattedString
                    if newText != self.recognizedText {
                        self.recognizedText = newText
                    }
                }
                
                // Зупинити запис при помилці або завершенні
                if let error = error {
                    self.errorMessage = "Recognition error: \(error.localizedDescription)"
                    self.stopRecording()
                } else if result?.isFinal == true {
                    self.stopRecording()
                }
            }
        }
        
        // Налаштування аудіопотоку
        let recordingFormat = audioEngine.inputNode.outputFormat(forBus: 0)
        audioEngine.inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            guard let self = self else { return }
            self.recognitionRequest?.append(buffer)
        }
        
        // Запуск аудіодвигуна
        do {
            try audioEngine.start()
            DispatchQueue.main.async {
                self.isRecording = true
                self.errorMessage = nil
            }
            return true
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to start audio engine: \(error.localizedDescription)"
            }
            stopRecording()
            return false
        }
    }
    
    /// Зупинити запис голосу
    func stopRecording() {
        // Зупинити аудіодвигун
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        
        // Завершити запит і завдання
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        
        // Очистити ресурси
        recognitionRequest = nil
        recognitionTask = nil
        
        // Деактивувати аудіосесію
        do {
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            print("Failed to deactivate audio session: \(error)")
        }
        
        // Оновити стан
        DispatchQueue.main.async {
            self.isRecording = false
        }
    }
    
    /// Запит усіх необхідних дозволів
    func requestPermissions(completion: @escaping (Bool) -> Void) {
        // Запит дозволу на використання мікрофона
        audioSession.requestRecordPermission { [weak self] micGranted in
            guard let self = self else {
                completion(false)
                return
            }
            
            if micGranted {
                // Запит дозволу на розпізнавання мови
                SFSpeechRecognizer.requestAuthorization { speechStatus in
                    DispatchQueue.main.async {
                        let speechGranted = speechStatus == .authorized
                        let allGranted = micGranted && speechGranted
                        
                        if !allGranted {
                            // Встановити відповідне повідомлення про помилку
                            if !micGranted {
                                self.errorMessage = "Microphone permission denied"
                            } else if !speechGranted {
                                switch speechStatus {
                                case .denied:
                                    self.errorMessage = "Speech recognition permission denied"
                                case .restricted:
                                    self.errorMessage = "Speech recognition restricted on this device"
                                case .notDetermined:
                                    self.errorMessage = "Speech recognition permission not determined"
                                default:
                                    self.errorMessage = "Speech recognition permission error"
                                }
                            }
                        }
                        
                        completion(allGranted)
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.errorMessage = "Microphone permission denied"
                    completion(false)
                }
            }
        }
    }
    
    /// Очистити розпізнаний текст
    func clearRecognizedText() {
        DispatchQueue.main.async {
            self.recognizedText = ""
        }
    }
    
    // MARK: - Permission Helper Methods
    
    /// Перевірити, чи потрібні дозволи
    func requestPermissionsIfNeeded() {
        if !allPermissionsGranted {
            requestPermissions { granted in
                print("Permissions granted: \(granted)")
            }
        }
    }
    
    /// Повернути статуси всіх дозволів
    func getPermissionStatus() -> (microphone: String, speechRecognition: String) {
        let micStatus: String
        switch audioSession.recordPermission {
        case .granted:
            micStatus = "granted"
        case .denied:
            micStatus = "denied"
        case .undetermined:
            micStatus = "undetermined"
        @unknown default:
            micStatus = "unknown"
        }
        
        let speechStatus: String
        switch SFSpeechRecognizer.authorizationStatus() {
        case .authorized:
            speechStatus = "authorized"
        case .denied:
            speechStatus = "denied"
        case .restricted:
            speechStatus = "restricted"
        case .notDetermined:
            speechStatus = "notDetermined"
        @unknown default:
            speechStatus = "unknown"
        }
        
        return (micStatus, speechStatus)
    }
    
    /// Відкрити налаштування додатку
    func openAppSettings() {
        guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else { return }
        
        if UIApplication.shared.canOpenURL(settingsURL) {
            UIApplication.shared.open(settingsURL)
        }
    }
    
    // MARK: - SFSpeechRecognizerDelegate
    
    func speechRecognizer(_ speechRecognizer: SFSpeechRecognizer, availabilityDidChange available: Bool) {
        DispatchQueue.main.async {
            if !available && self.isRecording {
                self.errorMessage = "Speech recognition became unavailable"
                self.stopRecording()
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func checkAvailability() {
        guard let recognizer = speechRecognizer else {
            errorMessage = "Speech recognizer for English is not available"
            return
        }
        
        if !recognizer.isAvailable {
            errorMessage = "Speech recognition is not available at the moment"
        }
    }
    
    private func resetAudioSession() {
        do {
            try audioSession.setCategory(.playback, mode: .default, options: [])
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            print("Failed to reset audio session: \(error)")
        }
    }
}

// MARK: - Convenience Extension for HomeView
extension VoiceSearchService {
    /// Запит дозволів з автоматичним запуском запису після надання
    func requestPermissionsWithAutoStart(completion: @escaping (Bool) -> Void) {
        requestPermissions { [weak self] granted in
            guard let self = self else {
                completion(false)
                return
            }
            
            if granted {
                // Автоматично почати запис через 0.5 секунди
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    _ = self.startRecording()
                    completion(true)
                }
            } else {
                completion(false)
            }
        }
    }
    
    /// Перевірка готовності до запису
    var isReadyToRecord: Bool {
        guard let recognizer = speechRecognizer else { return false }
        return recognizer.isAvailable && allPermissionsGranted
    }
    
    /// Отримати статус готовності до запису
    func getReadinessStatus() -> (isReady: Bool, message: String?) {
        guard let recognizer = speechRecognizer else {
            return (false, "Speech recognizer not available")
        }
        
        if !recognizer.isAvailable {
            return (false, "Speech recognition is not available")
        }
        
        if !hasMicrophonePermission {
            return (false, "Microphone permission required")
        }
        
        if !hasSpeechRecognitionPermission {
            return (false, "Speech recognition permission required")
        }
        
        return (true, nil)
    }
}
