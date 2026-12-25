import Foundation

struct DiagnosticEvent: Codable {
    enum Level: String, Codable { case info, warning, error }
    let timestamp: Date
    let level: Level
    let code: String
    let message: String
    let frameSequence: UInt64?
}

/// Do not place screenshots, account identifiers, or personal data in diagnostics.
