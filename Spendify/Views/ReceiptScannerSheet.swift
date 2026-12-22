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
            .fullScreenCover(isPresented: $isShowingCamera) {
                DocumentScannerView(isPresented: $isShowingCamera) { scannedImage in
                    processImage(scannedImage)
                } onError: { error in
                    errorMessage = error.localizedDescription
                    isShowingErrorAlert = true
                }
                .ignoresSafeArea()
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        await MainActor.run {
                            processImage(image)
                        }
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

    private func processImage(_ image: UIImage) {
        processingImage = image
        isProcessing = true

        Task {
            do {
                let receipt = try await ReceiptAIService.shared.scanReceipt(from: image)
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
                    self.errorMessage = error.localizedDescription
                    self.isShowingErrorAlert = true
                }
            }
        }
    }

    private func testWithSampleReceipt() {
        let sampleImage = ReceiptAIService.generateSampleReceipt()
        processImage(sampleImage)
    }
}
