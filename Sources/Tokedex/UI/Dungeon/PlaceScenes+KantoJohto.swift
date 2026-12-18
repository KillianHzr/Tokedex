import Foundation

extension PlaceScenes {
    static let kantoJohto: [String: DungeonScene] = [
        "routes12And16": DungeonScene(draw: DungeonSprites.routes12And16, still: 0.25),
        "safariZone": DungeonScene(draw: DungeonSprites.safariZone, still: 0.25),
        "silphCo": DungeonScene(draw: DungeonSprites.silphCo, still: 0),
        "celadonGameCorner": DungeonScene(draw: DungeonSprites.celadonGameCorner, still: 0),
        "pewterMuseumOfScience": DungeonScene(draw: DungeonSprites.pewterMuseumOfScience, still: 0),
        "fightingDojo": DungeonScene(draw: DungeonSprites.fightingDojo, still: 0.15),
        "sproutTower": DungeonScene(draw: DungeonSprites.sproutTowerLore, still: 0),
        "slowpokeWell": DungeonScene(draw: DungeonSprites.slowpokeWellLore, still: 0),
        "unionCave": DungeonScene(draw: DungeonSprites.unionCaveLore, still: 0),
        "nationalPark": DungeonScene(draw: DungeonSprites.nationalParkLore, still: 0),
        "route36": DungeonScene(draw: DungeonSprites.route36Lore, still: 0),
        "lakeOfRage": DungeonScene(draw: DungeonSprites.lakeOfRageLore, still: 0),
        "mtMortar": DungeonScene(draw: DungeonSprites.mtMortarLore, still: 0),
        "mtSilver": DungeonScene(draw: DungeonSprites.mtSilverLore, still: 0),
        "ilexForest": DungeonScene(draw: DungeonSprites.ilexForestLore, still: 0),
        "burnedTower": DungeonScene(draw: DungeonSprites.burnedTowerLore, still: 0),
        "bellTower": DungeonScene(draw: DungeonSprites.bellTowerLore, still: 0),
        "whirlIslands": DungeonScene(draw: DungeonSprites.whirlIslandsLore, still: 0),
    ]
}

