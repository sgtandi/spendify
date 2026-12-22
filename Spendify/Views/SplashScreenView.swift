//
//  SplashScreenView.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI

struct SplashScreenView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    var onFinished: () -> Void

    @State private var isAppeared: Bool = false
    @State private var floatPhase1: Bool = false
    @State private var floatPhase2: Bool = false
    @State private var floatPhase3: Bool = false
    @State private var hasFinished: Bool = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()


                // MARK: - Floating Pictures of Spending Categories & Lifestyle
                Group {
                    // 1. Blue Baseball Cap (Shopping / Apparel)
                    BlueCapSticker()
                        .rotationEffect(.degrees(floatPhase1 ? -8 : 12))
                        .offset(y: floatPhase1 ? -8 : 10)
                        .position(x: w * 0.78, y: h * 0.30)

                    // 2. Orange Desk Clock (Time & Routines)
                    OrangeClockSticker()
                        .rotationEffect(.degrees(floatPhase2 ? 14 : -10))
                        .offset(y: floatPhase2 ? 10 : -8)
                        .position(x: w * 0.80, y: h * 0.17)

                    // 3. Minimalist Wooden Chair (Home & Living)
                    ChairSticker()
                        .rotationEffect(.degrees(floatPhase3 ? -6 : 10))
                        .offset(y: floatPhase3 ? -10 : 8)
                        .position(x: w * 0.28, y: h * 0.16)

                    // 4. Ceramic Coffee Mug (Food & Dining / Cafe)
                    CoffeeSticker()
                        .rotationEffect(.degrees(floatPhase1 ? 12 : -8))
                        .offset(y: floatPhase1 ? 9 : -9)
                        .position(x: w * 0.16, y: h * 0.31)

                    // 5. Red Lipstick (Personal & Shopping)
                    LipstickSticker()
                        .rotationEffect(.degrees(floatPhase2 ? -35 : -15))
                        .offset(y: floatPhase2 ? -8 : 8)
                        .position(x: w * 0.12, y: h * 0.52)

                    // 6. Paper Grocery Receipt (Receipt Scanner & Tracking)
                    ReceiptSticker()
                        .rotationEffect(.degrees(floatPhase3 ? 12 : -6))
                        .offset(y: floatPhase3 ? 8 : -10)
                        .position(x: w * 0.86, y: h * 0.50)

                    // 7. Shopping Basket (Groceries & Supermarket)
                    BasketSticker()
                        .rotationEffect(.degrees(floatPhase1 ? -12 : 8))
                        .offset(y: floatPhase1 ? -10 : 6)
                        .position(x: w * 0.75, y: h * 0.65)

                    // 8. Popcorn Bucket (Entertainment & Fun)
                    PopcornSticker()
                        .rotationEffect(.degrees(floatPhase2 ? 10 : -10))
                        .offset(y: floatPhase2 ? 8 : -8)
                        .position(x: w * 0.48, y: h * 0.70)

                    // 9. Retro Pocket Calculator (Budgeting & Math)
                    CalculatorSticker()
                        .rotationEffect(.degrees(floatPhase3 ? -14 : 8))
                        .offset(y: floatPhase3 ? -7 : 9)
                        .position(x: w * 0.22, y: h * 0.68)

                    // 10. Titanium Card (Payments & Financial Control)
                    CardSticker()
                        .rotationEffect(.degrees(floatPhase1 ? 16 : -8))
                        .offset(y: floatPhase1 ? 6 : -10)
                        .position(x: w * 0.20, y: h * 0.43)
                }
                .scaleEffect(isAppeared ? 1 : 0.6)
                .opacity(isAppeared ? 1 : 0)

                // MARK: - Center Hero Brand Typography
                VStack(spacing: 8) {
                    Text(languageManager.localized(.appTitle))
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)

                    Text(languageManager.localized(.splashTagline))
                        .font(.system(size: 15, weight: .regular))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .position(x: w * 0.5, y: h * 0.45)
                .scaleEffect(isAppeared ? 1 : 0.88)
                .opacity(isAppeared ? 1 : 0)

                // MARK: - Bottom Action Area (Get Started)
                VStack {
                    Spacer()

                    VStack(spacing: 12) {
                        Button {
                            finishSplash()
                        } label: {
                            Text(languageManager.localized(.onboardingGetStarted))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color(.systemBackground))
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(Color.primary)
                                        .shadow(color: Color.primary.opacity(0.12), radius: 12, y: 5)
                                )
                        }
                        .buttonStyle(.plain)
                        .transaction { $0.animation = nil }

                        Text(languageManager.localized(.loginPrivacyNote))
                            .font(.system(size: 11))
                            .foregroundStyle(.tertiary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 28)
                }
                .transaction { $0.animation = nil }
            }
        }
        .onAppear {
            // Entrance animation
            withAnimation(.spring(response: 0.8, dampingFraction: 0.75)) {
                isAppeared = true
            }

            // Organic, staggered floating loops
            withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) {
                floatPhase1.toggle()
            }
            withAnimation(.easeInOut(duration: 3.4).repeatForever(autoreverses: true)) {
                floatPhase2.toggle()
            }
            withAnimation(.easeInOut(duration: 2.3).repeatForever(autoreverses: true)) {
                floatPhase3.toggle()
            }
        }
    }

    private func finishSplash() {
        guard !hasFinished else { return }
        hasFinished = true
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        withAnimation(.easeInOut(duration: 0.35)) {
            onFinished()
        }
    }
}

