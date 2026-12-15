import Foundation

/// The fusion egg: two eggs made one, each half an egg of its own (`FusionEggLook`), the DNA seam between them turning
/// as a double helix, its rungs gold. The plain fusion egg's left half is a Pokémon Egg's cream with green spots, its
/// right half violet with pale spots. A Fusion Egg of a rarity wears that rarity's egg on its left half and the Super
/// Splicers' egg two type eggs (Killian, 2026-12-15): each half takes its egg's colors and, between the seam and the
/// edge, its decorations (flames, wings, sparkles).
enum FusionEggArt {
    static let violet = EggColor(0.55, 0.36, 0.86)
    static let paleSpot = EggColor(0.86, 0.8, 0.98)
    static let strandA = EggColor(0.32, 0.86, 0.9)
    static let strandB = EggColor(1, 0.55, 0.78)
    static let rung = EggColor(0.98, 0.8, 0.32)
    private static let outline = EggColor(0.2, 0.12, 0.32)

    private static let creamSpots: [(Double, Double, Double)] = [(-0.9, 0.45, 0.17), (-0.55, -0.25, 0.2), (-1.7, -0.5, 0.18),
                                                                (-1.2, 0.05, 0.12), (-0.4, 0.75, 0.11)]
    private static let violetSpots: [(Double, Double, Double)] = [(0.9, 0.4, 0.16), (0.6, -0.3, 0.19), (1.7, -0.45, 0.17),
                                                                 (1.25, 0.1, 0.12), (0.45, 0.72, 0.1)]

    /// The plain fusion egg.
    static var design: EggDesign { design(.standard) }

    /// The egg a half is: nil for the plain halves, which this file paints.
    private static func egg(_ half: FusionEggLook.Half) -> EggDesign? {
        switch half {
        case .plain, .fusion: nil
        case .tier(let rarity): EggDesigns.design(for: .tier(rarity))
        case .type(let type): EggDesigns.design(for: type)
        }
    }

    /// A half's color at a point of the surface.
    private static func albedo(_ half: FusionEggLook.Half, _ egg: EggDesign?, _ p: EggSurfacePoint) -> EggColor {
        if let egg { return egg.surface.albedo(p) }
        if case .fusion = half { return violet.mixed(with: paleSpot, EggDesigns.spots(p, violetSpots)) }
        return EggColor.cream.mixed(with: .eggGreen, EggDesigns.spots(p, creamSpots))
    }

    static func design(_ look: FusionEggLook) -> EggDesign {
        let left = egg(look.left), right = egg(look.right)
        func isLeft(_ p: EggSurfacePoint) -> Bool {
            let (across, _) = EggDesigns.front(p)
            return abs(p.angle) < 0.9 ? across < 0 : p.angle < 0
        }
        var surface = EggSurface(albedo: { p in
            let (across, up) = EggDesigns.front(p)
            // The seam: two strands winding round each other up the middle of the front.
            let wave = 0.11 * sin(up * 7.5)
            let a = abs(across - wave), b = abs(across + wave)
            if abs(p.angle) < 0.9 {
                if a < 0.045 { return strandA }
                if b < 0.045 { return strandB }
                if abs(across) < abs(wave), (up * 7.5 / .pi * 2).truncatingRemainder(dividingBy: 1).magnitude < 0.28 {
                    return rung
                }
            }
            return isLeft(p) ? albedo(look.left, left, p) : albedo(look.right, right, p)
        })
        // A half's own egg lights it as it lights its own: glossy for a gem, the mean of the two otherwise.
        if left != nil || right != nil {
            surface.gloss = ((left?.surface.gloss ?? 0.4) + (right?.surface.gloss ?? 0.4)) / 2
            surface.shininess = ((left?.surface.shininess ?? 40) + (right?.surface.shininess ?? 40)) / 2
        }
        if left?.surface.emission != nil || right?.surface.emission != nil {
            surface.emission = { p in isLeft(p) ? left?.surface.emission?(p) : right?.surface.emission?(p) }
        }
        if left?.surface.normal != nil || right?.surface.normal != nil {
            surface.normal = { n, p in
                (isLeft(p) ? left?.surface.normal : right?.surface.normal)?(n, p) ?? n
            }
        }
        // Each half's decorations count on its side of the seam only, which is the canvas's middle.
        let seam = EggDesigns.pixels / 2
        let leftColumns = 0..<seam, rightColumns = seam..<EggDesigns.pixels
        func halves(_ draw: @escaping (EggDesign) -> (inout EggCanvas, EggFrame) -> Void)
            -> (inout EggCanvas, EggFrame) -> Void {
            { canvas, f in
                if let left { canvas.clipped(toColumns: leftColumns) { draw(left)(&$0, f) } }
                if let right { canvas.clipped(toColumns: rightColumns) { draw(right)(&$0, f) } }
            }
        }
        let drawBack = halves { $0.back }, drawFront = halves { $0.front }, drawGlow = halves { $0.glow }
        // The sparkles of the plain halves: one over each, the lowest between them while a plain half is there.
        var sparkles: [(Double, Double)] = []
        if left == nil { sparkles.append((-0.7, 0.55)) }
        if right == nil { sparkles.append((0.68, 0.2)) }
        if left == nil || right == nil { sparkles.append((0.05, 0.98)) }
        return EggDesign(surface: surface, back: drawBack, front: { canvas, f in
            drawFront(&canvas, f)
            EggDesigns.sparkles(&canvas, f, sparkles, EggColor(0.95, 0.9, 1))
        }, outline: (left?.outline ?? outline).mixed(with: right?.outline ?? outline, 0.5), glow: drawGlow)
    }
}
