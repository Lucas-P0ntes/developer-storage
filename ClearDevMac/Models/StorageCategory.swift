import Foundation

/// Sidebar sections that group catalog items.
enum StorageCategory: String, CaseIterable, Identifiable, Hashable, Sendable {
    case developer
    case simulators
    case android
    case caches

    var id: String { rawValue }

    var title: String {
        switch self {
        case .developer:
            String(localized: "Developer", comment: "Sidebar category title: Xcode build artifacts")
        case .simulators:
            String(localized: "Simulators", comment: "Sidebar category title: Xcode simulators")
        case .android:
            String(localized: "Android", comment: "Sidebar category title: Android tooling")
        case .caches:
            String(localized: "Caches", comment: "Sidebar category title: app caches")
        }
    }

    var symbolName: String {
        switch self {
        case .developer: "hammer.fill"
        case .simulators: "ipad.and.iphone"
        case .android: "smartphone"
        case .caches: "memorychip"
        }
    }

    var subtitle: String {
        switch self {
        case .developer:
            String(localized: "Xcode build products, multi-platform device support, documentation cache, archives and test devices.", comment: "Sidebar category subtitle: Developer")
        case .simulators:
            String(localized: "Simulator devices and CoreSimulator caches managed by Xcode.", comment: "Sidebar category subtitle: Simulators")
        case .android:
            String(localized: "Gradle caches, Android SDK system images, AVDs and Android Studio caches.", comment: "Sidebar category subtitle: Android")
        case .caches:
            String(localized: "App caches plus SwiftPM and CocoaPods package caches.", comment: "Sidebar category subtitle: Caches")
        }
    }
}
