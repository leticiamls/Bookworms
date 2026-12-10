//
//  CameraView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 10/12/26.
//
import SwiftUI
import PhotosUI

struct CameraView: View {
    let onPhoto: (Data) -> Void
    let onCancel: () -> Void

    @State private var camera = CameraService()
    @State private var isAuthorized: Bool?
    @State private var isFlashOn = false
    @State private var isCapturing = false
    @State private var libraryItem: PhotosPickerItem?

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: onCancel) {
                    Image(systemName: "xmark").font(.title2)
                }
                .accessibilityLabel("Fechar")
                Spacer()
            }
            .padding(.horizontal, 20)
            .frame(height: 56)

            preview
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()

            HStack {
                Button {
                    isFlashOn.toggle()
                } label: {
                    Image(systemName: isFlashOn ? "bolt.fill" : "bolt.slash.fill")
                        .font(.title2)
                }
                .accessibilityLabel(isFlashOn ? "Desligar flash" : "Ligar flash")

                Spacer()
                shutterButton
                Spacer()

                Button {
                    camera.switchCamera()
                } label: {
                    Image(systemName: "arrow.triangle.2.circlepath").font(.title2)
                }
                .accessibilityLabel("Virar câmera")
            }
            .padding(.horizontal, 48)
            .padding(.vertical, 24)

            PhotosPicker(selection: $libraryItem, matching: .images) {
                Label("Do dispositivo", systemImage: "photo")
                    .font(.headline)
            }
            .padding(.bottom, 16)
        }
        .foregroundStyle(.bwText)
        .background(.bwBackground)
        .task {
            isAuthorized = await CameraService.requestAccess()
            if isAuthorized == true { camera.start() }
        }
        .onDisappear { camera.stop() }
        .task(id: libraryItem) {
            guard let item = libraryItem,
                  let data = try? await item.loadTransferable(type: Data.self) else { return }
            deliver(data)
        }
    }

    @ViewBuilder
    private var preview: some View {
        if isAuthorized == true {
            CameraPreview(session: camera.session)
        } else if isAuthorized == false {
            ContentUnavailableView(
                "Sem acesso à câmera",
                systemImage: "camera.fill",
                description: Text("Ative nos Ajustes ou escolha uma foto do dispositivo.")
            )
        } else {
            Color.black
        }
    }

    private var shutterButton: some View {
        Button {
            takePhoto()
        } label: {
            Circle()
                .fill(.bwText)
                .frame(width: 64, height: 64)
                .padding(6)
                .overlay(Circle().stroke(.white, lineWidth: 4))
        }
        .disabled(isCapturing || isAuthorized != true)
        .accessibilityLabel("Tirar foto")
    }

    private func takePhoto() {
        isCapturing = true
        Task {
            if let data = await camera.capture(flash: isFlashOn) {
                deliver(data)
            }
            isCapturing = false
        }
    }

    private func deliver(_ data: Data) {
        guard let image = UIImage(data: data),
              let resized = image.resizedJPEGData(maxDimension: 1080) else { return }
        onPhoto(resized)
    }
}