// MARK: - Realistic Floating Item Stickers

private struct BlueCapSticker: View {
    var body: some View {
        ZStack {
            // Cap crown
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.18, green: 0.40, blue: 0.98), Color(red: 0.10, green: 0.28, blue: 0.88)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 58, height: 42)
                .overlay(
                    Text("spend")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.9))
                        .offset(y: 4)
                )

            // Cap visor
            Capsule()
                .fill(Color(red: 0.08, green: 0.22, blue: 0.78))
                .frame(width: 44, height: 12)
                .offset(x: -12, y: 17)
        }
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 5)
    }
}

private struct OrangeClockSticker: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1.0, green: 0.50, blue: 0.10), Color(red: 0.92, green: 0.35, blue: 0.02)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)

            Circle()
                .fill(Color(red: 0.85, green: 0.30, blue: 0.02))
                .frame(width: 36, height: 36)

            // Clock hands
            Rectangle()
                .fill(.white)
                .frame(width: 2, height: 11)
                .offset(y: -4)

            Rectangle()
                .fill(.white)
                .frame(width: 9, height: 2)
                .offset(x: 4)

            Circle()
                .fill(.white)
                .frame(width: 4, height: 4)
        }
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 5)
    }
}

private struct ReceiptSticker: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Circle().fill(Color.green).frame(width: 5, height: 5)
                Spacer()
                Text("RECEIPT")
                    .font(.system(size: 6, weight: .bold))
                    .foregroundStyle(.secondary)
            }

            Divider().padding(.vertical, 1)

            Rectangle().fill(Color.primary.opacity(0.25)).frame(width: 28, height: 3)
            Rectangle().fill(Color.primary.opacity(0.15)).frame(width: 22, height: 3)
            Rectangle().fill(Color.primary.opacity(0.15)).frame(width: 26, height: 3)

            Spacer(minLength: 2)

            HStack(spacing: 2) {
                ForEach(0..<6, id: \.self) { _ in
                    Rectangle().fill(Color.primary.opacity(0.35)).frame(width: 2, height: 8)
                }
            }
        }
        .padding(6)
        .frame(width: 46, height: 58)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 5)
    }
}

private struct CoffeeSticker: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.86, green: 0.52, blue: 0.36), Color(red: 0.72, green: 0.40, blue: 0.25)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 46, height: 46)

            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 21))
                .foregroundStyle(.white)
        }
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 5)
    }
}

private struct BasketSticker: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(white: 0.16))
                .frame(width: 50, height: 38)

            Image(systemName: "basket.fill")
                .font(.system(size: 20))
                .foregroundStyle(.white.opacity(0.95))
        }
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 5)
    }
}

private struct LipstickSticker: View {
    var body: some View {
        VStack(spacing: 0) {
            // Angled red lipstick tip
            RoundedRectangle(cornerRadius: 2)
                .fill(Color(red: 0.95, green: 0.15, blue: 0.15))
                .frame(width: 9, height: 15)

            // Silver cylinder tube
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(white: 0.92), Color(white: 0.68)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 13, height: 34)
        }
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 5)
    }
}

private struct CalculatorSticker: View {
    var body: some View {
        VStack(spacing: 3) {
            // LCD Screen
            RoundedRectangle(cornerRadius: 2)
                .fill(Color(red: 0.62, green: 0.70, blue: 0.62))
                .frame(width: 28, height: 9)

            // Keypad
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 2) {
                ForEach(0..<9, id: \.self) { _ in
                    Circle()
                        .fill(Color.secondary.opacity(0.4))
                        .frame(width: 6, height: 6)
                }
            }
        }
        .padding(5)
        .frame(width: 40, height: 50)
        .background(Color(white: 0.94))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 5)
    }
}

private struct PopcornSticker: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1.0, green: 0.88, blue: 0.25), Color(red: 0.95, green: 0.75, blue: 0.15)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 46, height: 46)

            Image(systemName: "popcorn.fill")
                .font(.system(size: 22))
                .foregroundStyle(Color(red: 0.92, green: 0.20, blue: 0.20))
        }
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 5)
    }
}

private struct ChairSticker: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.86, green: 0.78, blue: 0.66), Color(red: 0.76, green: 0.68, blue: 0.56)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 46, height: 46)

            Image(systemName: "chair.lounge.fill")
                .font(.system(size: 20))
                .foregroundStyle(Color(red: 0.42, green: 0.32, blue: 0.22))
        }
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 5)
    }
}

private struct CardSticker: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(white: 0.10), Color(white: 0.25)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 48, height: 32)

            // Gold Microchip
            RoundedRectangle(cornerRadius: 1.5)
                .fill(Color(red: 0.88, green: 0.75, blue: 0.30))
                .frame(width: 7, height: 6)
                .padding(4)
        }
        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 5)
    }
}

#Preview {
    SplashScreenView(onFinished: {})
        .environmentObject(LanguageManager())
}
