import Foundation

public enum OSCTemplateFill {
    public static func slug(_ name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        let lowercased = trimmed.lowercased()
        let components = lowercased.components(separatedBy: " ")
        let slugComponents = components.map { component in
            component.unicodeScalars.filter { ("a"..."z").contains(Character($0)) || ("0"..."9").contains(Character($0)) || $0 == "-" || $0 == "_" }
                .map { Character($0) }
        }
        let slug = slugComponents.joined(separator: "-")
        let collapsedSlug = slug.replacingOccurrences(of: "--+", with: "-", options: .regularExpression)
        let finalSlug = collapsedSlug.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return finalSlug.isEmpty ? "untitled" : finalSlug
    }

    public static func fill(_ template: String, name: String, id: String) -> String {
        var filledTemplate = template.replacingOccurrences(of: "<name>", with: slug(name))
        filledTemplate = filledTemplate.replacingOccurrences(of: "<id>", with: id)
        return filledTemplate
    }
}
