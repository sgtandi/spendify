//
//  ReceiptScannerSheet.swift
//  Spendify
//
//  Created by Andi Naufal on 05/09/26.
//

import SwiftUI
import PhotosUI

struct ReceiptScannerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var languageManager: LanguageManager

    var onReceiptSaved: ((Date) -> Void)?
    var onReceiptRecognizedForManualEntry: ((ScannedReceipt) -> Void)?

    @State private var isShowingCamera: Bool = false
    @State private var cameraResult: Result<[UIImage], Error>?
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var isProcessing: Bool = false
    @State private var processingImage: UIImage? = nil
    @State private var scannedReceiptResult: ScannedReceipt? = nil
    @State private var errorMessage: String? = nil
    @State private var isShowingErrorAlert: Bool = false

    private var isCameraSupported: Bool {
        DocumentScannerView.isSupported
    }

    var body: some View {
        NavigationStack {
            Group {
                if let receipt = scannedReceiptResult {
                    ReceiptReviewView(
                        scannedReceipt: receipt,
                        receiptImage: processingImage,
                        onSaved: { date in
                            onReceiptSaved?(date)
                            dismiss()
                        }
                    )
                } else if isProcessing {
                    processingView
                } else {
                    sourceView
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if scannedReceiptResult == nil {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(languageManager.localized(.cancel), role: .cancel) {
                            dismiss()
                        }
                    }
                }
            }
            .fullScreenCover(isPresented: $isShowingCamera, onDismiss: handleCameraResult) {
                DocumentScannerView(isPresented: $isShowingCamera) { images in
                    cameraResult = .success(images)
                } onError: { error in
                    cameraResult = .failure(error)
                }
                .ignoresSafeArea()
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                // Clearing the selection lets the same photo be chosen again.
                selectedPhotoItem = nil
                isProcessing = true
                processingImage = nil
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        processImages([image])
                    } else {
                        isProcessing = false
                        showError(languageManager.localized(.photoLoadFailed))
                    }
                }
            }
            .alert(languageManager.localized(.scanErrorTitle), isPresented: $isShowingErrorAlert) {
                Button(languageManager.localized(.done), role: .cancel) { }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private var sourceView: some View {
        ContentUnavailableView {
            Label(languageManager.localized(.scanReceipt), systemImage: "doc.viewfinder")
        } description: {
            Text(languageManager.localized(.scanReceiptSubtitle))
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                if isCameraSupported {
                    PrimaryActionButton(title: languageManager.localized(.openCamera), systemImage: "camera") {
                        isShowingCamera = true
                    }
                }

                PhotosPicker(selection: $selectedPhotoItem, matching: .images, photoLibrary: .shared()) {
                    Label(languageManager.localized(.photoLibrary), systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

                Button(languageManager.localized(.trySampleReceipt)) {
                    testWithSampleReceipt()
                }
                .buttonStyle(.borderless)
                .controlSize(.large)
            }
            .padding()
        }
    }

    private var processingView: some View {
        VStack(spacing: 24) {
            if let image = processingImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 280)
                    .clipShape(.rect(cornerRadius: 12))
                    .accessibilityHidden(true)
            }

            ProgressView(languageManager.localized(.scanningReceipt))
                .controlSize(.large)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// Runs once the camera has closed, because alerts and screens shown while it is still
    /// closing can be dropped.
    private func handleCameraResult() {
        defer { cameraResult = nil }
        switch cameraResult {
        case .success(let images): processImages(images)
        case .failure(let error): showError(error.localizedDescription)
        case nil: break
        }
    }

    private func showError(_ message: String) {
        errorMessage = message
        isShowingErrorAlert = true
    }

    private func processImages(_ images: [UIImage]) {
        processingImage = images.first
        isProcessing = true

        Task {
            do {
                let receipt = try await ReceiptAIService.shared.scanReceipt(from: images)
                await MainActor.run {
                    self.isProcessing = false
                    if let manualHandler = self.onReceiptRecognizedForManualEntry {
                        manualHandler(receipt)
                        self.dismiss()
                    } else {
                        self.scannedReceiptResult = receipt
                    }
                }
            } catch {
                await MainActor.run {
                    self.isProcessing = false
                    self.showError(self.languageManager.localized(.receiptUnreadable))
                }
            }
        }
    }

    private func testWithSampleReceipt() {
        let sampleImage = ReceiptAIService.generateSampleReceipt()
        processImages([sampleImage])
    }
}
