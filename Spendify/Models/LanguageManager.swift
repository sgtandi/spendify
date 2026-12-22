//
//  LanguageManager.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI
import Combine

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case indonesian = "id"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .indonesian: return "Bahasa Indonesia"
        }
    }
}

final class LanguageManager: ObservableObject {
    @Published var currentLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: "app_language")
        }
    }

    init() {
        let saved = UserDefaults.standard.string(forKey: "app_language") ?? AppLanguage.english.rawValue
        self.currentLanguage = AppLanguage(rawValue: saved) ?? .english
    }

    func localized(_ key: LocalizedKey) -> String {
        key.translation(for: currentLanguage)
    }
}

enum LocalizedKey: String {
    // Splash
    case splashTagline

    // Onboarding
    case onboardingSkip
    case onboardingNext
    case onboardingGetStarted
    case onboardingTitle1
    case onboardingSubtitle1
    case onboardingTitle2
    case onboardingSubtitle2
    case onboardingTitle3
    case onboardingSubtitle3
    case onboardingStep1Indicator
    case onboardingStep2Indicator
    case onboardingStep3Indicator
    case onboardingStep1Title
    case onboardingStep1Subtitle
    case onboardingStep2Title
    case onboardingStep2Subtitle
    case onboardingStep3Title
    case onboardingStep3Subtitle
    case onboardingPocketsSectionHeader
    case onboardingPocketsSelected
    case onboardingPocketsRecommendation
    case onboardingContinue
    case onboardingFinish
    case onboardingBack
    case onboardingPrivacyBadge
    case currencyPreference
    case resetOnboarding
    case onboardingCapabilitiesHeader
    case onboardingStep1Headline
    case onboardingStep1Lead
    case onboardingCapScanTitle
    case onboardingCapScanDesc
    case onboardingCapPocketsTitle
    case onboardingCapPocketsDesc
    case onboardingCapInsightsTitle
    case onboardingCapInsightsDesc
    case onboardingCapPrivateTitle
    case onboardingCapPrivateDesc
    case onboardingScanSampleMerchant
    case onboardingScanSampleDate
    case onboardingScanSampleTotal
    case onboardingScanSampleBadge
    case onboardingInsightsSampleTotal
    case onboardingPrivateBadgeDetails
    case onboardingStep2PreviewTitle
    case onboardingStep2PreviewSubtitle
    case onboardingStep2PreviewSampleExpense
    case onboardingStep2Hint

    // Login
    case loginPrivacyNote

    // Tabs
    case tabHome
    case tabProfile

    // Dashboard & Metrics
    case appTitle
    case totalExpenditure
    case week
    case month
    case year
    case allTime
    case thisWeek
    case thisMonth
    case thisYear
    case breakdown
    case transactions
    case entries
    case noTransactions
    case noTransactionsSubtext
    case noSpendingRecorded

    // Add Expense
    case newEntry
    case amount
    case category
    case date
    case noteOptional
    case addExpenseButton
    case cancel
    case save
    case delete
    case done

    // Receipt Scanner & AI
    case scanReceipt
    case scanReceiptSubtitle
    case openCamera
    case photoLibrary
    case trySampleReceipt
    case scanningReceipt
    case reviewScannedReceipt
    case merchant
    case recognizedItems
    case noItemsDetected
    case saveCombinedExpense
    case saveIndividualItems
    case saveReceipt
    case itemsCount
    case aiRecognition
    case aiEngine
    case appleVisionOnDevice
    case geminiApiKey
    case geminiApiKeyPlaceholder
    case geminiToggle
    case geminiToggleNote
    case geminiConsentTitle
    case geminiConsentMessage
    case geminiConsentAllow
    case geminiConsentDecline
    case scanReceiptButton

    // Profile & Menu
    case profileTitle
    case guestUser
    case preferences
    case language
    case appVersion

    // Categories
    case categoryGroceries
    case categoryFoodAndDining
    case categoryTransportation
    case categoryShopping
    case categoryEntertainment
    case categoryBills
    case categoryHealth
    case categoryTravel
    case categoryOther

