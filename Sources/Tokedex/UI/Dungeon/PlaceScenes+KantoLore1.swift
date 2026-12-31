import Foundation

extension DungeonSprites {
    /// A round crown of voxels, three layers thick, tinted by layer.
    private static func crown(_ s: inout Scene, _ x: Int, _ z: Int, _ top: Int, radius: Int, _ colors: [C]) {
        for layer in 0..<3 {
            let r = radius - layer
            guard r >= 0 else { continue }
            for dx in -r...r { for dz in -r...r where abs(dx) + abs(dz) <= r + (r > 1 ? 1 : 0) && (0..<8).contains(x + dx) && (0..<8).contains(z + dz) {
                s.add(x + dx, top + layer, z + dz, colors[min(colors.count - 1, layer + (h(x + dx, z + dz, 600) > 0.6 ? 1 : 0))])
            } }
        }
    }

    /// Viridian Forest from its south entrance: a dense dark wall of round crowns, one big bright tree by the entrance, a
    /// light dirt path winding in an S through tall grass, a patch of sun on it.
    static func viridianForestLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let dark = [rgb(0x1E4A2A), rgb(0x2A6236), rgb(0x357240)]
        let bend = { (d: Int) in Int((2.2 * sin(Double(d) * 0.6)).rounded()) }
        var onPath = Set<Int>()
        for x in 0..<8 { for z in 0..<8 where abs((x - z) - bend(x + z)) <= 1 && x + z >= 3 { onPath.insert(x * 8 + z) } }
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            if onPath.contains(x * 8 + z) { return (7...9).contains(x + z) ? rgb(0xBCDC64) : rgb(0xC9A064).mixed(with: rgb(0xB48C52), h(x, z, 601)) }
            return rgb(0x3A7A3A).mixed(with: rgb(0x2F6B3A), h(x, z, 602))
        }, side: rgb(0x5A3E24))
        for (x, z) in [(0, 0), (2, 0), (4, 0), (6, 0), (0, 2), (0, 4), (0, 6), (2, 2), (3, 3)] where !onPath.contains(x * 8 + z) {
            for y in 1...3 { s.add(x, y, z, rgb(0x4A2E18)) }
            crown(&s, x, z, 4, radius: 2, dark)
        }
        for x in 0..<8 { for z in 0..<8 where x + z >= 5 && abs((x - z) - bend(x + z)) >= 3 && h(x, z, 603) > 0.3 {
            s.add(x, 1, z, rgb(0x4C9A3C).mixed(with: rgb(0x3A7C34), h(x, z, 604)))
            if h(x, z, 605) > 0.4 { s.add(x, 2, z, rgb(0x6AB04A), glow: true) }
        } }
        for y in 1...4 { s.add(1, y, 6, rgb(0x6B4A2B)) }
        crown(&s, 1, 6, 5, radius: 2, [rgb(0x4C9A3C), rgb(0x66B240), rgb(0x8CCB48)])
        s.draw(&canvas)
        canvas.outline(rgb(0x10301A))
    }

    /// Diglett's Cave from Let's Go: a canyon of brown-orange and reddish earth terraces, dark round holes in the plateaus,
    /// three brown Diglett heads with pink noses coming out of them.
    static func diglettsCaveLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let height = { (x: Int, z: Int) -> Int in
            if x + z <= 3 { return 6 }
            let d = abs(x - z)
            return d <= 1 ? 1 : d == 2 ? 2 : (x + z <= 6 ? 4 : 3)
        }
        let strata = [rgb(0x8C4E36), rgb(0xA66A44), rgb(0x7A4430), rgb(0xB87A4C)]
        for x in 0..<8 { for z in 0..<8 {
            let top = height(x, z)
            for y in 0..<top {
                let side = strata[(y + x / 4) % strata.count].mixed(with: rgb(0x5A3428), h(x, z + y * 7, 610) * 0.4)
                let color = y == top - 1
                    ? (top == 1 ? rgb(0x9A4A38) : rgb(0xCC8450)).mixed(with: rgb(0xB86C44), h(x, z, 611))
                    : side
                s.add(x, y, z, color, left: y == top - 1 ? side.mixed(with: .white, 0.05) : nil)
            }
        } }
        s.draw(&canvas)
        let holes: [(Int, Int)] = [(2, 5), (5, 2), (6, 3), (1, 4)]
        for (x, z) in holes {
            let (px, py) = s.point(Double(x) + 0.5, Double(z) + 0.5, Double(height(x, z)))
            canvas.ellipse(px, py, 5, 2.7, rgb(0x6A3A28), gloss: 0.1)
            canvas.ellipse(px, py + 0.4, 3.8, 1.9, rgb(0x241616), flat: true)
        }
        for (x, z) in holes.prefix(3) {
            let (px, py) = s.point(Double(x) + 0.5, Double(z) + 0.5, Double(height(x, z)))
            let top = py - 5.5
            canvas.fill(px - 3.4, top - 3.4, px + 3.4, py + 0.5) { fx, fy in
                let dx = fx - px, dy = fy - top
                guard abs(dx) < 3.4, fy < py + 0.5 else { return nil }
                if dy < 0, dx * dx + dy * dy > 3.4 * 3.4 { return nil }
                return rgb(0x9C6A3A).mixed(with: .white, dx < -1 && dy < 0 ? 0.15 : 0)
            }
            canvas.ellipse(px, top + 2.2, 1.7, 1.1, rgb(0xF08AA8), gloss: 0.3)
            EggDesigns.light(&canvas, px - 2, top - 0.6, .black, behind: false)
            EggDesigns.light(&canvas, px + 1, top - 0.6, .black, behind: false)
        }
        canvas.outline(rgb(0x2E1B0C))
    }

    /// The Silence Bridge from Let's Go on the usual 8 x 8 block: a sea square crossed by a plank pier, a Snorlax asleep
    /// on it, head drooped and eyes shut, a small fisherman's house with a pale roof edge on a grassy islet at its size.
    static func routes12And16Lore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let sea = rgb(0x2F7FD8)
        for x in 0...7 { for z in 0...7 {
            let islet = x <= 2 && z >= 5
            let planks = (2...3).contains(z)
            s.add(x, 0, z, islet ? rgb(0x4FA040) : planks ? rgb(0x2A5A9A) : water(x, z, 0, sea))
            if islet { s.add(x, 1, z, rgb(0x5BB04A).mixed(with: rgb(0x4FA040), h(x, z, 620))) }
            if planks { s.add(x, 1, z, (x & 1 == 0) ? rgb(0xB88A52) : rgb(0xA67A44), left: x & 1 == 0 ? rgb(0xD8A868) : rgb(0x946A3C)) }
        } }
        for x in 0...1 { for y in 2...3 { for z in 5...6 {
            s.add(x, y, z, rgb(0x6A4630), left: y == 3 && x == 0 ? rgb(0xE8E0C0) : rgb(0x4A3226), right: y == 3 && z == 5 ? rgb(0xE8E0C0) : rgb(0x3A281E))
        } } }
        for x in 0...1 { for z in 5...6 { s.add(x, 4, z, rgb(0x4A4A52), left: rgb(0x5A5A64), right: rgb(0x34343C)) } }
        s.draw(&canvas)
        let (bx, by) = s.point(5.8, 2.8, 2)
        let teal = rgb(0x2E6A72), cream = rgb(0xE8D8B0)
        canvas.ball(bx, by - 5.5, 8, teal, gloss: 0.3)
        canvas.ellipse(bx, by - 4.5, 5, 4.8, cream, gloss: 0.2)
        canvas.ball(bx, by - 11.5, 4.8, teal, gloss: 0.3)
        canvas.ellipse(bx, by - 10, 3.4, 2.4, cream, gloss: 0.2)
        canvas.polygon([(bx - 4.6, by - 13), (bx - 3.4, by - 16.5), (bx - 1.6, by - 14.5)], teal)
        canvas.polygon([(bx + 1.6, by - 14.5), (bx + 3.4, by - 16.5), (bx + 4.6, by - 13)], teal)
        canvas.path([(bx - 3.2, by - 11.8), (bx - 2, by - 10.6), (bx - 0.8, by - 11.8)], width: 1, rgb(0x1E2A30))
        canvas.path([(bx + 0.8, by - 11.8), (bx + 2, by - 10.6), (bx + 3.2, by - 11.8)], width: 1, rgb(0x1E2A30))
        canvas.line(bx - 7.5, by - 2, bx - 5.5, by + 0.5, width: 2, teal)
        canvas.line(bx + 7.5, by - 2, bx + 5.5, by + 0.5, width: 2, teal)
        canvas.path([(bx + 5, by - 19), (bx + 8, by - 19), (bx + 5, by - 16), (bx + 8, by - 16)], width: 1, rgb(0xE8F0FF))
        canvas.outline(rgb(0x14304E))
    }

    /// Safari Zone's entrance from Fire Red: a pond with a central islet, tall grass on both sides, a sand path, a ring of
    /// round light green trees and one flat-crowned acacia, the warden's sand yellow house, a pink log fence.
    static func safariZoneLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let pond = { (x: Int, z: Int) in (2...6).contains(x) && (2...6).contains(z) }
        let islet = { (x: Int, z: Int) in (3...4).contains(x) && (3...4).contains(z) }
        let sand = { (x: Int, z: Int) in ((4...5).contains(x) && (0...1).contains(z)) || (x == 7 && (2...4).contains(z)) }
        s.ground({ _, _ in 2 }, top: { x, z, _ in
            if pond(x, z) && !islet(x, z) { return water(x, z, 0, rgb(0x3F7FD8)) }
            if sand(x, z) { return rgb(0xF0E0A0) }
            return rgb(0x7FC98F).mixed(with: rgb(0x68B87C), h(x, z, 630))
        }, side: rgb(0xB89A6A))
        s.add(4, 3, 4, rgb(0x4E9E5E)); s.add(3, 3, 3, rgb(0x6AB874), glow: true)
        for x in 0...1 { for z in 3...5 {
            s.add(x, 2, z, rgb(0x4E9E5E).mixed(with: rgb(0x3E8A50), h(x, z, 631)))
            if h(x, z, 632) > 0.35 { s.add(x, 3, z, rgb(0x6AB874), glow: true) }
        } }
        for (x, z) in [(1, 0), (3, 0), (0, 2)] {
            for y in 2...3 { s.add(x, y, z, rgb(0x7A4A24)) }
            crown(&s, x, z, 4, radius: 1, [rgb(0x98C860), rgb(0xA8D070), rgb(0xB8E080)])
        }
        for y in 2...4 { s.add(0, y, 7, rgb(0x7A4A24)) }
        s.box(0...1, 5...5, 6...7, rgb(0x8CC060))
        for x in [2, 6] { s.add(x, 2, 7, rgb(0xD08A8A)) }
        for z in [5, 6] { s.add(7, 2, z, rgb(0xD08A8A)) }
        s.box(6...7, 2...3, 0...1, rgb(0xDCD8C8))
        s.box(6...7, 4...4, 0...1, rgb(0xE8D890))
        s.add(6, 2, 1, rgb(0x6A4A30), left: rgb(0x4A3220), right: rgb(0x4A3220))
        s.draw(&canvas)
        canvas.outline(rgb(0x1E4A2A))
    }

    /// Kanto's abandoned Power Plant from Let's Go on the usual 8 x 8 block: a pale mint-white block with a raised gold
    /// awning over a dark door with gold diamonds, three blue windows each side, gold rounded roofs, a pipe along the foot,
    /// red and blue barrels on the grass and an electric arc over them.
    static func powerPlantLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        s.ground({ _, _ in 1 }, top: { x, z, _ in (z >= 5 && z <= 7 && x >= 2 && x <= 5 ? rgb(0xB8844A) : rgb(0x5BC040)).mixed(with: rgb(0x4FA838), h(x, z, 640)) }, side: rgb(0x6A8A48))
        let wall = rgb(0xD8E4E0), gold = rgb(0xD8B850), mint = rgb(0x9CC8B8)
        let window = rgb(0x2F86E0), door = rgb(0x1C1F23), diamond = rgb(0xE0B838)
        for x in 0...7 { for z in 0...4 {
            let centre = (3...4).contains(x)
            for y in 1...(centre ? 4 : 3) {
                var front = rgb(0xB4C8C2)
                if z == 4 {
                    if centre && y <= 3 { front = (x + y).isMultiple(of: 2) && y > 1 ? diamond : door }
                    else if !centre && y >= 2 && x % 2 == 1 { front = window }
                    else if y == 1 && !centre { front = mint }
                }
                s.add(x, y, z, y == 1 ? mint : wall, left: front, right: rgb(0xA8C4BE))
            }
            s.add(x, centre ? 5 : 4, z, gold, left: rgb(0xC8A840), right: rgb(0xA88C38))
        } }
        for x in 3...4 { s.add(x, 4, 5, gold, left: rgb(0xC8A840), right: rgb(0xA88C38)) }
        for x in 0...7 where !(3...4).contains(x) { s.add(x, 1, 5, rgb(0x6A7078), left: rgb(0x5A6068), right: rgb(0x4A5058)) }
        for (x, z, c) in [(6, 6, 0xE04030), (7, 6, 0x3F7FD8), (7, 7, 0xE04030), (0, 6, 0x3F7FD8), (0, 7, 0xE04030)] {
            s.add(x, 1, z, rgb(c), left: rgb(c).mixed(with: rgb(0xFFFFFF), 0.25), right: rgb(c).mixed(with: rgb(0x000000), 0.3))
        }
        s.draw(&canvas)
        let (zx, zy) = s.point(6.5, 6, 3)
        canvas.path([(zx - 6, zy + 1), (zx - 3, zy - 3), (zx, zy), (zx + 3, zy - 4), (zx + 6, zy - 1)], width: 1, rgb(0xFFF080))
        canvas.sparkle(zx - 3, zy - 3, 2, rgb(0xFFFFFF))
        canvas.outline(rgb(0x2A2A3A))
    }
}
