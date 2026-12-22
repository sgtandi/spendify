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

    var onReceiptSaved: (() -> Void)?
    var onReceiptRecognizedForManualEntry: ((ScannedReceipt) -> Void)?

    @State private var isShowingCamera: Bool = false
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var isProcessing: Bool = false
    @State private var processingImage: UIImage? = nil
    @State private var scannedReceiptResult: ScannedReceipt? = nil
    @State private var errorMessage: String? = nil
    @State private var isShowingErrorAlert: Bool = false

    // Scan line animation
    @State private var scanLineOffset: CGFloat = -100

    private var isCameraSupported: Bool {
        DocumentScannerView.isSupported
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()

                if let receipt = scannedReceiptResult {
                    ReceiptReviewView(
                        scannedReceipt: receipt,
                        receiptImage: processingImage,
                        onSaved: {
                            onReceiptSaved?()
                            dismiss()
                        }
                    )
                } else if isProcessing {
                    // Scanning Animation View
                    VStack(spacing: 28) {
                        Spacer()

                        ZStack {
                            if let img = processingImage {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxHeight: 280)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                                    )
                                    .overlay(
                                        // Animated scanning beam
                                        Rectangle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [
                                                        Color.primary.opacity(0),
                                                        Color.primary.opacity(0.4),
                                                        Color.primary.opacity(0)
                                                    ],
                                                    startPoint: .top,
                                                    endPoint: .bottom
                                                )
                                            )
                                            .frame(height: 30)
                                            .offset(y: scanLineOffset)
                                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    )
                            } else {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color(.secondarySystemBackground))
                                    .frame(width: 200, height: 260)
                                    .overlay(
                                        ProgressView()
                                            .scaleEffect(1.2)
                                    )
                            }
                        }

                        VStack(spacing: 8) {
                            HStack(spacing: 8) {
                                ProgressView()
                                    .scaleEffect(0.9)
                                Text(languageManager.localized(.scanningReceipt))
                                    .font(.system(size: 16, weight: .semibold))
                            }

                            Text("Extracting items, amounts, and category...")
                                .font(.system(size: 13))
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }
                    .padding(24)
                    .onAppear {
                        withAnimation(
                            .easeInOut(duration: 1.4)
                            .repeatForever(autoreverses: true)
                        ) {
                            scanLineOffset = 100
                        }
                    }
                } else {
                    // Selection View
                    VStack(spacing: 24) {
                        // Header info
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(Color(.secondarySystemBackground))
                                    .frame(width: 64, height: 64)

                                Image(systemName: "camera.viewfinder")
                                    .font(.system(size: 28))
                                    .foregroundStyle(.primary)
                            }
                            .padding(.top, 24)

                            Text(languageManager.localized(.scanReceipt))
                                .font(.system(size: 22, weight: .bold))

                            Text(languageManager.localized(.scanReceiptSubtitle))
                                .font(.system(size: 14))
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                        }

                        Spacer()

                        // Action Options
                        VStack(spacing: 12) {
                            if isCameraSupported {
                                Button {
                                    isShowingCamera = true
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 16))
                                        Text(languageManager.localized(.openCamera))
                                            .font(.system(size: 15, weight: .semibold))
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.primary)
                                    .foregroundStyle(Color(.systemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                            }

                            PhotosPicker(
                                selection: $selectedPhotoItem,
                                matching: .images,
                                photoLibrary: .shared()
                            ) {
                                HStack(spacing: 10) {
                                    Image(systemName: "photo.on.rectangle.angled")
                                        .font(.system(size: 16))
                                    Text(languageManager.localized(.photoLibrary))
                                        .font(.system(size: 15, weight: .semibold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(isCameraSupported ? Color(.secondarySystemBackground) : Color.primary)
                                .foregroundStyle(isCameraSupported ? Color.primary : Color(.systemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(Color.primary.opacity(isCameraSupported ? 0.08 : 0), lineWidth: 1)
                                )
                            }

                            // Quick Demo / Sample Receipt Option
                            Button {
                                testWithSampleReceipt()
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 14))
                                    Text(languageManager.localized(.trySampleReceipt))
                                        .font(.system(size: 14, weight: .medium))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color(.secondarySystemBackground))
                                .foregroundStyle(.secondary)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if scannedReceiptResult == nil {
                    ToolbarItem(placement: .cancellationAction) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.primary)
                                .padding(8)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(Circle())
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
            .alert("Scan Error", isPresented: $isShowingErrorAlert) {
                Button(languageManager.localized(.done), role: .cancel) { }
            } message: {
                Text(errorMessage ?? "Failed to scan receipt.")
            }
        }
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
