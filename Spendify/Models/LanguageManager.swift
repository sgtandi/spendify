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
    case support
    case privacyPolicy
    case termsOfUse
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
    case totalNotFound
    case receiptUnreadable
    case photoLoadFailed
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
    case geminiKeyNote
    case about
    case scanConfidence
    case scanErrorTitle
    case geminiConsentTitle
    case geminiConsentMessage
    case geminiConsentAllow
    case geminiConsentDecline
    case scanReceiptButton

    // Profile & Menu
    case profileTitle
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
        case .onboardingStep2Title: return "Currency & Language"
        case .onboardingStep2Subtitle: return "You can change these later in Settings."
        case .onboardingStep3Title: return "Your Categories"
        case .onboardingStep3Subtitle: return "Choose the categories you use most. They appear first when you add an expense."
        case .onboardingPocketsSectionHeader: return "Everyday Pockets"
        case .onboardingPocketsSelected: return "selected"
        case .onboardingPocketsRecommendation: return "Recommended: 2–3"
        case .onboardingContinue: return "Continue"
        case .onboardingFinish: return "Start Tracking"
        case .onboardingBack: return "Back"
        case .onboardingPrivacyBadge: return "100% Private & Anonymous"
        case .currencyPreference: return "Currency"
        case .resetOnboarding: return "View Introduction"
        case .support: return "Support"
        case .privacyPolicy: return "Privacy Policy"
        case .termsOfUse: return "Terms of Use"
        case .onboardingCapabilitiesHeader: return "What Struku Can Do"
        case .onboardingStep1Headline: return "Smart tools, zero friction."
        case .onboardingStep1Lead: return "Smart tools, zero friction."
        case .onboardingCapScanTitle: return "Receipt Scanner"
        case .onboardingCapScanDesc: return "Scan a receipt to fill in the store, items and total."
        case .onboardingCapPocketsTitle: return "Categories"
        case .onboardingCapPocketsDesc: return "See where your money goes, from groceries to travel."
        case .onboardingCapInsightsTitle: return "Spending Totals"
        case .onboardingCapInsightsDesc: return "Check what you spent this week, month or year."
        case .onboardingCapPrivateTitle: return "Private by Default"
        case .onboardingCapPrivateDesc: return "No account needed. Your data stays on your device unless you turn on Google Gemini scanning."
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
        case .loginPrivacyNote: return "By continuing, you agree to our [Terms]({terms}) and [Privacy Policy]({privacy})."
        case .tabHome: return "Home"
        case .tabProfile: return "Settings"
        case .appTitle: return "Struku"
        case .totalExpenditure: return "Total Spent"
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
        case .noTransactions: return "No Expenses"
        case .noTransactionsSubtext: return "Expenses you add for this period appear here."
        case .noSpendingRecorded: return "No spending recorded."
        case .newEntry: return "New Expense"
        case .amount: return "Amount"
        case .category: return "Category"
        case .date: return "Date"
        case .noteOptional: return "Note (Optional)"
        case .addExpenseButton: return "Add Expense"
        case .cancel: return "Cancel"
        case .save: return "Save"
        case .delete: return "Delete"
        case .done: return "Done"
        case .scanReceipt: return "Scan Receipt"
        case .scanReceiptSubtitle: return "Take or choose a photo to fill in the store, items and total."
        case .openCamera: return "Use Camera"
        case .photoLibrary: return "Choose Photo"
        case .trySampleReceipt: return "Try Sample Receipt"
        case .scanningReceipt: return "Reading Receipt…"
        case .reviewScannedReceipt: return "Review Receipt"
        case .merchant: return "Store"
        case .recognizedItems: return "Items"
        case .noItemsDetected: return "No items found. Only the total will be saved."
        case .totalNotFound: return "The total couldn’t be read. Enter it to save this expense."
        case .receiptUnreadable: return "Lay the receipt flat in good light, then try again."
        case .photoLoadFailed: return "This photo couldn’t be opened. Check your connection if it’s in iCloud, or choose another."
        case .saveCombinedExpense: return "Save as 1 Expense"
        case .saveIndividualItems: return "Save Items Separately"
        case .saveReceipt: return "Save to Expenses"
        case .itemsCount: return "items"
        case .aiRecognition: return "Receipt Scanning"
        case .aiEngine: return "Read With"
        case .appleVisionOnDevice: return "On Device"
        case .geminiApiKey: return "Gemini API Key (Optional)"
        case .geminiApiKeyPlaceholder: return "Gemini API Key"
        case .geminiToggle: return "Use Google Gemini"
        case .geminiToggleNote: return "Google Gemini reads receipts online. When it is on, receipt photos are sent to Google."
        case .geminiKeyNote: return "Receipt photos are sent to Google once you add your API key. Until then, receipts are read on your device."
        case .about: return "About"
        case .scanConfidence: return "Scan confidence"
        case .scanErrorTitle: return "Couldn’t Read Receipt"
        case .geminiConsentTitle: return "Send receipts to Google?"
        case .geminiConsentMessage: return "When you scan a receipt, Struku will send the photo to Google Gemini to read the store, date, items and total. Receipts can contain personal details. Google handles the photo under its own terms and privacy policy.\n\nYou can turn this off at any time. When it is off, receipts are read on your device."
        case .geminiConsentAllow: return "Allow"
        case .geminiConsentDecline: return "Don't Allow"
        case .scanReceiptButton: return "Scan"
        case .profileTitle: return "Settings"
        case .preferences: return "Preferences"
        case .language: return "Language"
        case .appVersion: return "Version"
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
        case .onboardingStep2Title: return "Mata Uang & Bahasa"
        case .onboardingStep2Subtitle: return "Anda dapat mengubahnya nanti di Pengaturan."
        case .onboardingStep3Title: return "Kategori Anda"
        case .onboardingStep3Subtitle: return "Pilih kategori yang paling sering Anda gunakan. Kategori ini muncul lebih dulu saat Anda menambah pengeluaran."
        case .onboardingPocketsSectionHeader: return "Kantong Harian"
        case .onboardingPocketsSelected: return "terpilih"
        case .onboardingPocketsRecommendation: return "Disarankan: 2–3"
        case .onboardingContinue: return "Lanjut"
        case .onboardingFinish: return "Mulai Mencatat"
        case .onboardingBack: return "Kembali"
        case .onboardingPrivacyBadge: return "100% Privat & Anonim"
        case .currencyPreference: return "Mata Uang"
        case .resetOnboarding: return "Lihat Pengenalan"
        case .support: return "Bantuan"
        case .privacyPolicy: return "Kebijakan Privasi"
        case .termsOfUse: return "Ketentuan Penggunaan"
        case .onboardingCapabilitiesHeader: return "Yang Bisa Dilakukan Struku"
        case .onboardingStep1Headline: return "Alat cerdas, tanpa ribet."
        case .onboardingStep1Lead: return "Alat cerdas, tanpa ribet."
        case .onboardingCapScanTitle: return "Pemindai Struk"
        case .onboardingCapScanDesc: return "Pindai struk untuk mengisi nama toko, barang, dan total."
        case .onboardingCapPocketsTitle: return "Kategori"
        case .onboardingCapPocketsDesc: return "Lihat ke mana uang Anda pergi, dari bahan makanan hingga perjalanan."
        case .onboardingCapInsightsTitle: return "Total Pengeluaran"
        case .onboardingCapInsightsDesc: return "Cek pengeluaran Anda minggu, bulan, atau tahun ini."
        case .onboardingCapPrivateTitle: return "Privat Sejak Awal"
        case .onboardingCapPrivateDesc: return "Tanpa akun. Data Anda tetap di perangkat kecuali Anda mengaktifkan pemindaian Google Gemini."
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
        case .loginPrivacyNote: return "Dengan melanjutkan, Anda menyetujui [Ketentuan]({terms}) dan [Kebijakan Privasi]({privacy})."
        case .tabHome: return "Beranda"
        case .tabProfile: return "Pengaturan"
        case .appTitle: return "Struku"
        case .totalExpenditure: return "Total Pengeluaran"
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
        case .noTransactions: return "Belum Ada Pengeluaran"
        case .noTransactionsSubtext: return "Pengeluaran yang Anda tambahkan untuk periode ini muncul di sini."
        case .noSpendingRecorded: return "Belum ada catatan pengeluaran."
        case .newEntry: return "Pengeluaran Baru"
        case .amount: return "Jumlah"
        case .category: return "Kategori"
        case .date: return "Tanggal"
        case .noteOptional: return "Catatan (Opsional)"
        case .addExpenseButton: return "Simpan Pengeluaran"
        case .cancel: return "Batal"
        case .save: return "Simpan"
        case .delete: return "Hapus"
        case .done: return "Selesai"
        case .scanReceipt: return "Pindai Struk"
        case .scanReceiptSubtitle: return "Ambil atau pilih foto untuk mengisi nama toko, barang, dan total."
        case .openCamera: return "Gunakan Kamera"
        case .photoLibrary: return "Pilih Foto"
        case .trySampleReceipt: return "Coba Contoh Struk"
        case .scanningReceipt: return "Membaca Struk…"
        case .reviewScannedReceipt: return "Tinjau Struk"
        case .merchant: return "Toko"
        case .recognizedItems: return "Barang"
        case .noItemsDetected: return "Barang tidak ditemukan. Hanya total yang akan disimpan."
        case .totalNotFound: return "Total tidak terbaca. Masukkan total untuk menyimpan pengeluaran ini."
        case .receiptUnreadable: return "Letakkan struk secara rata di tempat terang, lalu coba lagi."
        case .photoLoadFailed: return "Foto ini tidak dapat dibuka. Periksa koneksi jika foto ada di iCloud, atau pilih foto lain."
        case .saveCombinedExpense: return "Simpan 1 Total Pengeluaran"
        case .saveIndividualItems: return "Simpan Setiap Barang Terpisah"
        case .saveReceipt: return "Simpan ke Pengeluaran"
        case .itemsCount: return "barang"
        case .aiRecognition: return "Pemindaian Struk"
        case .aiEngine: return "Dibaca Dengan"
        case .appleVisionOnDevice: return "Di Perangkat"
        case .geminiApiKey: return "Kunci API Gemini (Opsional)"
        case .geminiApiKeyPlaceholder: return "Kunci API Gemini"
        case .geminiToggle: return "Gunakan Google Gemini"
        case .geminiToggleNote: return "Google Gemini membaca struk secara online. Jika aktif, foto struk dikirim ke Google."
        case .geminiKeyNote: return "Foto struk dikirim ke Google setelah Anda menambahkan kunci API. Sebelum itu, struk dibaca di perangkat Anda."
        case .about: return "Tentang"
        case .scanConfidence: return "Tingkat keyakinan pindai"
        case .scanErrorTitle: return "Struk Tidak Terbaca"
        case .geminiConsentTitle: return "Kirim struk ke Google?"
        case .geminiConsentMessage: return "Saat Anda memindai struk, Struku akan mengirim fotonya ke Google Gemini untuk membaca nama toko, tanggal, barang, dan total. Struk dapat memuat data pribadi. Google memproses foto sesuai ketentuan dan kebijakan privasinya sendiri.\n\nAnda dapat mematikannya kapan saja. Jika dimatikan, struk dibaca di perangkat Anda."
        case .geminiConsentAllow: return "Izinkan"
        case .geminiConsentDecline: return "Jangan Izinkan"
        case .scanReceiptButton: return "Pindai"
        case .profileTitle: return "Pengaturan"
        case .preferences: return "Preferensi"
        case .language: return "Bahasa"
        case .appVersion: return "Versi"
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
