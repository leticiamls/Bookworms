//
//  CameraService.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 10/12/26.
//

import AVFoundation

nonisolated final class CameraService: NSObject, @unchecked Sendable {
    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "bookworms.camera")
    private var position: AVCaptureDevice.Position = .back
    private var continuation: CheckedContinuation<Data?, Never>?

    static func requestAccess() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: true
        case .notDetermined: await AVCaptureDevice.requestAccess(for: .video)
        default: false
        }
    }

    func start() {
        queue.async { [self] in
            if session.inputs.isEmpty { configure() }
            if !session.isRunning { session.startRunning() }
        }
    }

    func stop() {
        queue.async { [self] in
            if session.isRunning { session.stopRunning() }
        }
    }

    func switchCamera() {
        queue.async { [self] in
            position = position == .back ? .front : .back
            session.beginConfiguration()
            session.inputs.forEach { session.removeInput($0) }
            addInput()
            session.commitConfiguration()
        }
    }

    func capture(flash: Bool) async -> Data? {
        await withCheckedContinuation { continuation in
            queue.async { [self] in
                self.continuation = continuation
                let settings = AVCapturePhotoSettings()
                if output.supportedFlashModes.contains(.on) {
                    settings.flashMode = flash ? .on : .off
                }
                output.capturePhoto(with: settings, delegate: self)
            }
        }
    }

    private func configure() {
        session.beginConfiguration()
        session.sessionPreset = .photo
        addInput()
        if session.canAddOutput(output) { session.addOutput(output) }
        session.commitConfiguration()
    }

    private func addInput() {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else { return }
        session.addInput(input)
    }
}

nonisolated extension CameraService: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto,
                     error: Error?) {
        let data = photo.fileDataRepresentation()
        queue.async { [self] in
            continuation?.resume(returning: data)
            continuation = nil
        }
    }
}
