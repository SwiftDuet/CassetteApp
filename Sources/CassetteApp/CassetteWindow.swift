import Cassette
import CassettePacking
import Foundation
import SwiftDuet

/// Work that takes a while, such as packing a folder, which the page shows over the window.
struct Activity: Codable, Equatable {
    var title: String
    var detail: String
}

/// How a notice looks.
enum NoticeKind: String, Codable {
    case success
    case failure
}

/// A message for the user, such as what was written or why something failed.
struct Notice: Codable, Equatable {
    var kind: NoticeKind
    var message: String
}

/// How the application was built, and so where its page comes from.
struct BuildInfo: Codable, Equatable {
    /// Whether it's a debug build, rather than a release one.
    var isDebug: Bool
    /// Whether the page comes from Vite's development server, with the `HotReloadable` trait, rather than from the
    /// cassette.
    var isHotReloadable: Bool

    /// This build.
    static var current: BuildInfo {
        #if DEBUG
            let isDebug = true
        #else
            let isDebug = false
        #endif
        #if HotReloadable
            let isHotReloadable = true
        #else
            let isHotReloadable = false
        #endif
        return BuildInfo(isDebug: isDebug, isHotReloadable: isHotReloadable)
    }
}

/// What a window asks of the application, which owns all of them.
@MainActor
protocol CassetteWindowDelegate: AnyObject {
    /// The menus of a window.
    func menuBar(for window: CassetteWindow) -> MenuBar
    /// A window that already shows a cassette opened another: the application shows it in a window of its own.
    func cassetteWindow(_ window: CassetteWindow, wantsToShow document: CassetteDocument)
    /// The window closed.
    func cassetteWindowDidClose(_ window: CassetteWindow)
}

/// Controller of a window that shows a cassette: its files, their content, and what it saves by compressing them.
///
/// Its page is the application's own frontend, which the executable carries in the cassette `Main`, or which Vite's
/// development server serves with the `HotReloadable` trait (see ``page``). A window without a cassette offers to open
/// one or to make one. Opening another cassette in a window that shows one opens a window of its own.
@Exposed("/FrontendSource/src/bridge/CassetteWindow.ts")
final class CassetteWindow: Window {
    /// The cassette that the window shows, or `nil` if none.
    @Tell var cassette: CassetteInfo? = nil
    /// The work in progress, or `nil` if none.
    @Tell var activity: Activity? = nil
    /// How the application was built, which the welcome says.
    @Tell var build: BuildInfo = .current
    /// The latest message for the user. Sent each time, even if it's the same as the one before.
    @Tell(emit: .always) var notice: Notice? = nil

    private(set) var document: CassetteDocument?
    weak var delegate: any CassetteWindowDelegate?

    /// The type of the files that the dialogs show and write.
    private static let cassetteType = FileType("Cassette", extensions: ["cassette"])

    init(document: CassetteDocument? = nil) {
        super.init(
            title: "Cassette",
            size: Size(width: 1080, height: 700),
            configuration: .normal.minimumSize(Size(width: 760, height: 480))
        )
        if let document {
            show(document)
        }
    }

    /// The window's page: the cassette `Main`, embedded in the executable, or, with the package's `HotReloadable`
    /// trait, Vite's development server, which `./build.sh dev` starts.
    ///
    /// The development server updates the page as its files change, with Vite's hot module replacement, and the bridge
    /// works with it as with the cassette: SwiftDuet gives an ``ExternalPage`` the bridge too.
    override var page: any Page {
        #if HotReloadable
            ExternalPage(url: URL(string: "http://localhost:5173/")!)
        #else
            CassettePage(embedded: "Main")
        #endif
    }

    /// The menus, which act on this window.
    override var menuBar: MenuBar? {
        delegate?.menuBar(for: self)
    }

    override func didClose() {
        delegate?.cassetteWindowDidClose(self)
    }

    // MARK: The page's actions

    /// Asks for a cassette and opens it.
    @Invocable func open() {
        Task {
            let dialog = FileDialog.openFile
                .title("Open a cassette")
                .types([Self.cassetteType])
            guard let url = await present(dialog) else { return }
            open(url)
        }
    }

