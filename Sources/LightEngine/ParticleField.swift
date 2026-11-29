import Foundation

public struct ParticleField {
    public struct Particle: Equatable {
        public var x: Double
        public var y: Double
        public var vx: Double
        public var vy: Double
        public var life: Double
        public init(x: Double, y: Double, vx: Double, vy: Double, life: Double) {
            self.x = x
            self.y = y
            self.vx = vx
            self.vy = vy
            self.life = life
        }
    }
    public private(set) var particles: [Particle]
    public init(maxParticles: Int = 256, drag: Double = 1.0, lifetime: Double = 1.0) {
        self.particles = []
        self.maxParticles = maxParticles
        self.drag = drag
        self.lifetime = lifetime
    }
    
    private let maxParticles: Int
    private let drag: Double
    private let lifetime: Double
    
    public mutating func emit(x: Double, y: Double, vx: Double, vy: Double) {
        particles.append(Particle(x: x, y: y, vx: vx, vy: vy, life: 1))
        
        // Remove oldest particles if we exceed the limit
        while particles.count > maxParticles && particles.count > 0 {
            particles.removeFirst()
        }
    }
    
    public mutating func step(dt: Double) {
        guard dt > 0 else { return }
        
        for i in 0..<particles.count {
            var particle = particles[i]
            particle.x += particle.vx * dt
            particle.y += particle.vy * dt
            
            let f = max(0, 1 - drag * dt)
            particle.vx *= f
            particle.vy *= f
            
            particle.life -= dt / lifetime
            
            // Update the particle in the array
            particles[i] = particle
        }
        
        // Remove dead particles or particles outside bounds
        particles.removeAll { particle in
            particle.life <= 0 || 
            particle.x < 0 || particle.x > 1 ||
            particle.y < 0 || particle.y > 1
        }
    }
    
    /// Row-major cols * rows levels 0...1.
    public func render(cols: Int, rows: Int) -> [Double] {
        guard cols > 0 && rows > 0 else { return [] }
        
        var level = Array(repeating: 0.0, count: cols * rows)
        
        for particle in particles {
            let col = min(cols - 1, Int(particle.x * Double(cols)))
            let row = min(rows - 1, Int(particle.y * Double(rows)))
            let index = row * cols + col
            level[index] = max(level[index], particle.life)
        }
        
        return level
    }
}