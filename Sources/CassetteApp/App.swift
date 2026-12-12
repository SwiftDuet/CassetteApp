import Foundation
import SwiftDuet

/// Opens the windows of the cassettes, and gives the application its menus.
///
/// The application starts with a window that shows no cassette, which offers to open or to make one. Each cassette
/// opened afterwards has a window of its own.
@MainActor
final class AppDelegate: DesktopDelegate, CassetteWindowDelegate {
    private(set) var windows: [CassetteWindow] = []

    func didFinishLaunching() {
        if windows.isEmpty {
            attach(CassetteWindow())
        }
    }

    /// Opens the cassettes that the system gives, such as those double-clicked in the Finder.
    func open(urls: [URL]) {
        for url in urls where url.isFileURL {
            if let empty = windows.first(where: { $0.document == nil }) {
                empty.open(url)
            }
            else {
                let window = CassetteWindow()
                attach(window)
                window.open(url)
            }
        }
    }

    func menuBar(for window: CassetteWindow) -> MenuBar {
        MenuBar {
            Menu.application
            Menu(Desktop.shared.standardTexts.fileMenu) {
                MenuItem("&New Cassette…", shortcut: "n") { window.create() }
                MenuItem("&Open…", shortcut: "o") { window.open() }
                MenuItem.separator
                MenuItem("&Extract All…", shortcut: KeyboardShortcut("e", modifiers: [.command, .shift])) {
                    window.extractAll()
                }
                .enabled(window.document != nil)
                MenuItem.separator
                MenuItem.close
                #if os(Windows)
                    MenuItem.separator
                    MenuItem.quit
                #endif
            }
            Menu.edit
            Menu.window
        }
    }

    func cassetteWindow(_ window: CassetteWindow, wantsToShow document: CassetteDocument) {
        attach(CassetteWindow(document: document))
    }

    func cassetteWindowDidClose(_ window: CassetteWindow) {
        windows.removeAll { $0 === window }
    }

    /// Shows `window`, and keeps it until it closes.
    private func attach(_ window: CassetteWindow) {
        window.delegate = self
        windows.append(window)
        Desktop.shared.attach(window)
    }
}

@main
struct CassetteApp {
    @MainActor
    static func main() {
        Desktop.shared.delegate = AppDelegate()
        Desktop.shared.run()
    }
}
