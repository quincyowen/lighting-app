import Foundation

public enum PresetUsage {
    public static func unused(presetIDs: [String], cuePresets: [String: [String]]) -> [String] {
        let usageCount = PresetUsage.usageCount(presetIDs: presetIDs, cuePresets: cuePresets)
        return presetIDs.filter { usageCount[$0] == 0 }
    }
    
    public static func cuesUsing(_ presetID: String, cuePresets: [String: [String]]) -> [String] {
        return cuePresets.compactMap { cueID, presetList in
            if presetList.contains(presetID) {
                return cueID
            }
            return nil
        }.sorted()
    }
    
    public static func usageCount(presetIDs: [String], cuePresets: [String: [String]]) -> [String: Int] {
        var result: [String: Int] = [:]
        
        for presetID in presetIDs {
            let count = cuePresets.compactMap { _, presetList in
                presetList.contains(presetID) ? 1 : nil
            }.count
            
            result[presetID] = count
        }
        
        return result
    }
}