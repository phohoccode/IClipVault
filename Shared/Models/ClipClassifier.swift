import Foundation

enum ClipClassifier {
    static func classify(_ text: String) -> (kind: ClipKind, sensitive: SensitiveKind?) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return (.text, nil)
        }

        let sensitive = detectSensitive(in: trimmed)

        if isLink(trimmed) {
            return (.link, sensitive)
        }

        if sensitive == nil && isPhoneNumber(trimmed) {
            return (.phone, nil)
        }

        return (.text, sensitive)
    }

    static func extractFirstURL(in text: String) -> URL? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else {
            return nil
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = detector.firstMatch(in: text, options: [], range: range),
              let url = match.url,
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else {
            return nil
        }
        return url
    }

    private static func isLink(_ trimmed: String) -> Bool {
        let lower = trimmed.lowercased()
        if lower.hasPrefix("http://") || lower.hasPrefix("https://") {
            return !trimmed.contains(where: \.isWhitespace) || extractFirstURL(in: trimmed) != nil
        }
        if lower.hasPrefix("www.") && !trimmed.contains(where: \.isWhitespace) {
            return true
        }
        if trimmed.count <= 2048, let url = extractFirstURL(in: trimmed) {
            // Treat as link if the entire clip is essentially a URL.
            let urlString = url.absoluteString
            if trimmed.count <= urlString.count + 12 {
                return true
            }
        }
        return false
    }

    private static func isPhoneNumber(_ trimmed: String) -> Bool {
        guard trimmed.count >= 8 && trimmed.count <= 20 else { return false }
        let allowedChars = CharacterSet(charactersIn: "+0123456789 ()-.")
        guard trimmed.unicodeScalars.allSatisfy({ allowedChars.contains($0) }) else {
            return false
        }

        let digits = trimmed.filter(\.isNumber)
        guard digits.count >= 9 && digits.count <= 13 else { return false }

        // Avoid matching dates like 2026-12-31 or pure repeating zeroes.
        if trimmed.range(of: #"^\d{4}[-./]\d{2}[-./]\d{2}$"#, options: .regularExpression) != nil {
            return false
        }
        if trimmed.range(of: #"^\d{2}[-./]\d{2}[-./]\d{4}$"#, options: .regularExpression) != nil {
            return false
        }

        if trimmed.hasPrefix("+") || digits.hasPrefix("0") || digits.hasPrefix("84") {
            return true
        }

        return false
    }

    private static func detectSensitive(in trimmed: String) -> SensitiveKind? {
        if isLikelyCardNumber(trimmed) {
            return .cardNumber
        }
        if isLikelyOTP(trimmed) {
            return .otp
        }
        return nil
    }

    private static func isLikelyCardNumber(_ trimmed: String) -> Bool {
        guard trimmed.count >= 13 && trimmed.count <= 25 else { return false }
        let allowedChars = CharacterSet(charactersIn: "0123456789 -")
        guard trimmed.unicodeScalars.allSatisfy({ allowedChars.contains($0) }) else {
            return false
        }
        let digits = trimmed.filter(\.isNumber)
        guard digits.count >= 13 && digits.count <= 19 else { return false }

        // Common card prefixes (Visa 4, Mastercard 5/2, Amex 3, JCB 35, Discover 6, UnionPay 62, Napas 9704)
        let validPrefix = digits.hasPrefix("4")
            || digits.hasPrefix("5")
            || digits.hasPrefix("2")
            || digits.hasPrefix("3")
            || digits.hasPrefix("6")
            || digits.hasPrefix("9704")

        guard validPrefix else { return false }
        return passesLuhnCheck(digits)
    }

    private static func passesLuhnCheck(_ digits: String) -> Bool {
        var sum = 0
        let reversed = digits.reversed().compactMap { Int(String($0)) }
        guard reversed.count == digits.count else { return false }

        for (index, digit) in reversed.enumerated() {
            if index % 2 == 1 {
                let doubled = digit * 2
                sum += doubled > 9 ? doubled - 9 : doubled
            } else {
                sum += digit
            }
        }
        return sum % 10 == 0
    }

    private static func isLikelyOTP(_ trimmed: String) -> Bool {
        // Case 1: Pure 4-8 digit numeric code, optionally split as "123 456" or "123-456"
        if trimmed.range(of: #"^\d{4,8}$"#, options: .regularExpression) != nil {
            return true
        }
        if trimmed.range(of: #"^\d{3}[\s-]\d{3}$"#, options: .regularExpression) != nil {
            return true
        }

        // Case 2: Short SMS / message containing OTP keyword + 4-8 digit code
        guard trimmed.count <= 220 else { return false }
        let lower = trimmed.lowercased()
        let keywords = [
            "otp",
            "mã xác thực",
            "ma xac thuc",
            "mã xác nhận",
            "ma xac nhan",
            "mã bảo mật",
            "ma bao mat",
            "verification code",
            "security code",
            "one-time",
            "passcode",
            "2fa"
        ]
        let hasKeyword = keywords.contains { lower.contains($0) }
        guard hasKeyword else { return false }

        return trimmed.range(of: #"\b\d{4,8}\b"#, options: .regularExpression) != nil
    }
}
