import Foundation

public enum ScreenRay {
    public static func direction(x: Double, y: Double, eye: [Double], target: [Double], fovYDegrees: Double, width: Double, height: Double) -> [Double]? {
        // Validate inputs
        guard eye.count == 3, target.count == 3 else { return nil }
        guard width > 0, height > 0 else { return nil }
        guard fovYDegrees > 0, fovYDegrees < 180 else { return nil }
        
        let forward = [
            target[0] - eye[0],
            target[1] - eye[1],
            target[2] - eye[2]
        ]
        
        let distance = sqrt(forward[0] * forward[0] + forward[1] * forward[1] + forward[2] * forward[2])
        guard distance > 0 else { return nil }
        
        // Normalize forward vector
        let f = [
            forward[0] / distance,
            forward[1] / distance,
            forward[2] / distance
        ]
        
        // Compute right vector (cross(f, [0, 1, 0]))
        let right = [
            f[1] * 0 - f[2] * 1,
            f[2] * 0 - f[0] * 1,
            f[0] * 1 - f[1] * 0
        ]
        
        // Check if right vector is too close to zero (looking straight up/down)
        let rightLength = sqrt(right[0] * right[0] + right[1] * right[1] + right[2] * right[2])
        guard rightLength > 1e-9 else { return nil }
        
        // Normalize right vector
        let r = [
            right[0] / rightLength,
            right[1] / rightLength,
            right[2] / rightLength
        ]
        
        // Compute up vector (cross(r, f))
        let up = [
            r[1] * f[2] - r[2] * f[1],
            r[2] * f[0] - r[0] * f[2],
            r[0] * f[1] - r[1] * f[0]
        ]
        
        // Compute focal length
        let fovYRadians = fovYDegrees * .pi / 180
        let focal = (height / 2) / tan(fovYRadians / 2)
        
        // Compute normalized screen coordinates
        let cx = (x - width / 2) / focal
        let cy = (height / 2 - y) / focal
        
        // Compute direction vector
        let dir = [
            f[0] + r[0] * cx + up[0] * cy,
            f[1] + r[1] * cx + up[1] * cy,
            f[2] + r[2] * cx + up[2] * cy
        ]
        
        // Normalize direction vector
        let dirLength = sqrt(dir[0] * dir[0] + dir[1] * dir[1] + dir[2] * dir[2])
        guard dirLength > 0 else { return nil }
        
        return [
            dir[0] / dirLength,
            dir[1] / dirLength,
            dir[2] / dirLength
        ]
    }
}