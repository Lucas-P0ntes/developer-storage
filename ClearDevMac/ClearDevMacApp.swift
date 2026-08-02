//
//  ClearDevMacApp.swift
//  Developer Storage
//

import SwiftUI

@main
struct ClearDevMacApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup(id: "main") {
            RootView()
                .environment(model)
                .frame(minWidth: 980, minHeight: 620)
        }
        .defaultSize(width: 1220, height: 760)
        .commands {
            CommandMenu("Actions") {
                Button {
                    model.isCommandPaletteVisible = true
                } label: {
                    Text("Command Palette…")
                }
                .keyboardShortcut("k", modifiers: .command)
            }
        }

        MenuBarExtra("Developer Storage", systemImage: "internaldrive", isInserted: Bindable(model).showMenuBarExtra) {
            MenuBarExtraView()
                .environment(model)
        }
        .menuBarExtraStyle(.window)
    }
}
