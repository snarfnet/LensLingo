import SwiftUI
import AVFoundation

struct ContentView: View {
    @EnvironmentObject var cameraManager: CameraManager
    @EnvironmentObject var wikiService: WikipediaService
    @EnvironmentObject var translator: Translator
    
    @State private var capturedText: String = ""
    @State private var wikiArticle: WikipediaArticle?
    @State private var uiTranslation: String = ""
    @State private var isProcessing: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Camera Preview
                CameraPreview(session: cameraManager.session)
                    .ignoresSafeArea()
                
                VStack {
                    // Top Bar
                    HStack {
                        Text("LensLingo")
                            .font(.largeTitle.bold())
                            .foregroundStyle(.white)
                            .shadow(radius: 4)
                        
                        Spacer()
                        
                        Button {
                            cameraManager.toggleCamera()
                        } label: {
                            Image(systemName: "camera.rotate")
                                .font(.title2)
                                .foregroundStyle(.white)
                                .padding(10)
                                .background(.black.opacity(0.5))
                                .clipShape(Circle())
                        }
                    }
                    .padding()
                    
                    Spacer()
                    
                    // Results Panel
                    if !capturedText.isEmpty || wikiArticle != nil {
                        VStack(alignment: .leading, spacing: 12) {
                            // OCR Result
                            if !capturedText.isEmpty {
                                HStack {
                                    Text("Detected:")
                                        .font(.caption.bold())
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                }
                                
                                Text(capturedText)
                                    .font(.title3.bold())
                                    .foregroundStyle(.primary)
                                    .padding(.horizontal)
                                    .padding(.vertical, 8)
                                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                            }
                            
                            // Divider
                            if !capturedText.isEmpty && (wikiArticle?.extract.isEmpty == false || !uiTranslation.isEmpty) {
                                Divider()
                            }
                            
                            // Wikipedia Article
                            if let article = wikiArticle, !article.extract.isEmpty {
                                HStack {
                                    Text(" Cultural Background ")
                                        .font(.caption.bold())
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(.blue, in: Capsule())
                                    
                                    Spacer()
                                }
                                
                                ScrollView {
                                    Text(article.extract)
                                        .font(.body)
                                        .foregroundStyle(.primary)
                                        .padding(.horizontal)
                                }
                                .frame(maxHeight: 200)
                                .padding(.horizontal)
                                .padding(.vertical, 8)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                            }
                            
                            // Translation
                            if !uiTranslation.isEmpty {
                                HStack {
                                    Text("English Translation")
                                        .font(.caption.bold())
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                }
                                
                                Text(uiTranslation)
                                    .font(.body)
                                    .foregroundStyle(.primary)
                                    .padding(.horizontal)
                                    .padding(.vertical, 8)
                                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                            }
                        }
                        .padding()
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
                        .padding()
                    }
                    
                    // Bottom Controls
                    VStack(spacing: 12) {
                        if isProcessing {
                            ProgressView("Analyzing...")
                                .padding()
                                .background(.ultraThinMaterial, in: Capsule())
                        }
                        
                        Button {
                            Task {
                                await captureAndAnalyze()
                            }
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(.white)
                                    .frame(width: 80, height: 80)
                                    .shadow(radius: 8)
                                
                                Circle()
                                    .stroke(.white, lineWidth: 4)
                                    .frame(width: 90, height: 90)
                            }
                        }
                        .disabled(isProcessing)
                        .padding(.bottom, 30)
                    }
                }
            }
            .onAppear {
                cameraManager.start()
            }
            .alert("Error", isPresented: .init(
                get: { cameraManager.error != nil },
                set: { _ in }
            )) {
                Button("OK") { cameraManager.error = nil }
            } message: {
                Text(cameraManager.error ?? "")
            }
        }
    }
    
    func captureAndAnalyze() async {
        isProcessing = true
        defer { isProcessing = false }
        
        // 1. Capture and OCR
        guard let text = await cameraManager.captureText() else {
            cameraManager.error = "Could not detect text"
            return
        }
        
        capturedText = text
        
        // 2. Detect language
        let detectedLang = translator.detectLanguage(text)
        
        // 3. Wikipedia lookup
        let article = await wikiService.searchArticle(query: text, language: detectedLang)
        wikiArticle = article
        
        // 4. Translate if needed
        if detectedLang != "en" {
            uiTranslation = await translator.translate(text, from: detectedLang, to: "en")
        }
    }
}

// MARK: - Camera Preview
struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    
    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.session = session
        return view
    }
    
    func updateUIView(_ uiView: PreviewView, context: Context) {
        uiView.session = session
    }
}

class PreviewView: UIView {
    var previewLayer: AVCaptureVideoPreviewLayer!
    var session: AVCaptureSession? {
        didSet {
            previewLayer.session = session
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        previewLayer = AVCaptureVideoPreviewLayer()
        previewLayer.videoGravity = .resizeAspectFill
        layer.addSublayer(previewLayer)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer.frame = bounds
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Wikipedia Models
struct WikipediaArticle: Codable, Identifiable {
    let id: Int?
    let title: String
    let extract: String
    let thumbnail: WikipediaThumbnail?
    let content_urls: [String: String]
    
    enum CodingKeys: String, CodingKey {
        case id = "pageid"
        case title
        case extract
        case thumbnail
        case content_urls
    }
}

struct WikipediaThumbnail: Codable {
    let source: URL
    let width: Int
    let height: Int
}