extension DungeonSprites {
    /// Routes 12 and 16: a plank bridge over the sea, a Snorlax asleep across it, its breath rising in Zs.
    static func routes12And16(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 36
        s.ground({ _, z in (3...4).contains(z) ? 2 : 1 }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x3E8ED8)) : (x.isMultiple(of: 2) ? rgb(0xB88A55) : rgb(0xA27440))
        }, side: rgb(0x2F5F9A))
        for x in stride(from: 0, to: 8, by: 2) { for z in [3, 4] { s.add(x, 2, z, rgb(0x6A4A2C)) } }
        s.draw(&canvas)
        let (bx, by) = s.point(4, 4, 2)
        let breath = 0.5 * sin(phase)
        canvas.ball(bx, by - 6, 7.5 + breath, rgb(0x3C6E78), gloss: 0.3)
        canvas.ellipse(bx, by - 4.5, 4.6, 4.4 + breath, rgb(0xF1E6C8), gloss: 0.2)
        canvas.ball(bx - 1, by - 14 + breath, 4.4, rgb(0x3C6E78), gloss: 0.3)
        canvas.ellipse(bx - 1, by - 12.4 + breath, 3, 2.1, rgb(0xF1E6C8), gloss: 0.2)
        canvas.line(bx - 3, by - 14.5 + breath, bx - 1.4, by - 14.5 + breath, width: 1, rgb(0x1E2A30))
        canvas.line(bx + 0.4, by - 14.5 + breath, bx + 2, by - 14.5 + breath, width: 1, rgb(0x1E2A30))
        canvas.outline(rgb(0x142A4A))
        for k in 0..<2 {
            let age = (t + Double(k) * 0.5).truncatingRemainder(dividingBy: 1)
            let zx = bx + 6 + age * 6, zy = by - 18 - age * 12, size = 1.5 + age * 1.5
            canvas.path([(zx - size, zy - size), (zx + size, zy - size), (zx - size, zy + size), (zx + size, zy + size)], width: 1, .white)
        }
    }

    /// Safari Zone: a fenced field of grass with a pond and two trees, a Safari Ball bouncing in it.
    static func safariZone(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 36
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            (3...5).contains(x) && (2...4).contains(z) ? water(x, z, phase, rgb(0x4F9BDB)) : rgb(0x7CC25A).mixed(with: rgb(0x5FA848), h(x, z, 91))
        }, side: rgb(0x8A5A30))
        for i in 0..<8 {
            if i != 3 && i != 4 { s.add(7, 1, i, rgb(0xC8A06A)); s.add(i, 1, 7, rgb(0xC8A06A)) }
        }
        for (x, z) in [(1, 1), (1, 5)] {
            s.add(x, 1, z, rgb(0x7A4A24)); s.add(x, 2, z, rgb(0x7A4A24))
            s.box((x - 1)...(x + 1), 3...3, (z - 1)...(z + 1), rgb(0x2F8A3A))
            s.add(x, 4, z, rgb(0x5BBE52))
        }
        s.draw(&canvas)
        let (px, py) = s.point(5.5, 6, 1)
        let hop = abs(sin(phase * 2)) * 6
        canvas.ball(px, py - 3 - hop, 3.2, rgb(0x5E7A32), gloss: 0.35)
        canvas.line(px - 3.2, py - 3 - hop, px + 3.2, py - 3 - hop, width: 1, rgb(0xE6D49A))
        canvas.outline(rgb(0x1E3A14))
    }

    /// Silph Co.: a tall white tower of blue glass, the lit windows flickering, a red beacon blinking at its top.
    static func silphCo(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x9AA2B0).mixed(with: rgb(0x848C9A), h(x, z, 93)) }, side: rgb(0x646C7A))
        for y in 1...9 { for x in 2...4 { for z in 2...4 {
            let glass = y.isMultiple(of: 2) == false
            let lit = sin(phase * 2 + Double(x * 2 + y * 3 + z)) > 0.2
            s.add(x, y, z, rgb(0xE4E8EE),
                  left: glass && z == 4 ? (lit ? rgb(0xBFE4FF) : rgb(0x4F86C8)) : nil,
                  right: glass && x == 4 ? (lit ? rgb(0x9CCBF2) : rgb(0x3E6EAE)) : nil)
        } } }
        s.box(5...6, 1...2, 1...3, rgb(0xCDD2DC))
        s.box(2...4, 10...10, 2...4, rgb(0x4A5668))
        s.draw(&canvas)
        let (bx, by) = s.point(3.5, 3.5, 11)
        canvas.line(bx, by, bx, by - 4, width: 1, rgb(0x4A5668))
        if sin(phase * 2) > -0.2 { canvas.ball(bx, by - 5, 1.6, rgb(0xFF3A3A), gloss: 0.5) }
        canvas.outline(rgb(0x1E2634))
    }

    /// Celadon Game Corner: a pink hall whose slot reels spin on its front, the marquee lights chasing round the roof.
    static func celadonGameCorner(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xA6A0B4).mixed(with: rgb(0x8E889E), h(x, z, 95)) }, side: rgb(0x6E6880))
        let reels = [rgb(0xF04848), rgb(0xFFD84A), rgb(0xFFFFFF), rgb(0x5AC85A)]
        for x in 1...5 { for y in 1...3 { for z in 1...4 {
            var left: C? = nil
            if z == 4 {
                if y == 2, (2...4).contains(x) { left = reels[(Int(t * 12) + x * 2) % 4] }
                else if y == 1, x == 3 { left = rgb(0x2A1A30) }
            }
            s.add(x, y, z, rgb(0xE8789A), left: left)
        } } }
        for x in 0...6 { for z in 0...5 where x == 0 || x == 6 || z == 0 || z == 5 {
            let on = (x + z + Int(t * 6)).isMultiple(of: 2)
            s.add(x, 4, z, on ? rgb(0xFFE070) : rgb(0xB84A6E), glow: on)
        } }
        s.box(1...5, 4...4, 1...4, rgb(0xC85A80))
        s.box(2...4, 5...5, 2...3, rgb(0xE8789A))
        s.draw(&canvas)
        let (cx, cy) = s.point(3, 3, 6)
        canvas.sparkle(cx, cy - 2, 1 + 2 * max(0, sin(2 * Double.pi * t * 2)), rgb(0xFFF2A0))
        canvas.outline(rgb(0x3A1A2A))
    }

    /// Pewter Museum of Science: a stone hall with columns and a pediment, a rocket model standing beside it.
    static func pewterMuseumOfScience(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xB8B4A4).mixed(with: rgb(0xA09C8C), h(x, z, 97)) }, side: rgb(0x7E7A6A))
        let stone = rgb(0xDCD2B8)
        s.box(1...4, 1...3, 1...4, stone)
        for z in 1...4 { s.add(0, 1, z, rgb(0x9A8A6A)) }
        for x in [1, 3, 4] { for y in 1...3 { s.add(x, y, 5, rgb(0xF4EFE0)) } }
        s.box(1...4, 4...4, 1...5, stone.mixed(with: .white, 0.2))
        s.box(2...3, 5...5, 2...5, stone.mixed(with: .white, 0.3))
        s.add(2, 6, 3, rgb(0x6A8AB8))
        for y in 1...5 { s.add(6, y, 6, rgb(0xF2F2F6)) }
        s.add(6, 6, 6, rgb(0xE04848))
        s.draw(&canvas)
        let (rx, ry) = s.point(6.5, 6.5, 0.5)
        canvas.flame(baseX: rx, baseY: ry + 1, height: 5 + 2 * sin(phase * 4), width: 2, lean: 0, outer: rgb(0xFF7A1A), middle: rgb(0xFFC23A), core: rgb(0xFFF3B0))
        let (sx, sy) = s.point(4, 3.5, 6.5)
        canvas.sparkle(sx, sy, 1 + 2 * max(0, sin(phase * 2)), rgb(0xFFF3B0))
        canvas.outline(rgb(0x2E2A1E))
    }

    /// Saffron Fighting Dojo: a wooden hall under a red tiled roof, a sandbag swinging beside it.
    static func fightingDojo(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xD8C08A).mixed(with: rgb(0xC4AA72), h(x, z, 99)) }, side: rgb(0x8E6E40))
        for x in 1...5 { for y in 1...3 { for z in 1...4 {
            let paper = z == 4 && (x == 2 || x == 4) && y < 3
            s.add(x, y, z, rgb(0x9A6A3E), left: paper ? rgb(0xF2E8CF) : nil)
        } } }
        s.box(0...6, 4...4, 0...5, rgb(0x9C3A2E))
        s.box(2...4, 5...5, 1...4, rgb(0x8A3226))
        for y in 1...4 { s.add(7, y, 7, rgb(0x6A4A2C)) }
        for x in 5...7 { s.add(x, 5, 7, rgb(0x6A4A2C)) }
        s.draw(&canvas)
        let (fx, fy) = s.point(3.5, 2.5, 6)
        flag(&canvas, fx, fy, phase, rgb(0xE04848))
        let (ax, ay) = s.point(5.5, 7.5, 5)
        let bagX = ax + 5 * sin(phase), bagY = ay + 9 - 0.6 * abs(sin(phase))
        canvas.line(ax, ay, bagX, bagY - 3, width: 1, rgb(0x3A2A1A))
        canvas.ellipse(bagX, bagY, 2.8, 4.2, rgb(0xC85A3A), gloss: 0.3)
        canvas.outline(rgb(0x2E1A12))
    }
}
