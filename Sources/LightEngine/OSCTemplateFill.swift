import Foundation

public enum OSCTemplateFill {
    public static func slug(_ name: String) -> String {
        var out = ""
        for scalar in name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().unicodeScalars {
            let v = scalar.value
            if scalar == " " { out.append("-") }
            else if (97...122).contains(v) || (48...57).contains(v) || scalar == "-" || scalar == "_" { out.unicodeScalars.append(scalar) }
        }
        while out.contains("--") { out = out.replacingOccurrences(of: "--", with: "-") }
        out = out.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return out.isEmpty ? "untitled" : out
    }

    public static func fill(_ template: String, name: String, id: String) -> String {
        template.replacingOccurrences(of: "<name>", with: slug(name)).replacingOccurrences(of: "<id>", with: id)
    }
}
