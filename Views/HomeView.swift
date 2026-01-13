import SwiftUI
import Combine
import AVFoundation
import Speech

struct HomeView: View {
    // MARK: - State Properties
    @StateObject private var store = VocabularyStore()
    @StateObject private var voiceSearchService = VoiceSearchService()
    @State private var searchText = ""
    @State private var showingAddWord = false
    @State private var selectedWord: Word?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var isSearchFieldFocused = false
    @State private var showingPermissionAlert = false
    @State private var isRecordingButtonPressed = false
    
    // MARK: - View Body
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Section
                    VStack {
                        Text("Learn English Easy")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                    }
                    .padding(.top)
                    
                    // Progress Section
                    VStack {
                        Text("\(store.learnedWordsCount) words learned")
                            .font(.title2)
                            .fontWeight(.semibold)
                        ProgressView(value: store.learningProgress)
                            .frame(width: 200)
                            .padding(.top, 2)
                        Text("\(store.totalWordsCount) total words")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    // Search Section
                    HStack(spacing: 10) {
                        HStack(spacing: 0) {
                            HStack {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.gray)
                                
                                TextField("Type any word...", text: $searchText) { isEditing in
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        isSearchFieldFocused = isEditing
                                    }
                                }
                                .textFieldStyle(PlainTextFieldStyle())
                                .onSubmit {
                                    searchForWord()
                                }
                                .submitLabel(.search)
                                .disabled(isLoading)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                            }
                            .padding(.leading, 12)
                            
                            // Go button
                            if !searchText.isEmpty && !voiceSearchService.isRecording {
                                Button(action: searchForWord) {
                                    if isLoading {
                                        ProgressView()
                                            .scaleEffect(0.7)
                                            .tint(.white)
                                            .frame(width: 60, height: 40)
                                    } else {
                                        Text("Go")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.white)
                                            .frame(width: 60, height: 40)
                                    }
                                }
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.blue, Color.purple]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(10)
                                .padding(.trailing, 4)
                                .disabled(isLoading)
                                .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .frame(height: 50)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            isSearchFieldFocused ? Color.blue : Color.clear,
                                            isSearchFieldFocused ? Color.purple : Color.clear
                                        ]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: isSearchFieldFocused ? 3 : 0
                                )
                                .animation(.easeInOut(duration: 0.3), value: isSearchFieldFocused)
                        )
                        
                        // Voice search button
                        VoiceSearchButton(
                            isRecording: voiceSearchService.isRecording,
                            recognizedText: voiceSearchService.recognizedText,
                            isPressed: $isRecordingButtonPressed
                        )
                        .onLongPressGesture(
                            minimumDuration: 0.5,
                            maximumDistance: 50,
                            pressing: { pressing in
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                    isRecordingButtonPressed = pressing
                                }
                                
                                if pressing {
                                    startVoiceSearch()
                                } else {
                                    stopVoiceSearch()
                                }
                            },
                            perform: {}
                        )
                        .frame(width: 50, height: 50)
                    }
                    
                    // Recognized text
                    if !voiceSearchService.recognizedText.isEmpty {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Recognized:")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Text(voiceSearchService.recognizedText)
                                .font(.body)
                                .fontWeight(.medium)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .transition(.opacity)
                        }
                    }
                    
                    // Recording indicator
                    if voiceSearchService.isRecording {
                        VoiceRecordingIndicator()
                            .padding(.top, 10)
                            .transition(.scale.combined(with: .opacity))
                    }
                    
                    // Loading indicator
                    if isLoading {
                        VStack(spacing: 10) {
                            ProgressView()
                                .scaleEffect(1.2)
                            
                            Text("Translating...")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 10)
                        .transition(.opacity)
                    }
                    
                    // Error message
                    if let errorMessage = errorMessage {
                        ErrorMessageView(message: errorMessage)
                            .transition(.opacity)
                    }
                    
                    // Hint section
                    if searchText.isEmpty && !isLoading && errorMessage == nil && !voiceSearchService.isRecording {
                        VStack(spacing: 15) {
                            Image(systemName: "text.magnifyingglass")
                                .font(.largeTitle)
                                .foregroundColor(.gray.opacity(0.5))
                            
                            VStack(spacing: 5) {
                                Text("Type a word to translate")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text("or hold the microphone button to speak")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .padding(.top, 40)
                        .transition(.opacity)
                    }
                    
                    // Recently added words
                    if !store.words.isEmpty && !isLoading && errorMessage == nil && !voiceSearchService.isRecording {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Recently Added")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                if store.words.count > 3 {
                                    NavigationLink(destination: AllWordsView(store: store)) {
                                        Text("See All")
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .foregroundColor(.blue)
                                    }
                                }
                            }
                            
                            ForEach(store.recentWords(3)) { word in
                                WordCardView(word: word, onLearnTapped: {
                                    store.markWordAsLearned(word)
                                })
                            }
                        }
                        .padding(.vertical, 10)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal)
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAddWord) {
                if let word = selectedWord {
                    WordDetailView(word: word, store: store)
                }
            }
            .alert("Permissions Required", isPresented: $showingPermissionAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Settings") {
                    openAppSettings()
                }
                Button("Grant Access") {
                    requestPermissions()
                }
            } message: {
                Text("To use voice search, please allow microphone access and speech recognition.")
            }
            .onChange(of: voiceSearchService.errorMessage) { newValue in
                if let error = newValue {
                    errorMessage = error
                }
            }
        }
    }
    
    // MARK: - Voice Search Methods
    
    private func startVoiceSearch() {
        if !voiceSearchService.hasMicrophonePermission || !voiceSearchService.hasSpeechRecognitionPermission {
            showingPermissionAlert = true
            isRecordingButtonPressed = false
            return
        }
        
        let started = voiceSearchService.startRecording()
        if !started {
            errorMessage = "Failed to start voice recording"
            isRecordingButtonPressed = false
        }
    }
    
    private func stopVoiceSearch() {
        voiceSearchService.stopRecording()
        
        if !voiceSearchService.recognizedText.isEmpty {
            searchText = voiceSearchService.recognizedText
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                searchForWord()
            }
        }
        
        isRecordingButtonPressed = false
    }
    
    private func requestPermissions() {
        voiceSearchService.requestPermissions { allGranted in
            if allGranted {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    _ = self.voiceSearchService.startRecording()
                }
            }
        }
    }
    
    private func openAppSettings() {
        guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else { return }
        
        if UIApplication.shared.canOpenURL(settingsURL) {
            UIApplication.shared.open(settingsURL)
        }
    }
    
    // MARK: - Text Analysis Method
    
    private func detectPartOfSpeech(_ word: String) -> String {
        let word = word.lowercased()
        
        let verbEndings = ["ing", "ed", "ize", "ise"]
        let adjectiveEndings = ["able", "ible", "ful", "ous", "ive"]
        let adverbEndings = ["ly"]
        
        for ending in verbEndings {
            if word.hasSuffix(ending) {
                return "verb"
            }
        }
        
        for ending in adjectiveEndings {
            if word.hasSuffix(ending) {
                return "adjective"
            }
        }
        
        for ending in adverbEndings {
            if word.hasSuffix(ending) {
                return "adverb"
            }
        }
        
        return "noun"
    }
    
    // MARK: - Search Method
    
    private func searchForWord() {
        guard !searchText.isEmpty else { return }
        
        // Hide keyboard
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        
        isLoading = true
        errorMessage = nil
        
        var cancellables = Set<AnyCancellable>()
        
        print("🔍 Searching for word: \(searchText)")
        
        NetworkService.shared.checkWordExists(searchText)
            .flatMap { wordExists -> AnyPublisher<(String, String?), Error> in
                print("📊 Word exists check: \(wordExists)")
                
                if wordExists {
                    // Використовуємо NetworkService.shared.translateText
                    let translationPublisher = NetworkService.shared.translateText(self.searchText, to: "ru")
                    let transcriptionPublisher = NetworkService.shared.getPhoneticTranscription(self.searchText)
                    
                    return Publishers.Zip(translationPublisher, transcriptionPublisher)
                        .eraseToAnyPublisher()
                } else {
                    print("❌ Word not found: \(self.searchText)")
                    return Fail(error: WordError.wordNotFound(self.searchText))
                        .eraseToAnyPublisher()
                }
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { completion in
                    print("📦 Search completion: \(completion)")
                    self.isLoading = false
                    
                    if case .failure(let error) = completion {
                        print("⚠️ Search error: \(error)")
                        self.handleSearchError(error)
                    }
                },
                receiveValue: { translation, transcription in
                    print("✅ Translation received: \(translation)")
                    print("✅ Phonetic: \(transcription ?? "none")")
                    
                    let word = Word(
                        word: self.searchText.lowercased(),
                        partOfSpeech: self.detectPartOfSpeech(self.searchText),
                        translation: translation,
                        example: nil,
                        pronunciation: transcription
                    )
                    
                    self.selectedWord = word
                    self.showingAddWord = true
                    self.isLoading = false
                    self.searchText = ""
                    self.voiceSearchService.recognizedText = ""
                }
            )
            .store(in: &cancellables)
    }
    
    private func testAPIConnection() {
        print("\n=== Testing API Connection ===")
        
        // Простий тест
        let testWord = "hello"
        var testCancellables = Set<AnyCancellable>()
        
        NetworkService.shared.checkWordExists(testWord)
            .sink(receiveCompletion: { completion in
                print("CheckWordExists completion: \(completion)")
            }, receiveValue: { exists in
                print("Word '\(testWord)' exists: \(exists)")
            })
            .store(in: &testCancellables)
        
        // ЗАМІНІТЬ TranslationService на NetworkService!
        NetworkService.shared.translateText(testWord, to: "ru")  // ← ЦЕЙ РЯДОК
            .sink(receiveCompletion: { completion in
                print("TranslateText completion: \(completion)")
            }, receiveValue: { translation in
                print("Translation: \(translation)")
            })
            .store(in: &testCancellables)
    }
    
    private func handleSearchError(_ error: Error) {
        if let wordError = error as? WordError {
            switch wordError {
            case .wordNotFound(let word):
                errorMessage = "'\(word)' is not a valid English word"
            }
        } else {
            errorMessage = "Failed to check word. Try again."
        }
    }
}

