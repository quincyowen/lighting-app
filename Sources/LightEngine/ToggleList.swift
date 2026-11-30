import Foundation

public enum ToggleList {
    public static func toggled(_ list: [Int], _ id: Int) -> [Int] {
        if list.contains(id) {
            return list.filter { $0 != id }
        } else {
            return list + [id]
        }
    }

    public static func set(_ list: [Int], ids: [Int], on: Bool) -> [Int] {
        if on {
            var newList = list
            for id in ids {
                if !newList.contains(id) {
                    newList.append(id)
                }
            }
            return newList
        } else {
            return list.filter { !ids.contains($0) }
        }
    }
}
