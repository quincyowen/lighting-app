import Foundation

/// Command-line flags. AppKit reads `-key value` pairs into UserDefaults and treats a stray bare path as a document to open,
/// which stops the window from appearing. The `-key=value` form is a single token, so it avoids both.
enum LaunchArgs {
    /// True for `-name`, `-name=1` and `-name=yes`; false for `-name=0`, `-name=no` and `-name=false`.
    static func has(_ arguments: [String], _ name: String) -> Bool {
        for argument in arguments {
            if argument == name { return true }
            if argument.hasPrefix(name + "=") {
                let value = argument.dropFirst(name.count + 1).lowercased()
                return !["0", "no", "false", "off", ""].contains(value)
            }
        }
        return false
    }

    /// The value of `-name value` or `-name=value`.
    static func value(_ arguments: [String], _ name: String) -> String? {
        for (index, argument) in arguments.enumerated() {
            if argument.hasPrefix(name + "="), argument.count > name.count + 1 { return String(argument.dropFirst(name.count + 1)) }
            if argument == name, arguments.indices.contains(index + 1) { return arguments[index + 1] }
        }
        return nil
    }
}