// MARK: - Supporting Views (ONLY if they don't exist in separate files)

struct VoiceRecordingIndicator: View {
    @State private var animationValues: [CGFloat] = [1.0, 1.2, 1.5, 1.2, 1.0]
    @State private var timer: Timer?
    
    var body: some View {
        VStack(spacing: 15) {
            HStack(spacing: 4) {
                ForEach(0..<5) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.blue)
                        .frame(width: 4, height: 20)
                        .scaleEffect(y: animationValues[i])
                }
            }
            
            Text("Listening...")
                .font(.caption)
                .foregroundColor(.blue)
                .fontWeight(.medium)
            
            Text("Release to search")
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .padding(.vertical, 15)
        .padding(.horizontal, 20)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.blue.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.blue.opacity(0.2), lineWidth: 1)
                )
        )
        .onAppear {
            startAnimation()
        }
        .onDisappear {
            stopAnimation()
        }
    }
    
    private func startAnimation() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.5)) {
                for i in 0..<5 {
                    animationValues[i] = CGFloat.random(in: 0.5...2.0)
                }
            }
        }
    }
    
    private func stopAnimation() {
        timer?.invalidate()
        timer = nil
    }
}

struct ErrorMessageView: View {
    let message: String
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            
            Text(message)
                .font(.caption)
                .foregroundColor(.red)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.opacity(0.1))
        .cornerRadius(10)
    }
}