    func translation(for language: AppLanguage) -> String {
        switch language {
        case .english:
            return englishTranslation
        case .indonesian:
            return indonesianTranslation
        }
    }

    private var englishTranslation: String {
        switch self {
        case .splashTagline: return "Mindful spending, simplified."
        case .onboardingSkip: return "Skip"
        case .onboardingNext: return "Next"
        case .onboardingGetStarted: return "Get Started"
        case .onboardingTitle1: return "Effortless Tracking"
        case .onboardingSubtitle1: return "Log your expenses in seconds. Choose a category, set the amount, and you're done."
        case .onboardingTitle2: return "Clear Insights"
        case .onboardingSubtitle2: return "See your spending totals for the past week, month, and year at a single glance."
        case .onboardingTitle3: return "Minimal & Private"
        case .onboardingSubtitle3: return "A distraction-free black and white interface that keeps your personal financial data secure."
        case .onboardingStep1Indicator: return "Step 1 of 3"
        case .onboardingStep2Indicator: return "Step 2 of 3"
        case .onboardingStep3Indicator: return "Step 3 of 3"
        case .onboardingStep1Title: return "WHAT SPENDIFY CAN DO"
        case .onboardingStep1Subtitle: return "Smart tools, zero friction."
        case .onboardingStep2Title: return "SELECT CURRENCY & LANGUAGE"
        case .onboardingStep2Subtitle: return "Choose your currency and language.\nAdjust anytime later in Settings."
        case .onboardingStep3Title: return "CHOOSE YOUR POCKETS"
        case .onboardingStep3Subtitle: return "Pick the everyday categories you\nspend on most."
        case .onboardingPocketsSectionHeader: return "Everyday Pockets"
        case .onboardingPocketsSelected: return "selected"
        case .onboardingPocketsRecommendation: return "Recommended: 2–3"
        case .onboardingContinue: return "Continue"
        case .onboardingFinish: return "Enter Dashboard"
        case .onboardingBack: return "Back"
        case .onboardingPrivacyBadge: return "100% Private & Anonymous"
        case .currencyPreference: return "Currency"
        case .resetOnboarding: return "Reset Onboarding Screen"
        case .onboardingCapabilitiesHeader: return "WHAT SPENDIFY CAN DO"
        case .onboardingStep1Headline: return "Smart tools, zero friction."
        case .onboardingStep1Lead: return "Smart tools, zero friction."
        case .onboardingCapScanTitle: return "Receipt scanner"
        case .onboardingCapScanDesc: return "Scan your receipts and instantly have it marked down on your expenditures list."
        case .onboardingCapPocketsTitle: return "Organized categories"
        case .onboardingCapPocketsDesc: return "Organize spending automatically into everyday-categories without tedious manual entries."
        case .onboardingCapInsightsTitle: return "Timeline insights"
        case .onboardingCapInsightsDesc: return "Track your weekly, monthly, yearly expenditure trends at one glance."
        case .onboardingCapPrivateTitle: return "Private by default"
        case .onboardingCapPrivateDesc: return "Zero accounts, zero trackers. Your data stays on your device unless you turn on Google Gemini scanning."
        case .onboardingScanSampleMerchant: return "Starbucks Coffee"
        case .onboardingScanSampleDate: return "Today • 09:41 AM"
        case .onboardingScanSampleTotal: return "$4.50"
        case .onboardingScanSampleBadge: return "Auto-Categorized"
        case .onboardingInsightsSampleTotal: return "$142.50 spent this week"
        case .onboardingPrivateBadgeDetails: return "On-Device Storage • Hardware Security"
        case .onboardingStep2PreviewTitle: return "LIVE FORMAT PREVIEW"
        case .onboardingStep2PreviewSubtitle: return "Receipt scans & daily expenses will format like this"
        case .onboardingStep2PreviewSampleExpense: return "Coffee & Bakery"
        case .onboardingStep2Hint: return "Tip: Tap the camera icon on the Home dashboard anytime to scan receipts directly into these pockets!"
        case .loginPrivacyNote: return "By continuing, you agree to our Terms and Privacy Policy."
        case .tabHome: return "Home"
        case .tabProfile: return "Profile"
        case .appTitle: return "Spendify"
        case .totalExpenditure: return "Total expenditure"
        case .week: return "Week"
        case .month: return "Month"
        case .year: return "Year"
        case .allTime: return "All"
        case .thisWeek: return "This Week"
        case .thisMonth: return "This Month"
        case .thisYear: return "This Year"
        case .breakdown: return "Breakdown"
        case .transactions: return "Transactions"
        case .entries: return "entries"
        case .noTransactions: return "No transactions"
        case .noTransactionsSubtext: return "Tap + above to log your first expenditure."
        case .noSpendingRecorded: return "No spending recorded."
        case .newEntry: return "New Entry"
        case .amount: return "AMOUNT"
        case .category: return "CATEGORY"
        case .date: return "Date"
        case .noteOptional: return "Note (Optional)"
        case .addExpenseButton: return "Add Expense"
        case .cancel: return "Cancel"
        case .save: return "Save"
        case .delete: return "Delete"
        case .done: return "Done"
        case .scanReceipt: return "Scan Receipt"
        case .scanReceiptSubtitle: return "Use AI to automatically capture merchant, line items, and amount."
        case .openCamera: return "Scan with Camera"
        case .photoLibrary: return "Choose from Library"
        case .trySampleReceipt: return "Try Sample Receipt"
        case .scanningReceipt: return "Analyzing Receipt with AI..."
        case .reviewScannedReceipt: return "Receipt Breakdown"
        case .merchant: return "MERCHANT"
        case .recognizedItems: return "RECOGNIZED ITEMS"
        case .noItemsDetected: return "No line items detected. Total amount will be recorded."
        case .saveCombinedExpense: return "Save as 1 Expense"
        case .saveIndividualItems: return "Save Items Separately"
        case .saveReceipt: return "Save to Expenses"
        case .itemsCount: return "items"
        case .aiRecognition: return "AI RECOGNITION"
        case .aiEngine: return "AI Engine"
        case .appleVisionOnDevice: return "Apple Vision (On-Device)"
        case .geminiApiKey: return "Gemini API Key (Optional)"
        case .geminiApiKeyPlaceholder: return "Paste Gemini API Key"
        case .geminiToggle: return "Scan with Google Gemini"
        case .geminiToggleNote: return "Sends receipt photos to Google"
        case .geminiConsentTitle: return "Send receipts to Google?"
        case .geminiConsentMessage: return "When you scan a receipt, Spendify will send the photo to Google Gemini to read the store, date, items and total. Receipts can contain personal details. Google handles the photo under its own terms and privacy policy.\n\nYou can turn this off at any time. When it is off, receipts are read on your device."
        case .geminiConsentAllow: return "Allow"
        case .geminiConsentDecline: return "Don't Allow"
        case .guestUser: return "Guest User"
        case .scanReceiptButton: return "Scan"
        case .profileTitle: return "Profile"
        case .preferences: return "PREFERENCES"
        case .language: return "Language"
        case .appVersion: return "Spendify v1.0.0 • Minimalist Edition"
        case .categoryGroceries: return "Groceries"
        case .categoryFoodAndDining: return "Food & Dining"
        case .categoryTransportation: return "Transportation"
        case .categoryShopping: return "Shopping"
        case .categoryEntertainment: return "Entertainment"
        case .categoryBills: return "Bills & Utilities"
        case .categoryHealth: return "Health & Wellness"
        case .categoryTravel: return "Travel"
        case .categoryOther: return "Other"
        }
    }