    /// Asks for a folder and for where to write its cassette, packs it, and opens the cassette.
    @Invocable func create() {
        Task {
            let folderDialog = FileDialog.openDirectory
                .title("Choose the folder to pack into a cassette")
                .buttonLabel("Choose")
            guard let folder = await present(folderDialog) else { return }
            let saveDialog = FileDialog.saveFile(name: folder.lastPathComponent + ".cassette")
                .title("Save the cassette")
                .directory(folder.deletingLastPathComponent())
                .types([Self.cassetteType])
            guard let destination = await present(saveDialog) else { return }
            activity = Activity(
                title: "Packing \(folder.lastPathComponent)",
                detail: "Compressing each file with LZ4, at its highest level"
            )
            defer { activity = nil }
            do {
                try await Task.detached {
                    _ = try Cassette.pack(folder, to: destination, force: true)
                }.value
                let document = try CassetteDocument(contentsOf: destination)
                let count = document.cassette.paths.count
                notice = Notice(
                    kind: .success,
                    message: "Packed \(count) \(count == 1 ? "file" : "files") into \(destination.lastPathComponent)."
                )
                showOrDelegate(document)
            }
            catch {
                notice = Notice(kind: .failure, message: "Couldn't pack \(folder.lastPathComponent): \(error)")
            }
        }
    }

    /// The content of the file at `path`, for the page to show.
    @Invocable func preview(path: String) throws -> Preview {
        guard let document else {
            throw PreviewError(description: "No cassette is open.")
        }
        return try document.preview(of: path)
    }

    /// Asks where to save the file at `path`, and writes it there.
    @Invocable func extract(path: String) {
        guard let document else { return }
        let name = path.split(separator: "/").last.map(String.init) ?? path
        Task {
            let dialog = FileDialog.saveFile(name: name).title("Extract \(name)")
            guard let url = await present(dialog) else { return }
            do {
                try document.contents(at: path).write(to: url)
                notice = Notice(
                    kind: .success,
                    message: "Extracted \(name) to \(url.deletingLastPathComponent().path)."
                )
            }
            catch {
                notice = Notice(kind: .failure, message: "Couldn't extract \(name): \(error)")
            }
        }
    }

    /// Asks for a folder, and writes every file of the cassette into a new folder inside it, named after the cassette.
    @Invocable func extractAll() {
        guard let document else { return }
        Task {
            let dialog = FileDialog.openDirectory
                .title("Choose where to extract \(document.url.lastPathComponent)")
                .buttonLabel("Extract Here")
            guard let parent = await present(dialog) else { return }
            let folder = parent.appending(path: document.url.deletingPathExtension().lastPathComponent)
            activity = Activity(title: "Extracting \(document.url.lastPathComponent)", detail: folder.path)
            defer { activity = nil }
            do {
                guard !FileManager.default.fileExists(atPath: folder.path) else {
                    throw PreviewError(description: "\(folder.lastPathComponent) is already there")
                }
                let cassette = document.cassette
                try await Task.detached { try cassette.extract(to: folder) }.value
                notice = Notice(kind: .success, message: "Extracted \(cassette.paths.count) files into \(folder.path).")
            }
            catch {
                notice = Notice(kind: .failure, message: "Couldn't extract the files: \(error)")
            }
        }
    }

    // MARK: Showing cassettes

    /// Opens the cassette at `url`, here if the window shows none, or in a window of its own.
    func open(_ url: URL) {
        do {
            try showOrDelegate(CassetteDocument(contentsOf: url))
        }
        catch {
            notice = Notice(kind: .failure, message: "Couldn't open \(url.lastPathComponent): \(error)")
        }
    }

    /// Shows `document` here if the window shows none, or asks the application for a window of its own.
    private func showOrDelegate(_ document: CassetteDocument) {
        if self.document == nil || self.document?.url == document.url {
            show(document)
        }
        else {
            delegate?.cassetteWindow(self, wantsToShow: document)
        }
    }

    /// Shows `document` in this window.
    private func show(_ document: CassetteDocument) {
        self.document = document
        cassette = document.info
        title = document.url.lastPathComponent
        Desktop.shared.updateMenuBar()
    }
}
