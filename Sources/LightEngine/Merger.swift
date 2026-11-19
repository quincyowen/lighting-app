import Foundation

struct MergeValue: Equatable {
    var value: Double
    var releaseProgress: Double
}

struct MergeInput: Equatable {
    var id: String
    var priority: Int
    var serial: Int
    var dimmerHTP: Bool
    var values: [FixtureAttribute: MergeValue]
}

struct MergeResult: Equatable {
    var values: [FixtureAttribute: Double]
    var owners: [FixtureAttribute: String]
}

/// Priority stack.
///
/// Non-intensity attributes, and intensity on playbacks without dimmer HTP, are
/// latest-takes-precedence: higher priority wins, and equal priority goes to the
/// playback activated most recently (higher serial).
///
/// Intensity on a dimmer-HTP playback competes by level. The highest level wins,
/// even against a higher-priority LTP playback that is sitting lower.
///
/// A releasing contributor blends from its own value toward whatever is already
/// underneath it, which is the next winner rather than the fixture default.
enum Merger {
    static func merge(
        defaults: [FixtureAttribute: Double],
        inputs: [MergeInput],
        isIntensity: (FixtureAttribute) -> Bool
    ) -> MergeResult {
        var output = defaults
        var owners: [FixtureAttribute: String] = [:]

        let sorted = inputs.sorted { lhs, rhs in
            if lhs.priority != rhs.priority { return lhs.priority < rhs.priority }
            return lhs.serial < rhs.serial
        }

        for input in sorted {
            for (key, entry) in input.values {
                if input.dimmerHTP && isIntensity(key) { continue }
                applyLTP(input: input, key: key, entry: entry, output: &output, owners: &owners)
            }
        }

        for input in sorted where input.dimmerHTP {
            for (key, entry) in input.values where isIntensity(key) && entry.releaseProgress <= 0 {
                let current = output[key] ?? 0
                if entry.value > current {
                    output[key] = entry.value
                    owners[key] = input.id
                }
            }
        }

        for input in sorted where input.dimmerHTP {
            for (key, entry) in input.values where isIntensity(key) && entry.releaseProgress > 0 {
                let without = output[key] ?? 0
                let withoutOwner = owners[key]
                let progress = clamp(entry.releaseProgress, 0, 1)
                guard entry.value > without else { continue }
                output[key] = entry.value + (without - entry.value) * progress
                if progress < 1 {
                    owners[key] = input.id
                } else if let withoutOwner {
                    owners[key] = withoutOwner
                }
            }
        }

        return MergeResult(values: output, owners: owners)
    }

    private static func applyLTP(
        input: MergeInput,
        key: FixtureAttribute,
        entry: MergeValue,
        output: inout [FixtureAttribute: Double],
        owners: inout [FixtureAttribute: String]
    ) {
        let under = output[key] ?? 0
        let underOwner = owners[key]
        let progress = clamp(entry.releaseProgress, 0, 1)
        if progress > 0 {
            output[key] = entry.value + (under - entry.value) * progress
            if progress < 1 {
                owners[key] = input.id
            } else if let underOwner {
                owners[key] = underOwner
            }
        } else {
            output[key] = entry.value
            owners[key] = input.id
        }
    }
}
