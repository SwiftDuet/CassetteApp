@testable import CassetteApp
import Cassette
import CassettePacking
import Foundation
import Testing

/// A folder with a page's files, packed into a cassette, removed afterwards.
final class PackedFolder {
    let base: URL
    let cassette: URL

    init(files: [String: Data]) throws {
        base = FileManager.default.temporaryDirectory.appending(path: "CassetteAppTests-\(UUID().uuidString)")
        let folder = base.appending(path: "Page")
        for (path, content) in files {
            let file = folder.appending(path: path)
            try FileManager.default.createDirectory(
                at: file.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try content.write(to: file)
        }
        cassette = base.appending(path: "Page.cassette")
        try Cassette.pack(folder, to: cassette)
    }

    deinit {
        try? FileManager.default.removeItem(at: base)
    }
}

struct CassetteDocumentTests {
    /// The eight bytes that start every PNG file, and a little more.
    static let png = Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 13])
    static let script = Data(String(repeating: "console.log('cassette')\n", count: 400).utf8)

    @Test func describesTheCassette() throws {
        let folder = try PackedFolder(files: [
            "index.html": Data("<p>Hi</p>".utf8),
            "assets/app.js": Self.script,
            "assets/logo.png": Self.png,
        ])
        let info = try CassetteDocument(contentsOf: folder.cassette).info
        #expect(info.name == "Page.cassette")
        #expect(info.files.map(\.path) == ["assets/app.js", "assets/logo.png", "index.html"])
        #expect(info.length == Self.script.count + Self.png.count + 9)
        #expect(info.storedLength < info.length)
        #expect(info.fileLength > info.storedLength)
        let script = try #require(info.files.first)
        #expect(script.isCompressed)
        #expect(script.mimeType == "text/javascript")
        #expect(script.crc32.count == 8)
    }

    @Test func previewsTextImagesAndOtherFiles() throws {
        let folder = try PackedFolder(files: [
            "app.js": Self.script,
            "logo.png": Self.png,
            "data.bin": Data([0, 1, 2, 0xFF, 0xFE]),
        ])
        let document = try CassetteDocument(contentsOf: folder.cassette)
        let text = try document.preview(of: "app.js")
        #expect(text.kind == .text)
        #expect(text.text == String(decoding: Self.script, as: UTF8.self))
        #expect(!text.isTruncated)
        let image = try document.preview(of: "logo.png")
        #expect(image.kind == .image)
        #expect(image.image == Self.png)
        #expect(try document.preview(of: "data.bin").kind == .binary)
        #expect(throws: PreviewError.self) {
            try document.preview(of: "missing.txt")
        }
    }

    @Test func longTextShowsItsStart() throws {
        let long = Data(("a" + String(repeating: "é", count: CassetteDocument.textLimit)).utf8)
        let folder = try PackedFolder(files: ["long.txt": long])
        let preview = try CassetteDocument(contentsOf: folder.cassette).preview(of: "long.txt")
        #expect(preview.kind == .text)
        #expect(preview.isTruncated)
        // The limit falls between the two bytes of an "é", which is left out.
        #expect(preview.text?.utf8.count == CassetteDocument.textLimit - 1)
    }

    @Test func tellsTextTypesApart() {
        #expect(CassetteDocument.isText("text/css"))
        #expect(CassetteDocument.isText("application/ld+json"))
        #expect(CassetteDocument.isText("image/svg+xml"))
        #expect(!CassetteDocument.isText("image/png"))
        #expect(CassetteDocument.baseType(of: "Text/HTML; charset=utf-8") == "text/html")
    }
}
