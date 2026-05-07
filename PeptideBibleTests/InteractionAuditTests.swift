import XCTest

final class InteractionAuditTests: XCTestCase {
    func testViewsDoNotShipPlaceholderButtonActions() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let viewsURL = repositoryURL.appendingPathComponent("PeptideBible/Views")

        let swiftFiles = try XCTUnwrap(
            FileManager.default.enumerator(at: viewsURL, includingPropertiesForKeys: nil)?
                .compactMap { $0 as? URL }
                .filter { $0.pathExtension == "swift" }
        )

        let patterns: [(label: String, regex: NSRegularExpression)] = try [
            ("empty Button action", #"Button\s*\{\s*\}"#),
            ("empty titled Button action", #"Button\((?![^)]*"Cancel")[^)]*\)\s*\{\s*\}"#),
            ("TODO Button action", #"Button\s*\{\s*/\*\s*TODO"#),
            ("TODO inline Button action", #"Button\s*\{[^\n}]*TODO"#),
            ("empty tap gesture", #"\.onTapGesture\s*\{\s*\}"#)
        ].map { label, pattern in
            (label, try NSRegularExpression(pattern: pattern))
        }

        var findings: [String] = []

        for fileURL in swiftFiles {
            let source = try String(contentsOf: fileURL, encoding: .utf8)
            let range = NSRange(source.startIndex..<source.endIndex, in: source)

            for pattern in patterns {
                let matches = pattern.regex.matches(in: source, range: range)
                for match in matches {
                    guard let sourceRange = Range(match.range, in: source) else { continue }
                    let line = source[..<sourceRange.lowerBound].filter { $0 == "\n" }.count + 1
                    let relativePath = fileURL.path.replacingOccurrences(of: repositoryURL.path + "/", with: "")
                    findings.append("\(relativePath):\(line) contains \(pattern.label)")
                }
            }
        }

        XCTAssertTrue(
            findings.isEmpty,
            "Placeholder controls should be wired or removed before TestFlight:\n" + findings.joined(separator: "\n")
        )
    }
}
