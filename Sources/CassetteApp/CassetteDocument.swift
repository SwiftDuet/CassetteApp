import Cassette
import Foundation

/// A file of the cassette, as the page lists it.
struct FileInfo: Codable, Equatable {
    /// The file's path in the cassette, such as `assets/app.js`.
    var path: String
    /// The file's MIME type, such as `text/javascript`.
    var mimeType: String
    /// The file's length, in bytes.
    var length: Int
    /// The bytes that the file takes in the cassette.
    var storedLength: Int
    /// Whether the file is compressed with LZ4.
    var isCompressed: Bool
    /// The CRC-32 of the file's content, in hexadecimal, such as `cbf43926`.
    var crc32: String
}

/// The cassette that a window shows.
struct CassetteInfo: Codable, Equatable {
    /// The cassette's file name, such as `Main.cassette`.
    var name: String
    /// The path of the cassette's file.
    var location: String
    /// The length of all the files, in bytes.
    var length: Int
    /// The bytes that the files take in the cassette.
    var storedLength: Int
    /// The length of the cassette's file, in bytes, with its table and dictionary.
    var fileLength: Int
    /// The length of the dictionary that the compressed files share, in bytes.
    var dictionaryLength: Int
    /// The files, sorted by their paths.
    var files: [FileInfo]
}

/// How the page shows a file.
enum PreviewKind: String, Codable {
    /// As text, with its lines.
    case text
    /// As an image.
    case image
    /// As neither: only what the table says of it.
    case binary
}

/// A file's content, for the page to show.
struct Preview: Codable, Equatable {
    var kind: PreviewKind
    /// The text, for a text file: all of it, or its start if it's long.
    var text: String?
    /// The content, for an image. JSON carries it as base64.
    var image: Data?
    /// Whether the text is only the file's start.
    var isTruncated: Bool
}

/// Why a file can't be shown.
struct PreviewError: Error, CustomStringConvertible {
    let description: String
}

/// A cassette opened from a file: what the window shows of it, and the content of its files.
///
/// It knows nothing of windows: the window turns what it gives into the page's state.
struct CassetteDocument {
    /// The longest text that's shown, in bytes: a longer file shows its start.
    static let textLimit = 512 << 10
    /// The longest image that's shown, in bytes.
    static let imageLimit = 24 << 20
    /// The image types that the webview shows.
    static let imageTypes: Set = [
        "image/png",
        "image/apng",
        "image/jpeg",
        "image/gif",
        "image/webp",
        "image/avif",
        "image/svg+xml",
        "image/bmp",
        "image/x-icon",
    ]

    let url: URL
    let cassette: Cassette

    /// Opens the cassette in the file at `url`.
    init(contentsOf url: URL) throws {
        self.url = url
        cassette = try Cassette(contentsOf: url)
    }

    /// What the page shows of the cassette.
    var info: CassetteInfo {
        let entries = cassette.entries
        let fileLength = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        return CassetteInfo(
            name: url.lastPathComponent,
            location: url.deletingLastPathComponent().path,
            length: entries.reduce(0) { $0 + $1.length },
            storedLength: entries.reduce(0) { $0 + $1.storedLength },
            fileLength: fileLength,
            dictionaryLength: cassette.dictionaryLength,
            files: entries.map { entry in
                FileInfo(
                    path: entry.path,
                    mimeType: entry.mimeType,
                    length: entry.length,
                    storedLength: entry.storedLength,
                    isCompressed: entry.isCompressed,
                    crc32: String(format: "%08x", entry.crc32)
                )
            }
        )
    }

    /// The content of the file at `path`, as the page shows it.
    func preview(of path: String) throws -> Preview {
        guard let mimeType = cassette.mimeType(at: path) else {
            throw PreviewError(description: "The cassette has no file \(path).")
        }
        let type = Self.baseType(of: mimeType)
        let length = cassette.entries.first { $0.path == path }?.length ?? 0
        if Self.imageTypes.contains(type), length <= Self.imageLimit {
            return try Preview(kind: .image, text: nil, image: contents(at: path), isTruncated: false)
        }
        let content = try contents(at: path)
        guard let text = Self.text(of: content, mimeType: type) else {
            return Preview(kind: .binary, text: nil, image: nil, isTruncated: false)
        }
        return Preview(kind: .text, text: text, image: nil, isTruncated: content.count > Self.textLimit)
    }

    /// The content of the file at `path`, decompressed and checked.
    func contents(at path: String) throws -> Data {
        guard let content = cassette.contents(at: path) else {
            throw PreviewError(description: "The content of \(path) is damaged.")
        }
        return content
    }

    /// The start of `content` as text, if it's text: of a text type, or valid UTF-8 without NUL.
    static func text(of content: Data, mimeType: String) -> String? {
        let start = content.prefix(textLimit)
        if let text = String(data: start, encoding: .utf8), !text.contains("\0") {
            return text
        }
        // A cut in the middle of a character, at the limit.
        for drop in 1 ... 3 where start.count == textLimit {
            if let text = String(data: start.dropLast(drop), encoding: .utf8), !text.contains("\0") {
                return text
            }
        }
        return isText(mimeType) ? String(decoding: start, as: UTF8.self) : nil
    }

    /// Whether `mimeType`, without parameters, is a kind of text.
    static func isText(_ mimeType: String) -> Bool {
        mimeType.hasPrefix("text/") || mimeType.hasSuffix("+json") || mimeType.hasSuffix("+xml")
            || ["application/json", "application/javascript", "application/xml", "image/svg+xml"].contains(mimeType)
    }

    /// `mimeType` without its parameters, in lower case: `text/html` for `text/html; charset=utf-8`.
    static func baseType(of mimeType: String) -> String {
        mimeType.prefix { $0 != ";" }.trimmingCharacters(in: .whitespaces).lowercased()
    }
}
