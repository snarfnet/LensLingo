import Foundation
import AVFoundation

class CameraManager: ObservableObject {
    @Published var session = AVCaptureSession()
    @Published var error: String?
    
    private var photoOutput = AVCapturePhotoOutput()
    private var videoOutput = AVCaptureVideoDataOutput()
    private var context = CIContext()
    
    init() {
        setupCamera()
    }
    
    func setupCamera() {
        session.beginConfiguration()
        session.sessionPreset = .photo
        
        guard let videoDevice = AVCaptureDevice.default(for: .video),
              let videoInput = try? AVCaptureDeviceInput(device: videoDevice) else {
            error = "Cannot access camera"
            return
        }
        
        if session.canAddInput(videoInput) {
            session.addInput(videoInput)
        }
        
        if session.canAddOutput(photoOutput) {
            session.addOutput(photoOutput)
        }
        
        // For continuous text detection
        if session.canAddOutput(videoOutput) {
            session.addOutput(videoOutput)
            videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoQueue"))
        }
        
        session.commitConfiguration()
    }
    
    func toggleCamera() {
        // Simplified: would switch between front/back cameras
    }
    
    func captureText() async -> String? {
        await withCheckedContinuation { continuation in
            guard let photoOutput else {
                continuation.resume(returning: nil)
                return
            }
            
            let settings = AVCapturePhotoSettings()
            settings.flashMode = .off
            
            photoOutput.capturePhoto(with: settings, delegate: PhotoDelegate { image in
                let text = self.recognizeText(in: image)
                continuation.resume(returning: text)
            })
        }
    }
    
    private func recognizeText(in image: UIImage) -> String? {
        guard let cgImage = image.cgImage else { return nil }
        
        let request = VNRecognizeTextRequest { request, error in
            guard error == nil else { return }
        }
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["ja-JP", "en-US"]
        request.autoDetectLanguage = true
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try? handler.perform([request])
        
        guard let results = request.results as? [VNRecognizedTextObservation] else { return nil }
        
        let recognizedText = results.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
        return recognizedText.isEmpty ? nil : recognizedText
    }
    
    func start() {
        if !session.isRunning {
            session.startRunning()
        }
    }
    
    func stop() {
        if session.isRunning {
            session.stopRunning()
        }
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate
extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        // For future real-time text detection
    }
}

// MARK: - Photo Capture Delegate
class PhotoDelegate: NSObject, AVCapturePhotoCaptureDelegate {
    private let completion: (UIImage) -> Void
    
    init(completion: @escaping (UIImage) -> Void) {
        self.completion = completion
    }
    
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else {
            return
        }
        completion(image)
    }
}