    private var indonesianTranslation: String {
        switch self {
        case .splashTagline: return "Kelola pengeluaran dengan cermat dan mudah."
        case .onboardingSkip: return "Lewati"
        case .onboardingNext: return "Lanjut"
        case .onboardingGetStarted: return "Mulai Sekarang"
        case .onboardingTitle1: return "Pencatatan Tanpa Ribet"
        case .onboardingSubtitle1: return "Catat pengeluaran harian Anda dalam hitungan detik dengan mudah dan cepat."
        case .onboardingTitle2: return "Wawasan Jelas"
        case .onboardingSubtitle2: return "Pantau total pengeluaran per minggu, bulan, hingga tahun dalam satu pandangan."
        case .onboardingTitle3: return "Minimalis & Privat"
        case .onboardingSubtitle3: return "Antarmuka hitam putih yang bersih, fokus, dan menjaga privasi finansial Anda."
        case .onboardingStep1Indicator: return "Langkah 1 dari 3"
        case .onboardingStep2Indicator: return "Langkah 2 dari 3"
        case .onboardingStep3Indicator: return "Langkah 3 dari 3"
        case .onboardingStep1Title: return "KEMAMPUAN SPENDIFY"
        case .onboardingStep1Subtitle: return "Alat cerdas, tanpa ribet."
        case .onboardingStep2Title: return "PILIH MATA UANG & BAHASA"
        case .onboardingStep2Subtitle: return "Pilih format mata uang dan bahasa Anda.\nDapat diubah kapan saja di Pengaturan."
        case .onboardingStep3Title: return "PILIH KANTONG ANDA"
        case .onboardingStep3Subtitle: return "Pilih kategori pengeluaran harian yang\npaling sering Anda gunakan."
        case .onboardingPocketsSectionHeader: return "Kantong Harian"
        case .onboardingPocketsSelected: return "terpilih"
        case .onboardingPocketsRecommendation: return "Disarankan: 2–3"
        case .onboardingContinue: return "Lanjut"
        case .onboardingFinish: return "Mulai Sekarang"
        case .onboardingBack: return "Kembali"
        case .onboardingPrivacyBadge: return "100% Privat & Anonim"
        case .currencyPreference: return "Mata Uang"
        case .resetOnboarding: return "Tampilkan Ulang Onboarding"
        case .onboardingCapabilitiesHeader: return "KEMAMPUAN SPENDIFY"
        case .onboardingStep1Headline: return "Alat cerdas, tanpa ribet."
        case .onboardingStep1Lead: return "Alat cerdas, tanpa ribet."
        case .onboardingCapScanTitle: return "Pindai struk"
        case .onboardingCapScanDesc: return "Foto struk belanja dan langsung tercatat di daftar pengeluaran Anda."
        case .onboardingCapPocketsTitle: return "Kategori teratur"
        case .onboardingCapPocketsDesc: return "Bagi pos pengeluaran secara otomatis tanpa perlu mencatat manual."
        case .onboardingCapInsightsTitle: return "Wawasan tren"
        case .onboardingCapInsightsDesc: return "Pantau tren pengeluaran mingguan, bulanan, dan tahunan dalam satu pandangan."
        case .onboardingCapPrivateTitle: return "Privat sejak awal"
        case .onboardingCapPrivateDesc: return "Tanpa akun, tanpa pelacak. Data Anda tetap di perangkat kecuali Anda mengaktifkan pemindaian Google Gemini."
        case .onboardingScanSampleMerchant: return "Kopi Kenangan"
        case .onboardingScanSampleDate: return "Hari ini • 09:41"
        case .onboardingScanSampleTotal: return "Rp 28.000"
        case .onboardingScanSampleBadge: return "Terdeteksi Otomatis"
        case .onboardingInsightsSampleTotal: return "Rp 345.000 minggu ini"
        case .onboardingPrivateBadgeDetails: return "Penyimpanan di Perangkat • Enkripsi Hardware"
        case .onboardingStep2PreviewTitle: return "PRATINJAU FORMAT LANGSUNG"
        case .onboardingStep2PreviewSubtitle: return "Hasil pindai struk & catatan harian akan tampil seperti di atas"
        case .onboardingStep2PreviewSampleExpense: return "Kopi & Roti"
        case .onboardingStep2Hint: return "Tip: Di Beranda, Anda bisa mengetuk tombol kamera kapan saja untuk memindai struk langsung ke kantong ini!"
        case .loginPrivacyNote: return "Dengan melanjutkan, Anda menyetujui Ketentuan & Kebijakan Privasi."
        case .tabHome: return "Beranda"
        case .tabProfile: return "Profil"
        case .appTitle: return "Spendify"
        case .totalExpenditure: return "Total pengeluaran"
        case .week: return "Minggu"
        case .month: return "Bulan"
        case .year: return "Tahun"
        case .allTime: return "Semua"
        case .thisWeek: return "Minggu Ini"
        case .thisMonth: return "Bulan Ini"
        case .thisYear: return "Tahun Ini"
        case .breakdown: return "Rincian Kategori"
        case .transactions: return "Transaksi"
        case .entries: return "entri"
        case .noTransactions: return "Belum ada transaksi"
        case .noTransactionsSubtext: return "Ketuk + di atas untuk mencatat pengeluaran pertama."
        case .noSpendingRecorded: return "Belum ada catatan pengeluaran."
        case .newEntry: return "Catat Pengeluaran"
        case .amount: return "JUMLAH"
        case .category: return "KATEGORI"
        case .date: return "Tanggal"
        case .noteOptional: return "Catatan (Opsional)"
        case .addExpenseButton: return "Simpan Pengeluaran"
        case .cancel: return "Batal"
        case .save: return "Simpan"
        case .delete: return "Hapus"
        case .done: return "Selesai"
        case .scanReceipt: return "Pindai Struk"
        case .scanReceiptSubtitle: return "Gunakan AI untuk mengenali toko, rincian barang, dan total pengeluaran."
        case .openCamera: return "Pindai dengan Kamera"
        case .photoLibrary: return "Pilih dari Galeri"
        case .trySampleReceipt: return "Coba Contoh Struk"
        case .scanningReceipt: return "Menganalisis Struk dengan AI..."
        case .reviewScannedReceipt: return "Rincian Struk"
        case .merchant: return "TOKO / TEMPAT"
        case .recognizedItems: return "BARANG TERDETEKSI"
        case .noItemsDetected: return "Rincian barang tidak terdeteksi. Jumlah total akan dicatat."
        case .saveCombinedExpense: return "Simpan 1 Total Pengeluaran"
        case .saveIndividualItems: return "Simpan Setiap Barang Terpisah"
        case .saveReceipt: return "Simpan ke Pengeluaran"
        case .itemsCount: return "barang"
        case .aiRecognition: return "REKOGNISI AI"
        case .aiEngine: return "Mesin AI"
        case .appleVisionOnDevice: return "Apple Vision (Di Perangkat)"
        case .geminiApiKey: return "Kunci API Gemini (Opsional)"
        case .geminiApiKeyPlaceholder: return "Tempel Kunci API Gemini"
        case .geminiToggle: return "Pindai dengan Google Gemini"
        case .geminiToggleNote: return "Mengirim foto struk ke Google"
        case .geminiConsentTitle: return "Kirim struk ke Google?"
        case .geminiConsentMessage: return "Saat Anda memindai struk, Spendify akan mengirim fotonya ke Google Gemini untuk membaca nama toko, tanggal, barang, dan total. Struk dapat memuat data pribadi. Google memproses foto sesuai ketentuan dan kebijakan privasinya sendiri.\n\nAnda dapat mematikannya kapan saja. Jika dimatikan, struk dibaca di perangkat Anda."
        case .geminiConsentAllow: return "Izinkan"
        case .geminiConsentDecline: return "Jangan Izinkan"
        case .guestUser: return "Pengguna Tamu"
        case .scanReceiptButton: return "Pindai"
        case .profileTitle: return "Profil"
        case .preferences: return "PENGATURAN"
        case .language: return "Bahasa"
        case .appVersion: return "Spendify v1.0.0 • Edisi Minimalis"
        case .categoryGroceries: return "Bahan Makanan"
        case .categoryFoodAndDining: return "Makanan & Minuman"
        case .categoryTransportation: return "Transportasi"
        case .categoryShopping: return "Belanja"
        case .categoryEntertainment: return "Hiburan"
        case .categoryBills: return "Tagihan & Utilitas"
        case .categoryHealth: return "Kesehatan"
        case .categoryTravel: return "Perjalanan"
        case .categoryOther: return "Lainnya"
        }
    }
}
