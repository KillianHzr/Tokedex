import Foundation

extension PlaceScenes {
    static let kantoJohto: [String: DungeonScene] = [
        "routes12And16": DungeonScene(draw: DungeonSprites.routes12And16, still: 0.25),
        "safariZone": DungeonScene(draw: DungeonSprites.safariZone, still: 0.25),
        "silphCo": DungeonScene(draw: DungeonSprites.silphCo, still: 0),
        "celadonGameCorner": DungeonScene(draw: DungeonSprites.celadonGameCorner, still: 0),
        "pewterMuseumOfScience": DungeonScene(draw: DungeonSprites.pewterMuseumOfScience, still: 0),
        "fightingDojo": DungeonScene(draw: DungeonSprites.fightingDojo, still: 0.15),
        "sproutTower": DungeonScene(draw: DungeonSprites.sproutTower, still: 0.25),
        "slowpokeWell": DungeonScene(draw: DungeonSprites.slowpokeWell, still: 0),
        "unionCave": DungeonScene(draw: DungeonSprites.unionCave, still: 0),
        "nationalPark": DungeonScene(draw: DungeonSprites.nationalPark, still: 0.06),
        "route36": DungeonScene(draw: DungeonSprites.route36, still: 0.2),
        "lakeOfRage": DungeonScene(draw: DungeonSprites.lakeOfRage, still: 0),
        "mtMortar": DungeonScene(draw: DungeonSprites.mtMortar, still: 0),
        "mtSilver": DungeonScene(draw: DungeonSprites.mtSilver, still: 0),
        "ilexForest": DungeonScene(draw: DungeonSprites.ilexForest, still: 0),
        "burnedTower": DungeonScene(draw: DungeonSprites.burnedTower, still: 0),
        "bellTower": DungeonScene(draw: DungeonSprites.bellTower, still: 0.25),
        "whirlIslands": DungeonScene(draw: DungeonSprites.whirlIslands, still: 0),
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

    /// Sprout Tower: a tall wooden pagoda in tiers, its great central pillar swaying above the roofs.
    static func sproutTower(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x6CC24A).mixed(with: rgb(0x4FA33A), h(x, z, 101)) }, side: rgb(0x8A5A30))
        let wood = rgb(0xA8743E), roof = rgb(0x5C7A3A)
        s.box(2...5, 1...2, 2...5, wood)
        s.box(1...6, 3...3, 1...6, roof)
        s.box(3...4, 4...5, 3...4, wood)
        s.box(2...5, 6...6, 2...5, roof)
        s.box(3...4, 7...7, 3...4, wood.mixed(with: .white, 0.1))
        s.box(3...4, 8...8, 3...4, roof.mixed(with: .white, 0.1))
        s.draw(&canvas)
        let (tx, ty) = s.point(4, 4, 9)
        let sway = 3.5 * sin(phase)
        canvas.path([(tx, ty), (tx + sway * 0.4, ty - 6), (tx + sway, ty - 13)], width: 3, rgb(0xC8944E))
        canvas.ball(tx + sway, ty - 13.5, 1.4, rgb(0xD8B070), gloss: 0.3)
        canvas.outline(rgb(0x1E2E14))
    }

    /// Slowpoke Well: a stone well under a small wooden frame, a bucket on its rope, a pink tail rising out of the dark
    /// water.
    static func slowpokeWell(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            x == 4 && z == 4 ? water(x, z, phase, rgb(0x2A5A8A)) : rgb(0x7CC25A).mixed(with: rgb(0x5FA848), h(x, z, 103))
        }, side: rgb(0x8A5A30))
        for x in 3...5 { for z in 3...5 where !(x == 4 && z == 4) { s.add(x, 1, z, rgb(0xA6A6A6).mixed(with: rgb(0x8A8A8A), h(x, z, 105))) } }
        for (x, z) in [(3, 3), (5, 3)] { for y in 2...4 { s.add(x, y, z, rgb(0x7A4A24)) } }
        s.box(3...5, 5...5, 3...3, rgb(0xA0623A))
        s.draw(&canvas)
        let (bx, by) = s.point(4.5, 3.5, 5)
        let drop = 5 + 3 * sin(phase)
        canvas.line(bx, by, bx, by + drop, width: 1, rgb(0x3A2A1A))
        canvas.ellipse(bx, by + drop + 1.5, 2, 1.6, rgb(0x8A5A30), gloss: 0.2)
        let (px, py) = s.point(4.5, 4.5, 1)
        for (k, r) in [3.0, 2.4, 1.8].enumerated() { canvas.ball(px + 1.5 * Double(k) + sin(phase) * Double(k) * 0.5, py - 3 - Double(k) * 3.4, r, rgb(0xF29AB8), gloss: 0.4) }
        canvas.ball(px + 4.5 + sin(phase), py - 10.5, 1.5, .white, gloss: 0.3)
        canvas.outline(rgb(0x1E3A14))
        let age = t.truncatingRemainder(dividingBy: 1)
        EggDesigns.light(&canvas, px + 4, py - 20 + age * 18, rgb(0xB8E4FF), behind: true)
    }

    /// Union Cave: a brown cave, an underground river winding under a rock arch, a drop falling from the arch into the
    /// water.
    static func unionCave(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in abs(x - z) <= 1 ? 1 : 2 + Int(h(x, z, 107) * 2) }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x2E78B8)) : rgb(0x9A8470).mixed(with: rgb(0x7A6652), h(x, z, 109))
        }, side: rgb(0x6A5846))
        for z in [2, 4] { for y in 3...4 { s.add(1, y, z, rgb(0x8A7664)); s.add(5, y, z, rgb(0x8A7664)) } }
        for y in 3...4 { for x in 1...5 { s.add(x, y + 1, 3, rgb(0x8A7664).mixed(with: rgb(0x6A5846), h(x, y, 143))) } }
        s.add(3, 4, 3, rgb(0x6A5846))
        s.draw(&canvas)
        canvas.outline(rgb(0x22180E))
        let age = t.truncatingRemainder(dividingBy: 1)
        let (dx, dy) = s.point(3.5, 3.5, 0)
        if age < 0.6 { canvas.ball(dx, dy - 14 + age / 0.6 * 12, 1.1, rgb(0xB8E4FF), gloss: 0.4) }
        else { canvas.ellipse(dx, dy, 1 + (age - 0.6) * 8, 0.6 + (age - 0.6) * 2, rgb(0xB8E4FF), flat: true) }
    }

    /// National Park: a green park with flowers, a gravel path and a bug-catching contest booth with its flag, a
    /// butterfly over the lawn.
    static func nationalPark(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 36
        let flowers = [rgb(0xFF8AB8), rgb(0xFFE070), rgb(0xFFFFFF)]
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            if x == z || x == z + 1 { return rgb(0xE0D2A8).mixed(with: rgb(0xCDBE90), h(x, z, 113)) }
            let f = h(x, z, 115)
            return f > 0.78 ? flowers[Int(f * 10) % 3] : rgb(0x84CC5E).mixed(with: rgb(0x68B048), h(x, z, 117))
        }, side: rgb(0x8A5A30))
        for (x, z) in [(1, 5), (5, 1)] {
            for y in 1...2 { s.add(x, y, z, rgb(0x7A4A24)) }
            s.box((x - 1)...(x + 1), 3...3, (z - 1)...(z + 1), rgb(0x3EA044))
            s.add(x, 4, z, rgb(0x6CCE5A))
        }
        for x in 5...6 { s.add(x, 1, 5, rgb(0xE8E4D8)); s.add(x, 2, 5, rgb(0xE8E4D8)) }
        s.box(5...6, 3...3, 5...5, rgb(0xE04848))
        s.draw(&canvas)
        let (fx, fy) = s.point(5.5, 5.5, 3)
        flag(&canvas, fx, fy, phase, rgb(0xFFD23F))
        let bx = 20 + 12 * sin(phase), by = 16 + 3 * sin(phase * 2), flap = abs(sin(phase * 4))
        canvas.ellipse(bx - 2.5, by, 2.4, 1 + 1.4 * flap, rgb(0xFFB84A), gloss: 0.2)
        canvas.ellipse(bx + 2.5, by, 2.4, 1 + 1.4 * flap, rgb(0xFFB84A), gloss: 0.2)
        canvas.ball(bx, by, 1.1, rgb(0x5A3A1A), gloss: 0.2)
        canvas.outline(rgb(0x1E3A14))
    }

    /// Route 36: a dirt road between trees, a tree that is no tree standing in it, its arms waving.
    static func route36(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 36
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            (3...4).contains(z) ? rgb(0xD6B97E).mixed(with: rgb(0xBFA066), h(x, z, 119)) : rgb(0x6CC24A).mixed(with: rgb(0x4FA33A), h(x, z, 121))
        }, side: rgb(0x8A5A30))
        for (x, z) in [(1, 1), (5, 1), (1, 6)] {
            for y in 1...2 { s.add(x, y, z, rgb(0x7A4A24)) }
            s.box((x - 1)...(min(7, x + 1)), 3...3, (z - 1)...(min(7, z + 1)), rgb(0x2F8A3A))
            s.add(x, 4, z, rgb(0x5BBE52))
        }
        for y in 1...3 { s.add(4, y, 3, rgb(0x8A5A30)); s.add(4, y, 4, rgb(0x8A5A30)) }
        s.box(3...5, 4...4, 3...4, rgb(0x3EA044))
        s.draw(&canvas)
        let (cx, cy) = s.point(4.5, 4, 2.5)
        for side in [-1.0, 1.0] {
            let wave = 3 * sin(phase * 2 + (side > 0 ? 1.5 : 0))
            canvas.path([(cx + side * 3, cy), (cx + side * 7, cy - 3 + wave)], width: 2, rgb(0x8A5A30))
            canvas.ball(cx + side * 7.5, cy - 3.5 + wave, 1.6, rgb(0xA8743E), gloss: 0.3)
        }
        EggDesigns.light(&canvas, cx - 1.5, cy - 1, .white, behind: false)
        EggDesigns.light(&canvas, cx + 0.5, cy - 1, .white, behind: false)
        canvas.outline(rgb(0x1E3A14))
    }

    /// Lake of Rage: a deep lake ringed with grass, a red serpent coiling out of it, rippling the water.
    static func lakeOfRage(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 36
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            x == 0 || z == 0 ? rgb(0x6CC24A).mixed(with: rgb(0x4FA33A), h(x, z, 123)) : water(x, z, phase, rgb(0x2F6FC0))
        }, side: rgb(0x8A5A30))
        for z in [1, 5] { for y in 1...3 { s.add(0, y, z, rgb(0x7A4A24)) } ; s.box(0...0, 4...4, z...z, rgb(0x2F8A3A)) }
        s.draw(&canvas)
        let red = rgb(0xE04030), belly = rgb(0xF6E6B0)
        var head = (0.0, 0.0)
        for k in 0..<16 {
            let u = Double(k) / 15
            let x = 14 + u * 36, lift = sin(u * 3 * .pi + phase) * 6 + 8 * sin(u * .pi)
            let y = 38 - max(0, lift) * 1.4
            canvas.ball(x, y, 3.2 - u * 0.6, red, gloss: 0.4)
            canvas.ball(x, y + 1.6, 1.4, belly, gloss: 0.1)
            head = (x, y)
        }
        canvas.ball(head.0 + 2, head.1 - 1.5, 3.6, red, gloss: 0.4)
        canvas.polygon([(head.0 + 1, head.1 + 0.5), (head.0 + 4, head.1 + 0.5), (head.0 + 2.5, head.1 + 3.5)], .white)
        EggDesigns.light(&canvas, head.0 + 2.5, head.1 - 2.5, .black, behind: false)
        canvas.outline(rgb(0x3A0E0A))
        for i in 0..<3 {
            let age = (t + Double(i) / 3).truncatingRemainder(dividingBy: 1)
            canvas.ellipse(20 + Double(i) * 12, 46 + age * 3, 3 + age * 5, 0.8 + age, rgb(0xB8D8F8), flat: true)
        }
    }

    /// Mt. Mortar: a cave in a cliff, a waterfall pouring from its heights into a pool in a cloud of mist.
    static func mtMortar(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in x <= 2 && z <= 2 ? 7 - x - z : (x <= 4 && z <= 3 ? 2 : 1) }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x3E8ED8)) : rgb(0x8A8478).mixed(with: rgb(0x6E685C), h(x, z, 125))
        }, side: rgb(0x6A645A))
        for y in 1...4 {
            let flow = sin(Double(y) * 1.4 - phase * 3)
            s.add(1, y, 3, rgb(0x8A8478), left: rgb(0x8AD0F8).mixed(with: .white, max(0, flow) * 0.5))
        }
        for y in 2...3 { s.add(3, y, 3, rgb(0x6A645A), left: rgb(0x1E1A14)) }
        s.draw(&canvas)
        let (mx, my) = s.point(1.5, 4, 0.5)
        for k in 0..<3 {
            let age = (t + Double(k) / 3).truncatingRemainder(dividingBy: 1)
            canvas.ellipse(mx - 1 + Double(k) * 3, my - age * 5, 3 + age * 2, 1.4, rgb(0xEAF6FF), flat: true)
        }
        canvas.outline(rgb(0x1E1C16))
    }

    /// Mt. Silver: a silvery two-peaked mountain under snow, a trainer in a red cap waiting at the summit, snow falling.
    static func mtSilver(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 46
        func peak(_ x: Int, _ z: Int, _ cx: Double, _ cz: Double, _ top: Double) -> Int {
            let d = ((Double(x) - cx) * (Double(x) - cx) + (Double(z) - cz) * (Double(z) - cz)).squareRoot()
            return max(1, Int((top - d * 2.2).rounded()))
        }
        let height: (Int, Int) -> Int = { x, z in max(peak(x, z, 3.5, 3.5, 11), peak(x, z, 6, 1.5, 7)) }
        s.ground(height, top: { x, z, y in
            y >= 6 ? rgb(0xF4F8FF) : rgb(0xB0B8C8).mixed(with: rgb(0x8E98AC), h(x, z, 127))
        }, side: rgb(0x7A8498))
        s.draw(&canvas)
        let (px, py) = s.point(3.5, 3.5, 11)
        canvas.ball(px, py - 2.5, 1.6, rgb(0x3A3A4A), gloss: 0.2)
        canvas.ellipse(px, py - 4.5, 2.1, 1.1, rgb(0xE04848), flat: true)
        canvas.line(px, py - 1, px, py + 1, width: 2, rgb(0x3A3A4A))
        canvas.outline(rgb(0x22263A))
        for i in 0..<9 {
            let age = (t + h(i, 1, 129)).truncatingRemainder(dividingBy: 1)
            EggDesigns.light(&canvas, 4 + h(i, 0, 129) * 56 + 2 * sin(age * 6 + Double(i)), 2 + age * 52, .white, behind: true)
        }
    }

    /// Ilex Forest: a dark old forest, its shrine glowing in a clearing, green lights drifting round it.
    static func ilexForest(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x3E7A3A).mixed(with: rgb(0x2E5E2E), h(x, z, 131)) }, side: rgb(0x4A3220))
        for (x, z, hgt) in [(0, 1, 5), (1, 5, 4), (5, 0, 4), (6, 6, 5), (0, 6, 3)] {
            for y in 1...hgt { s.add(x, y, z, rgb(0x4A3220)) }
            s.box(max(0, x - 1)...min(7, x + 1), (hgt + 1)...(hgt + 1), max(0, z - 1)...min(7, z + 1), rgb(0x1E5A2E))
            s.add(x, hgt + 2, z, rgb(0x2E7A3A))
        }
        for z in [3, 5] { for y in 1...3 { s.add(3, y, z, rgb(0xB8844A)) } }
        s.box(3...3, 4...4, 3...5, rgb(0xC8944E))
        s.add(3, 4, 4, rgb(0xC8944E), glow: true)
        s.draw(&canvas)
        let (sx, sy) = s.point(3.5, 4.5, 2)
        canvas.ball(sx, sy + 1, 2.2 + 0.4 * sin(phase * 2), rgb(0xA8F0A0), gloss: 0.5)
        canvas.outline(rgb(0x0E1E10))
        for i in 0..<6 {
            let a = phase + Double(i) * 1.05
            EggDesigns.light(&canvas, sx + cos(a) * (8 + Double(i)), sy - 6 + sin(a * 1.3) * 7, rgb(0xB8FF9A), behind: false)
        }
    }

    /// Burned Tower: a tower charred black and half fallen in, flames still licking its base, embers rising.
    static func burnedTower(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x4A3E3A).mixed(with: rgb(0x362C2A), h(x, z, 133)) }, side: rgb(0x2E2422))
        for y in 1...7 { for x in 2...4 { for z in 2...4 {
            if y >= 6 && x + z >= 7 { continue }
            if y >= 5 && x == 4 && z == 4 { continue }
            s.add(x, y, z, rgb(0x5A4A44).mixed(with: rgb(0x2E2624), h(x + y, z, 135)))
        } } }
        for (x, y, z) in [(4, 3, 4), (3, 4, 4), (4, 2, 3)] { s.add(x, y, z, rgb(0x5A4A44), left: rgb(0x14100E), right: rgb(0x14100E)) }
        s.add(1, 1, 4, rgb(0x6A5A52)); s.add(1, 2, 4, rgb(0x6A5A52)); s.add(6, 1, 3, rgb(0x6A5A52))
        s.draw(&canvas)
        canvas.outline(rgb(0x120C0A))
        for (i, (x, z)) in [(4.0, 5.5), (5.5, 4.5), (2.5, 5.5)].enumerated() {
            let (fx, fy) = s.point(x, z, 1)
            let flick = 0.5 + 0.5 * sin(phase * 3 + Double(i) * 2)
            canvas.flame(baseX: fx, baseY: fy, height: 7 + 4 * flick, width: 2.6, lean: 0.1 * sin(phase * 2 + Double(i)),
                         outer: rgb(0xFF5A1A), middle: rgb(0xFFA02A), core: rgb(0xFFE070))
        }
        let (ex, ey) = s.point(4, 4, 4)
        for i in 0..<5 {
            let age = (t * 2 + h(i, 1, 137)).truncatingRemainder(dividingBy: 1)
            EggDesigns.light(&canvas, ex + (h(i, 0, 137) - 0.5) * 16 * age, ey - age * 22, age < 0.5 ? rgb(0xFFC23A) : rgb(0xFF5A1A), behind: true)
        }
    }

    /// Bell Tower: a tall golden pagoda, a great bell swinging at its top, a rainbow of light behind it.
    static func bellTower(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 44
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xD8C89A).mixed(with: rgb(0xC4B482), h(x, z, 139)) }, side: rgb(0x8E7E50))
        let wall = rgb(0xE8B84A), roof = rgb(0xB8782E)
        s.box(2...5, 1...2, 2...5, wall)
        s.box(1...6, 3...3, 1...6, roof)
        s.box(3...4, 4...5, 3...4, wall)
        s.box(2...5, 6...6, 2...5, roof)
        s.box(3...4, 7...8, 3...4, wall)
        s.box(2...5, 9...9, 2...5, roof)
        s.draw(&canvas)
        let (bx, by) = s.point(4, 4, 10)
        let swing = 3 * sin(phase)
        canvas.line(bx, by, bx + swing * 0.3, by - 4, width: 1, rgb(0x6A4A1A))
        canvas.polygon([(bx + swing - 3, by - 0.5), (bx + swing + 3, by - 0.5), (bx + swing + 1.6, by - 5), (bx + swing - 1.6, by - 5)], rgb(0xFFD84A))
        canvas.ball(bx + swing, by, 1.2, rgb(0xB8782E), gloss: 0.3)
        canvas.outline(rgb(0x4A3210))
        let bands = [rgb(0xFF6A6A), rgb(0xFFC25A), rgb(0xFFF07A), rgb(0x7AE07A), rgb(0x6AB4FF), rgb(0xB48CFF)]
        for (k, color) in bands.enumerated() {
            for step in 0...40 {
                let a = Double.pi * (0.1 + 0.8 * Double(step) / 40)
                EggDesigns.light(&canvas, 32 - cos(a) * (24 - Double(k)), 30 - sin(a) * (22 - Double(k)), color.mixed(with: .white, 0.15 * max(0, sin(phase + Double(step) / 6))), behind: true)
            }
        }
    }

    /// Whirl Islands: two rocky islets in the sea, a whirlpool turning between them with a glint of silver at its heart.
    static func whirlIslands(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 36
        s.ground({ x, z in
            if x <= 2 && z <= 2 { return 2 + max(0, 2 - abs(x - 1) - abs(z - 1)) }
            if x >= 6 && z >= 5 { return 2 + max(0, 1 - abs(x - 6) - abs(z - 6)) }
            return 1
        }, top: { x, z, y in y == 0 ? water(x, z, phase, rgb(0x3E7ED0)) : rgb(0x9A9A9A).mixed(with: rgb(0x7E7E7E), h(x, z, 141)) }, side: rgb(0x5A6A80))
        s.add(1, 5, 1, rgb(0x3A3A44), left: rgb(0x14141A))
        s.draw(&canvas)
        let (cx, cy) = s.point(4.5, 4.5, 0.5)
        canvas.fill(cx - 17, cy - 8, cx + 17, cy + 8) { x, y in
            let dx = (x - cx) / 17, dy = (y - cy) / 7.5
            let r = (dx * dx + dy * dy).squareRoot()
            guard r < 1, r > 0.12 else { return r <= 0.12 ? rgb(0x0E2A5A) : nil }
            let arm = sin(atan2(dy, dx) * 2 + r * 7 - phase * 2)
            return arm > 0.3 ? rgb(0xE6F2FF) : rgb(0x1E5AA8).mixed(with: rgb(0x3E7ED0), r)
        }
        canvas.outline(rgb(0x10264A))
        canvas.sparkle(cx, cy - 6 - 2 * sin(phase), 1 + 2 * max(0, sin(phase * 2)), rgb(0xF4F6FF))
    }
}
