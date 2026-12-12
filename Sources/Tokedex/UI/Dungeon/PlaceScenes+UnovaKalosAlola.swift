import Foundation

extension PlaceScenes {
    static let unovaKalosAlola: [String: DungeonScene] = [
        "relicCastle": DungeonScene(draw: DungeonSprites.relicCastle, still: 0),
        "desertResort": DungeonScene(draw: DungeonSprites.desertResort, still: 0),
        "chargestoneCave": DungeonScene(draw: DungeonSprites.chargestoneCave, still: 0.1),
        "celestialTower": DungeonScene(draw: DungeonSprites.celestialTower, still: 0),
        "moorOfIcirrus": DungeonScene(draw: DungeonSprites.moorOfIcirrus, still: 0),
        "dragonspiralTower": DungeonScene(draw: DungeonSprites.dragonspiralTower, still: 0),
        "giantChasm": DungeonScene(draw: DungeonSprites.giantChasm, still: 0),
        "mistraltonCave": DungeonScene(draw: DungeonSprites.mistraltonCave, still: 0),
        "victoryRoadUnova": DungeonScene(draw: DungeonSprites.victoryRoadUnova, still: 0),
        "pinwheelForest": DungeonScene(draw: DungeonSprites.pinwheelForest, still: 0),
        "abundantShrine": DungeonScene(draw: DungeonSprites.abundantShrine, still: 0),
        "libertyGarden": DungeonScene(draw: DungeonSprites.libertyGarden, still: 0),
        "towerOfMastery": DungeonScene(draw: DungeonSprites.towerOfMastery, still: 0),
        "glitteringCave": DungeonScene(draw: DungeonSprites.glitteringCave, still: 0),
        "pokemonVillage": DungeonScene(draw: DungeonSprites.pokemonVillage, still: 0),
        "frostCavern": DungeonScene(draw: DungeonSprites.frostCavern, still: 0),
        "terminusCave": DungeonScene(draw: DungeonSprites.terminusCave, still: 0),
        "teamFlareSecretHq": DungeonScene(draw: DungeonSprites.teamFlareSecretHq, still: 0),
        "lumioseCity": DungeonScene(draw: DungeonSprites.lumioseCity, still: 0),
        "thriftyMegamartAbandonedSite": DungeonScene(draw: DungeonSprites.thriftyMegamart, still: 0),
        "vastPoniCanyon": DungeonScene(draw: DungeonSprites.vastPoniCanyon, still: 0),
        "tenCaratHill": DungeonScene(draw: DungeonSprites.tenCaratHill, still: 0),
        "aetherParadise": DungeonScene(draw: DungeonSprites.aetherParadise, still: 0),
        "altarOfTheSunne": DungeonScene(draw: DungeonSprites.altarOfTheSunne, still: 0),
        "altarOfTheMoone": DungeonScene(draw: DungeonSprites.altarOfTheMoone, still: 0),
        "ruinsOfConflict": DungeonScene(draw: DungeonSprites.ruinsOfConflict, still: 0.1),
        "ruinsOfLife": DungeonScene(draw: DungeonSprites.ruinsOfLife, still: 0),
        "ruinsOfAbundance": DungeonScene(draw: DungeonSprites.ruinsOfAbundance, still: 0),
        "ruinsOfHope": DungeonScene(draw: DungeonSprites.ruinsOfHope, still: 0),
    ]
}

extension DungeonSprites {
    /// Relic Castle: a sandstone keep half sunk in the dunes, a quicksand pit swirling beside it.
    static func relicCastle(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            if x >= 5 && z >= 5 { return rgb(0xB89048).mixed(with: rgb(0x8A6A30), 0.5 + 0.5 * sin(Double(x + z) * 1.7 - phase * 2)) }
            return rgb(0xE6CA8C).mixed(with: rgb(0xD2B070), h(x, z, 252))
        }, side: rgb(0xA8884C))
        let stone = rgb(0xCDB27A)
        s.box(1...4, 1...3, 1...4, stone)
        for (x, z) in [(1, 1), (4, 1), (1, 4), (4, 4)] { s.add(x, 4, z, stone.mixed(with: .white, 0.1)); s.add(x, 5, z, stone) }
        for (x, z) in [(2, 1), (3, 4), (4, 3), (1, 2)] { s.add(x, 4, z, stone) }
        for x in 2...3 { s.add(x, 1, 4, rgb(0x3A2E1C)) }
        s.add(2, 2, 4, rgb(0x3A2E1C)); s.add(3, 2, 4, rgb(0x3A2E1C))
        s.draw(&canvas)
        canvas.outline(rgb(0x4A3414))
        for i in 0..<6 {
            let age = (t + h(i, 0, 253)).truncatingRemainder(dividingBy: 1)
            canvas.line(age * 72 - 8, 14 + h(i, 1, 253) * 34, age * 72 - 4, 14 + h(i, 1, 253) * 34, width: 1, rgb(0xF4E4B4))
        }
    }

    /// Desert Resort: rolling dunes, two broken sandstone pillars, a hot sun and sand blown across.
    static func desertResort(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        func dune(_ x: Int, _ z: Int) -> Int { 1 + Int(1.5 + 1.4 * sin(Double(x) * 0.9 + Double(z) * 0.5)) }
        var s = Scene()
        s.base = 38
        s.ground(dune, top: { x, z, _ in rgb(0xF0D494).mixed(with: rgb(0xDDBA70), h(x, z, 254)) }, side: rgb(0xB48E50))
        for (x, z, hgt) in [(2, 5, 4), (6, 2, 3)] {
            for y in dune(x, z)..<(dune(x, z) + hgt) { s.add(x, y, z, rgb(0x9A7A50).mixed(with: rgb(0x80623C), h(x, y, 255))) }
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x5A3E14))
        canvas.ball(52, 11, 5, rgb(0xFFE070), gloss: 0.1)
        for k in 0..<8 { canvas.line(52 + cos(phase + Double(k) * 0.785) * 7, 11 + sin(phase + Double(k) * 0.785) * 7,
                                      52 + cos(phase + Double(k) * 0.785) * 10, 11 + sin(phase + Double(k) * 0.785) * 10, width: 1, rgb(0xFFD060)) }
        for i in 0..<5 {
            let age = (t * 2 + h(i, 0, 256)).truncatingRemainder(dividingBy: 1)
            canvas.line(age * 80 - 12, 24 + h(i, 1, 256) * 26, age * 80 - 6, 25 + h(i, 1, 256) * 26, width: 1, rgb(0xF8E8B8))
        }
    }

    /// Chargestone Cave: dark rock with blue-white stones floating over it, sparks jumping between them.
    static func chargestoneCave(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in 1 + (x == 0 || z == 7 ? 2 : 0) }, top: { x, z, _ in rgb(0x5A6078).mixed(with: rgb(0x474C62), h(x, z, 257)) }, side: rgb(0x383C50))
        let bob = Int(1.5 + 1.4 * sin(phase))
        for (x, z, y) in [(2, 2, 3), (5, 3, 4), (3, 6, 3)] { s.add(x, y + bob, z, rgb(0x9AD8FF), glow: true) }
        for (x, z) in [(1, 4), (6, 6)] { for y in 1...2 { s.add(x, y, z, rgb(0x707690)) } }
        s.draw(&canvas)
        canvas.outline(rgb(0x14182A))
        let a = s.point(2.5, 2.5, 3.5 + Double(bob)), b = s.point(5.5, 3.5, 4.5 + Double(bob)), c = s.point(3.5, 6.5, 3.5 + Double(bob))
        if sin(phase * 3) > -0.3 {
            for (p, q) in [(a, b), (a, c)] {
                var points = [p]
                for k in 1..<4 {
                    let u = Double(k) / 4
                    points.append((p.0 + (q.0 - p.0) * u + (h(k, Int(t * 8), 258) - 0.5) * 5, p.1 + (q.1 - p.1) * u + (h(k, Int(t * 8), 259) - 0.5) * 5))
                }
                points.append(q)
                canvas.path(points, width: 1, rgb(0xE8F8FF))
            }
        }
    }

    /// Celestial Tower: a tall pale tower with a golden bell swinging at its top, violet wisps rising around it.
    static func celestialTower(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 48
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xC4BCD8).mixed(with: rgb(0xAAA2C4), h(x, z, 260)) }, side: rgb(0x7E7698))
        s.box(2...5, 1...2, 2...5, rgb(0xE4DEF0))
        s.box(3...4, 3...6, 3...4, rgb(0xD4CCE4))
        s.box(3...4, 7...7, 3...4, rgb(0x9A8EC0))
        for y in [4, 6] { for (x, z) in [(3, 4), (4, 4)] { s.add(x, y, z, rgb(0x4A4268)) } }
        s.draw(&canvas)
        let (bx, by) = s.point(4, 4, 9)
        let swing = 2.2 * sin(phase)
        canvas.line(bx, by - 2, bx + swing, by + 1, width: 1, rgb(0x6A5A3A))
        canvas.ball(bx + swing, by + 2.4, 2.4, rgb(0xF0C848), gloss: 0.5)
        canvas.outline(rgb(0x2A2244))
        for i in 0..<4 {
            let age = (t + Double(i) / 4).truncatingRemainder(dividingBy: 1)
            canvas.ball(10 + Double(i) * 15 + 3 * sin(phase + Double(i)), 52 - age * 40, 1.6, rgb(0xB89AF0).mixed(with: .white, 0.3 * (1 - age)), gloss: 0.3)
        }
    }

    /// Moor of Icirrus: a snowy marsh of black water pools and bare stumps under falling snow.
    static func moorOfIcirrus(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            h(x, z, 261) > 0.55 ? water(x, z, phase, rgb(0x34504C)) : rgb(0xF2F6FC).mixed(with: rgb(0xD8E2F0), h(x, z, 262))
        }, side: rgb(0x8A9AB0))
        for (x, z, hgt) in [(1, 1, 3), (6, 2, 2), (2, 6, 2)] where h(x, z, 261) <= 0.55 {
            for y in 1...hgt { s.add(x, y, z, rgb(0x5A4A3E)) }
            s.add(x - 1 < 0 ? x + 1 : x - 1, hgt, z, rgb(0x5A4A3E))
        }
        s.add(4, 1, 4, rgb(0xF2F6FC)); s.add(5, 1, 5, rgb(0xF2F6FC))
        s.draw(&canvas)
        canvas.outline(rgb(0x1E2E3E))
        for i in 0..<14 {
            let age = (t * 2 + h(i, 0, 263)).truncatingRemainder(dividingBy: 1)
            canvas.ball(h(i, 1, 263) * 62 + 2 * sin(phase + Double(i)), age * 60, 0.9, rgb(0xFFFFFF), gloss: 0)
        }
    }

    /// Dragonspiral Tower: a grey stepped tower with a stair along its flank; white flame and blue lightning at its crown.
    static func dragonspiralTower(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 46
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x8E9AA0).mixed(with: rgb(0x78868C), h(x, z, 264)) }, side: rgb(0x586268))
        s.box(1...6, 1...1, 1...6, rgb(0xA8B0B8))
        s.box(2...5, 2...3, 2...5, rgb(0x98A2AA))
        s.box(3...4, 4...6, 3...4, rgb(0x8892A0))
        for (i, (x, z)) in [(1, 5), (2, 6), (3, 6), (5, 6), (6, 5)].enumerated() { s.add(x, 2 + i / 2, z, rgb(0xC4CAD2)) }
        s.draw(&canvas)
        let (tx, ty) = s.point(4, 4, 7)
        canvas.flame(baseX: tx - 4, baseY: ty, height: 6 + 2 * sin(phase * 3), width: 2, lean: 0.1 * sin(phase * 2),
                     outer: rgb(0xFF6A2A), middle: rgb(0xFFB04A), core: rgb(0xFFF0C0))
        if sin(phase * 4) > -0.4 {
            canvas.path([(tx + 3, ty - 7), (tx + 5, ty - 4), (tx + 3, ty - 3), (tx + 5, ty)], width: 1, rgb(0xFFF080))
        }
        canvas.outline(rgb(0x1E2428))
    }

    /// Giant Chasm: a snowy crater rim stepping down to a blue ice floor, ice spires at its middle.
    static func giantChasm(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        func ring(_ x: Int, _ z: Int) -> Int { Int(max(abs(Double(x) - 3.5), abs(Double(z) - 3.5))) }
        s.ground({ x, z in 1 + min(2, ring(x, z)) }, top: { x, z, y in
            y == 0 ? rgb(0x7AB8E8).mixed(with: rgb(0xA8D8F8), h(x, z, 265)) : (y == 1 ? rgb(0xBCDCF0) : rgb(0xF4F8FF))
        }, side: rgb(0x6A7C96))
        for (x, z, hgt) in [(3, 3, 4), (4, 4, 3), (4, 3, 2)] { for y in 1...hgt { s.add(x, y, z, rgb(0xD8F2FF), left: rgb(0xA8D8F2), right: rgb(0x78A8D0)) } }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E3050))
        let (cx, cy) = s.point(3.5, 3.5, 5)
        canvas.sparkle(cx, cy - 2, 1 + 2 * max(0, sin(phase * 2)), rgb(0xFFFFFF))
        for i in 0..<10 {
            let age = (t * 2 + h(i, 0, 266)).truncatingRemainder(dividingBy: 1)
            canvas.ball(h(i, 1, 266) * 62 + 2 * sin(phase + Double(i)), age * 60, 0.9, rgb(0xFFFFFF), gloss: 0)
        }
    }

    /// Mistralton Cave: brown rock ledges and a ladder, a shaft of daylight from the ceiling and a wind fan turning.
    static func mistraltonCave(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ x, z in 1 + (x > 4 ? 1 : 0) + (x > 5 && z < 4 ? 1 : 0) }, top: { x, z, _ in rgb(0x9A7C60).mixed(with: rgb(0x7E624A), h(x, z, 267)) },
                 side: rgb(0x5E4834))
        for y in 1...3 { s.add(4, y, 6, rgb(0xB88A55)) }
        for y in [1, 2, 3] { s.add(3, y, 6, rgb(0xB88A55)) }
        s.box(1...2, 1...2, 1...1, rgb(0x6A5440))
        s.draw(&canvas)
        let (fx, fy) = s.point(6.5, 2, 4)
        let a = phase * 3
        for k in 0..<4 {
            canvas.line(fx, fy, fx + cos(a + Double(k) * 1.571) * 5, fy + sin(a + Double(k) * 1.571) * 2.2, width: 1.2, rgb(0xE8ECF0))
        }
        canvas.ball(fx, fy, 1.2, rgb(0x6A7280), gloss: 0.3)
        canvas.outline(rgb(0x2A1E14))
        let (lx, ly) = s.point(2.5, 3.5, 1)
        canvas.ellipse(lx, ly, 6, 2.6, rgb(0xFFF0B8), flat: true)
        for k in 0..<4 {
            let age = (t + Double(k) / 4).truncatingRemainder(dividingBy: 1)
            canvas.ball(lx - 4 + Double(k) * 2.5, ly - age * 14, 0.8, rgb(0xFFF8D8), gloss: 0)
        }
    }

    /// Victory Road (Unova): a rocky climb over a stream on a plank bridge, the League's gold gate at the top.
    static func victoryRoadUnova(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in (3...4).contains(z) ? 1 : 2 + (x > 4 ? 1 : 0) }, top: { x, z, y in
            (3...4).contains(z) ? water(x, z, phase, rgb(0x4A90D0)) : rgb(0xA88868).mixed(with: rgb(0x8A6C50), h(x, z, 268))
        }, side: rgb(0x6A5238))
        for x in 3...4 { for z in 3...4 { s.add(x, 1, z, x == 3 ? rgb(0xB88A55) : rgb(0xA27440)) } }
        for y in 3...6 { s.add(6, y, 6, rgb(0xE8D8A0)); s.add(6, y, 7, rgb(0xE8D8A0)) }
        s.box(6...6, 7...7, 6...7, rgb(0xF0C848))
        s.draw(&canvas)
        canvas.outline(rgb(0x2A1E10))
        let (gx, gy) = s.point(6.5, 7, 6.5)
        canvas.sparkle(gx, gy - 3, 1 + 2 * max(0, sin(phase * 2)), rgb(0xFFF6B0))
    }

    /// Pinwheel Forest: green woods around a hollow log, a pinwheel spinning on a stick beside it.
    static func pinwheelForest(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x5CB44A).mixed(with: rgb(0x3E9A3A), h(x, z, 269)) }, side: rgb(0x6E4A2A))
        s.box(1...4, 1...2, 5...6, rgb(0x8A5A30))
        for y in 1...2 { s.add(4, y, 5, rgb(0x2A1A10)); s.add(4, y, 6, rgb(0x2A1A10)) }
        for (x, z) in [(1, 1), (6, 1), (6, 5)] {
            for y in 1...3 { s.add(x, y, z, rgb(0x6A4424)) }
            s.box(max(0, x - 1)...min(7, x + 1), 4...4, max(0, z - 1)...min(7, z + 1), rgb(0x2A8A3A))
            s.add(x, 5, z, rgb(0x46A846))
        }
        s.draw(&canvas)
        let (px, py) = s.point(3.5, 2.5, 3)
        canvas.line(px, py + 2, px, py + 8, width: 1, rgb(0x6A4424))
        for k in 0..<4 {
            let a = phase * 3 + Double(k) * 1.571
            canvas.polygon([(px, py + 2), (px + cos(a) * 5, py + 2 + sin(a) * 5), (px + cos(a + 0.7) * 3.5, py + 2 + sin(a + 0.7) * 3.5)],
                           k % 2 == 0 ? rgb(0xFF5A4A) : rgb(0xFFD84A), shade: false)
        }
        canvas.outline(rgb(0x14301A))
    }

    /// Abundant Shrine: a small wooden shrine on a green knoll, a cloud, a spark and a clod of earth circling it.
    static func abundantShrine(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ x, z in 1 + (abs(x - 4) < 3 && abs(z - 4) < 3 ? 1 : 0) + (abs(x - 4) < 2 && abs(z - 4) < 2 ? 1 : 0) }, top: { x, z, _ in
            rgb(0x6CC24A).mixed(with: rgb(0x4FA33A), h(x, z, 270))
        }, side: rgb(0x8A5A30))
        s.box(3...4, 3...3, 3...4, rgb(0xB88A55))
        s.box(3...4, 4...4, 3...4, rgb(0xC83A2A))
        s.box(2...5, 5...5, 2...5, rgb(0x7A2A20))
        s.draw(&canvas)
        canvas.outline(rgb(0x1E3A14))
        let (cx, cy) = s.point(4, 4, 7)
        for (k, color) in [rgb(0xB8C8E0), rgb(0xFFE040), rgb(0xC8783A)].enumerated() {
            let a = phase + Double(k) * 2.094
            let x = cx + cos(a) * 15, y = cy + sin(a) * 5 - 4
            canvas.ball(x, y, 2.4, color, gloss: 0.5)
            if k == 1 { canvas.sparkle(x, y, 1.5, rgb(0xFFFFFF)) }
        }
    }

    /// Liberty Garden: a small island with a striped lighthouse and a cottage, a little orange spirit bobbing above.
    static func libertyGarden(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ x, z in (1...6).contains(x) && (1...6).contains(z) ? 2 : 1 }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x3E8ED8)) : rgb(0x7CC25A).mixed(with: rgb(0x5FA848), h(x, z, 271))
        }, side: rgb(0x8A5A30))
        for y in 2...6 { s.add(1, y, 5, y.isMultiple(of: 2) ? rgb(0xF4F4F4) : rgb(0xD83A3A)) }
        s.add(1, 7, 5, rgb(0xFFE070), glow: true)
        s.box(5...6, 2...3, 1...2, rgb(0xE8DCC0))
        s.box(5...6, 4...4, 1...2, rgb(0xC85A3A))
        s.draw(&canvas)
        canvas.outline(rgb(0x14304A))
        let (vx, vy) = s.point(3.5, 3.5, 4)
        let y = vy - 3 + 2 * sin(phase * 2)
        canvas.ball(vx, y, 2.2, rgb(0xFF9A3A), gloss: 0.4)
        canvas.polygon([(vx - 2.4, y - 1), (vx - 3.6, y - 5), (vx - 0.8, y - 2)], rgb(0xFF9A3A))
        canvas.polygon([(vx + 2.4, y - 1), (vx + 3.6, y - 5), (vx + 0.8, y - 2)], rgb(0xFF9A3A))
    }

    /// Tower of Mastery: a stone shrine on a rocky rise, a Mega Stone cycling through colours on its altar.
    static func towerOfMastery(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 42
        s.ground({ x, z in 1 + (x + z > 8 ? 0 : 1) + (x + z < 5 ? 1 : 0) }, top: { x, z, _ in rgb(0x9A9488).mixed(with: rgb(0x7E786C), h(x, z, 272)) }, side: rgb(0x5E584C))
        s.box(2...5, 3...5, 2...5, rgb(0xC8C0B0))
        s.box(3...4, 3...4, 5...5, rgb(0x3A3630))
        for (x, z) in [(2, 2), (5, 2), (2, 5), (5, 5)] { s.add(x, 6, z, rgb(0xB0A898)) }
        s.add(3, 6, 3, rgb(0xE8E0D0)); s.add(4, 6, 4, rgb(0xE8E0D0))
        s.draw(&canvas)
        canvas.outline(rgb(0x24201A))
        let (sx, sy) = s.point(4, 4, 8)
        let hues = [rgb(0xFF6A8A), rgb(0xFFD84A), rgb(0x5AE0A0), rgb(0x6AA8FF)]
        let k = Int(t * 4) % 4
        canvas.ball(sx, sy - 1 + sin(phase * 2), 2.2, hues[k], gloss: 0.6)
        canvas.sparkle(sx, sy - 1, 1 + 2 * max(0, sin(phase * 2)), rgb(0xFFFFFF))
    }

    /// Glittering Cave: dark rock studded with gold and blue gems that twinkle, a fossil skull in the wall.
    static func glitteringCave(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in 1 + (x == 0 ? 2 : 0) + (z == 0 ? 1 : 0) }, top: { x, z, _ in rgb(0x6A5A50).mixed(with: rgb(0x52443C), h(x, z, 273)) }, side: rgb(0x3E322C))
        let gems = [rgb(0xFFD040), rgb(0x5AB8FF), rgb(0xFF8AB0)]
        for (i, (x, y, z)) in [(2, 1, 2), (5, 1, 3), (3, 1, 5), (6, 1, 6), (1, 1, 4), (0, 3, 2)].enumerated() {
            let on = sin(phase * 2 + Double(i) * 1.7) > 0
            s.add(x, y, z, on ? gems[i % 3] : gems[i % 3].mixed(with: .black, 0.45), glow: on)
        }
        for (x, y, z) in [(0, 2, 5), (0, 3, 5), (0, 2, 6)] { s.add(x, y, z, rgb(0xE8DCC0)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x181210))
        for (i, (x, z)) in [(2.0, 2.0), (5.0, 3.0), (3.0, 5.0), (6.0, 6.0)].enumerated() {
            let (gx, gy) = s.point(x + 0.5, z + 0.5, 2)
            canvas.sparkle(gx, gy, 1 + 2 * max(0, sin(phase * 2 + Double(i) * 1.7)), rgb(0xFFFFFF))
        }
    }

    /// Pokémon Village: three cottages around a pond in a meadow, smoke curling up from a chimney.
    static func pokemonVillage(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, y in
            (3...4).contains(x) && (3...4).contains(z) ? water(x, z, phase, rgb(0x4A98D8)) : rgb(0x7CC25A).mixed(with: rgb(0x5FA848), h(x, z, 274))
        }, side: rgb(0x8A5A30))
        for (x, z) in [(0, 0), (5, 0), (0, 5)] {
            s.box(x...(x + 1), 1...2, z...(z + 1), rgb(0xF0E4C8))
            s.box(x...(x + 1), 3...3, z...(z + 1), rgb(0xB8442E))
            s.add(x, 1, z + 1, rgb(0x6A4424), left: rgb(0x6A4424))
        }
        s.add(5, 4, 1, rgb(0x8A8A92))
        s.draw(&canvas)
        canvas.outline(rgb(0x2A3A1A))
        let (cx, cy) = s.point(5.5, 1.5, 5)
        for i in 0..<4 {
            let age = (t + Double(i) / 4).truncatingRemainder(dividingBy: 1)
            canvas.ball(cx + 5 * age + 1.5 * sin(phase + Double(i)), cy - age * 14, 1.2 + age * 1.6, rgb(0xE8E8F0).mixed(with: rgb(0xB8B8C8), age), gloss: 0)
        }
    }

    /// Frost Cavern: a pale blue ice cave with spires on the floor and icicles hanging, snow flakes drifting down.
    static func frostCavern(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xC8E4F4).mixed(with: rgb(0xA8D0EC), h(x, z, 275)) }, side: rgb(0x7AA4C4))
        for (x, z, hgt) in [(1, 1, 3), (5, 2, 4), (2, 5, 2), (6, 6, 3)] { for y in 1...hgt { s.add(x, y, z, rgb(0xE4F6FF), left: rgb(0xB0DAF2), right: rgb(0x80B0D8)) } }
        for (x, z) in [(3, 1), (6, 4), (1, 3), (4, 6)] { s.add(x, 6, z, rgb(0xE4F6FF)); s.add(x, 5, z, rgb(0xD0ECFA)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E3A5A))
        for (i, (x, z)) in [(5.0, 2.0), (1.0, 1.0)].enumerated() {
            let (gx, gy) = s.point(x + 0.5, z + 0.5, 3.5)
            canvas.sparkle(gx, gy, 1 + 2 * max(0, sin(phase * 2 + Double(i) * 2)), rgb(0xFFFFFF))
        }
        for i in 0..<8 {
            let age = (t + h(i, 0, 276)).truncatingRemainder(dividingBy: 1)
            canvas.ball(h(i, 1, 276) * 62 + 2 * sin(phase + Double(i)), age * 60, 0.9, rgb(0xFFFFFF), gloss: 0)
        }
    }

    /// Terminus Cave: black rock paved with green glowing cells, a Zygarde cube at its centre, cells orbiting it.
    static func terminusCave(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            (x + z).isMultiple(of: 2) ? rgb(0x2A2E34) : rgb(0x3EC86A).mixed(with: rgb(0x2A9A50), 0.5 + 0.5 * sin(phase * 2 + Double(x))).mixed(with: .black, h(x, z, 277) * 0.2)
        }, side: rgb(0x1E2024))
        s.box(3...4, 1...2, 3...4, rgb(0x20262A))
        s.add(3, 2, 4, rgb(0x5AF08A), glow: true); s.add(4, 2, 3, rgb(0x5AF08A), glow: true)
        for (x, z) in [(0, 6), (7, 1)] { for y in 1...3 { s.add(x, y, z, rgb(0x383C44)) } }
        s.draw(&canvas)
        canvas.outline(rgb(0x0A0E0C))
        let (cx, cy) = s.point(4, 4, 4)
        for k in 0..<4 {
            let a = phase + Double(k) * 1.571
            canvas.ball(cx + cos(a) * 13, cy + sin(a) * 4 - 3, 1.8, k.isMultiple(of: 2) ? rgb(0x5AF08A) : rgb(0x1E2A24), gloss: 0.4)
        }
    }

    /// Team Flare Secret HQ: a dark red steel hall with a sealed door under the Flare flame, warning lamps pulsing.
    static func teamFlareSecretHq(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in (x + z).isMultiple(of: 2) ? rgb(0x4A3A44) : rgb(0x3A2C36) }, side: rgb(0x2A1E28))
        s.box(1...6, 1...4, 1...2, rgb(0x7A3038))
        for x in 3...4 { s.add(x, 1, 2, rgb(0x14101A)); s.add(x, 2, 2, rgb(0x14101A)) }
        let on = sin(phase * 2) > 0
        for x in [1, 6] { s.add(x, 5, 1, on ? rgb(0xFF3A2A) : rgb(0x7A1A18), glow: on) }
        s.box(5...6, 1...2, 4...5, rgb(0x5A4650))
        s.draw(&canvas)
        let (fx, fy) = s.point(4, 2.5, 3.8)
        canvas.flame(baseX: fx, baseY: fy + 2, height: 5, width: 2, lean: 0, outer: rgb(0xFF4A2A), middle: rgb(0xFF9A3A), core: rgb(0xFFE070))
        canvas.outline(rgb(0x14080E))
    }

    /// Lumiose City: a night skyline of lit windows around the lattice of Prism Tower, stars above it.
    static func lumioseCity(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 48
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x5A5E70).mixed(with: rgb(0x484C5E), h(x, z, 278)) }, side: rgb(0x34384A))
        for (x, z, hgt) in [(0, 0, 3), (6, 0, 2), (0, 6, 4), (6, 6, 3), (0, 3, 2), (6, 3, 3)] {
            for y in 1...hgt { for dx in 0...1 { for dz in 0...1 where x + dx < 8 && z + dz < 8 {
                let lit = (y + dx + dz) % 2 == 0
                s.add(x + dx, y, z + dz, rgb(0x7A6C90), left: lit ? rgb(0xFFD870) : nil, right: lit ? rgb(0xE8B850) : nil)
            } } }
        }
        for y in 1...8 { for (x, z) in [(3, 3), (4, 3), (3, 4), (4, 4)] { s.add(x, y, z, y.isMultiple(of: 2) ? rgb(0xE8E4F4) : rgb(0xB0AAD0)) } }
        s.add(3, 9, 3, rgb(0x8AD8FF), glow: true)
        s.draw(&canvas)
        canvas.outline(rgb(0x12121E))
        for i in 0..<5 { canvas.sparkle(6 + h(i, 0, 283) * 52, 4 + h(i, 1, 283) * 12, 0.5 + 1.5 * max(0, sin(phase * 2 + Double(i) * 1.9)), rgb(0xFFF6D0)) }
    }

    /// Thrifty Megamart (abandoned site): a derelict flat-roofed shop with a broken sign, a purple wormhole ring open beside it.
    static func thriftyMegamart(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x7E8088).mixed(with: rgb(0x62646E), h(x, z, 284)) }, side: rgb(0x484A54))
        s.box(1...5, 1...3, 1...3, rgb(0xB8B4A8))
        s.box(1...5, 4...4, 1...3, rgb(0x8A8678))
        for x in [2, 4] { s.add(x, 1, 3, rgb(0x2A2C34)); s.add(x, 2, 3, rgb(0x2A2C34)) }
        s.add(1, 4, 1, rgb(0xB8B4A8)); s.add(5, 4, 3, rgb(0xB8B4A8))
        for y in 1...3 { s.add(6, y, 6, rgb(0x6A6E78)) }
        s.add(0, 1, 5, rgb(0x5A9A4A)); s.add(2, 1, 6, rgb(0x5A9A4A))
        s.draw(&canvas)
        canvas.outline(rgb(0x1A1A22))
        let (wx, wy) = s.point(6, 6.5, 4.5)
        let a = phase * 2
        canvas.fill(wx - 9, wy - 9, wx + 9, wy + 9) { x, y in
            let d = ((x - wx) * (x - wx) + (y - wy) * (y - wy) * 1.4).squareRoot()
            guard d > 3, d < 8 else { return nil }
            return (sin(atan2(y - wy, x - wx) * 3 + a) > 0 ? rgb(0xC87AFF) : rgb(0x5A8AFF)).mixed(with: .black, (d - 3) / 12)
        }
    }

    /// Vast Poni Canyon: red and ochre strata either side of a sandy path, a lone palm on the east ledge.
    static func vastPoniCanyon(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        let strata = [rgb(0xC8684A), rgb(0xD88A58), rgb(0xB0503A), rgb(0xE0A468)]
        for x in 0..<8 { for z in 0..<8 {
            let hgt = (3...4).contains(x) ? 1 : (x < 3 ? 3 + (z % 3 == 0 ? 1 : 0) : 2 + (z > 4 ? 1 : 0))
            for y in 0..<hgt { s.add(x, y, z, y == hgt - 1 && (3...4).contains(x) ? rgb(0xF0D494) : strata[(y + x / 3) % 4].mixed(with: .black, h(x, z, 285) * 0.08)) }
        } }
        for y in 3...5 { s.add(6, y, 2, rgb(0x7A5A30)) }
        s.box(5...7, 6...6, 1...3, rgb(0x2FA04A))
        s.add(6, 7, 2, rgb(0x5BC85A))
        s.draw(&canvas)
        canvas.outline(rgb(0x3A1A10))
        for k in 0..<3 { canvas.ellipse(16 + Double(k) * 18 + 4 * sin(phase + Double(k)), 12 + Double(k % 2) * 5, 8, 1.6, rgb(0xFFFFFF), flat: true) }
    }

    /// Ten Carat Hill: warm brown rock with amber crystals glowing in it, a round boulder at its middle.
    static func tenCaratHill(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in 1 + (z == 7 ? 2 : 0) + (x == 7 ? 1 : 0) }, top: { x, z, _ in rgb(0xA8845C).mixed(with: rgb(0x8A6A48), h(x, z, 286)) }, side: rgb(0x624A32))
        for (i, (x, y, z)) in [(1, 1, 2), (6, 1, 5), (2, 1, 6), (5, 1, 1), (7, 2, 3)].enumerated() {
            let on = sin(phase * 2 + Double(i) * 1.3) > -0.2
            s.add(x, y, z, on ? rgb(0xFFB020) : rgb(0xC07A18), glow: on)
            s.add(x, y + 1, z, rgb(0xFFD870), glow: true)
        }
        for (x, z) in [(0, 6), (1, 7)] { for y in 1...3 { s.add(x, y, z, rgb(0x7A5E42)) } }
        s.draw(&canvas)
        let (bx, by) = s.point(3.8, 3.8, 2)
        canvas.ball(bx, by - 2, 4.4, rgb(0xB89C78), gloss: 0.3)
        canvas.ball(bx - 1.2, by - 3.4, 1.4, rgb(0xD8C098), gloss: 0.1)
        canvas.outline(rgb(0x2A1C10))
        for i in 0..<3 { canvas.sparkle(14 + Double(i) * 17, 26 + Double(i % 2) * 8, 0.5 + 1.5 * max(0, sin(phase * 2 + Double(i) * 2)), rgb(0xFFF0B0)) }
    }

    /// Aether Paradise: a white and teal floating platform on the open sea, a glass dome at its centre.
    static func aetherParadise(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        func onPlatform(_ x: Int, _ z: Int) -> Bool {
            let dx = Double(x) - 3.5, dz = Double(z) - 3.5
            return dx * dx + dz * dz < 11
        }
        s.ground({ x, z in onPlatform(x, z) ? 3 : 1 }, top: { x, z, y in
            if y == 0 { return water(x, z, phase, rgb(0x2E90D8)) }
            return y == 1 ? rgb(0x3EC8C0) : (x + z).isMultiple(of: 2) ? rgb(0xF4F8FA) : rgb(0xE0EAF0)
        }, side: rgb(0xD0DCE4))
        s.box(3...4, 3...4, 3...4, rgb(0xBEEAFF))
        s.add(3, 5, 3, rgb(0x8ADAFF), glow: true); s.add(4, 5, 4, rgb(0x8ADAFF), glow: true)
        s.draw(&canvas)
        canvas.outline(rgb(0x14304A))
        let (cx, cy) = s.point(4, 4, 6)
        canvas.sparkle(cx, cy - 1, 1 + 2 * max(0, sin(phase * 2)), rgb(0xFFFFFF))
        for k in 0..<2 { canvas.ellipse(14 + Double(k) * 34 + 4 * sin(phase + Double(k)), 10 + Double(k) * 4, 8, 1.6, rgb(0xFFFFFF), flat: true) }
    }

    /// Altar of the Sunne: a stepped stone altar on a bare peak, a golden sun disc with turning rays above it.
    static func altarOfTheSunne(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 44
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xC8A878).mixed(with: rgb(0xAE8E60), h(x, z, 287)) }, side: rgb(0x7A5E3A))
        s.box(1...6, 1...1, 1...6, rgb(0xD8C098))
        s.box(2...5, 2...2, 2...5, rgb(0xC8AE82))
        s.box(3...4, 3...3, 3...4, rgb(0xE8D4A8))
        s.draw(&canvas)
        canvas.outline(rgb(0x4A2E10))
        let (sx, sy) = s.point(4, 4, 5)
        let y = sy - 9
        for k in 0..<10 {
            let a = phase + Double(k) * 0.628
            canvas.line(sx + cos(a) * 7, y + sin(a) * 7, sx + cos(a) * 11, y + sin(a) * 11, width: 1.2, rgb(0xFFB020))
        }
        canvas.ball(sx, y, 6, rgb(0xFFD040), gloss: 0.4)
        canvas.ball(sx, y, 3, rgb(0xFFF0A0), gloss: 0.1)
    }

    /// Altar of the Moone: a stepped altar of dusk-blue stone on a dark peak, a crescent moon and stars above it.
    static func altarOfTheMoone(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 44
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x5A5E88).mixed(with: rgb(0x484C74), h(x, z, 288)) }, side: rgb(0x2E3050))
        s.box(1...6, 1...1, 1...6, rgb(0x7A80AE))
        s.box(2...5, 2...2, 2...5, rgb(0x6A70A0))
        s.box(3...4, 3...3, 3...4, rgb(0x9AA0CC))
        s.draw(&canvas)
        canvas.outline(rgb(0x0E0E22))
        let (mx, my) = s.point(4, 4, 5)
        let y = my - 9 + sin(phase)
        canvas.fill(mx - 9, y - 9, mx + 9, y + 9) { (x: Double, py: Double) -> EggColor? in
            let ax = x - mx, ay = py - y
            let bx = ax - 3.5, by = ay + 1.5
            let inside = ax * ax + ay * ay < 49
            let cut = bx * bx + by * by < 40
            return inside && !cut ? rgb(0xF4F0C0) : nil
        }
        for i in 0..<5 { canvas.sparkle(6 + h(i, 0, 289) * 52, 4 + h(i, 1, 289) * 14, 0.5 + 1.5 * max(0, sin(phase * 2 + Double(i) * 1.9)), rgb(0xE8ECFF)) }
    }

    /// The four Ruins: four weathered pillars round a shrine stone, each island's guardian colouring the ground and the air.
    private static func ruins(_ s: inout Scene, grass: C, stone: C, accent: C, seed: Int) {
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in grass.mixed(with: grass.mixed(with: .black, 0.15), h(x, z, seed)) }, side: rgb(0x6E4A2A))
        for (x, z) in [(1, 1), (1, 6), (6, 1), (6, 6)] { for y in 1...3 { s.add(x, y, z, stone.mixed(with: .white, y == 3 ? 0.12 : 0)) } }
        s.box(3...4, 1...2, 3...4, stone)
        s.add(3, 3, 3, accent, glow: true); s.add(4, 3, 4, accent, glow: true)
    }

    /// Ruins of Conflict: yellow-lit ruins on dry grass, lightning flickering between the pillars.
    static func ruinsOfConflict(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        ruins(&s, grass: rgb(0xB8C45A), stone: rgb(0x9A9484), accent: rgb(0xFFE040), seed: 290)
        s.draw(&canvas)
        canvas.outline(rgb(0x3A3A14))
        let a = s.point(1.5, 1.5, 3.6), b = s.point(6.5, 1.5, 3.6), c = s.point(4, 4, 3.8)
        if sin(phase * 3) > -0.2 {
            for (p, q) in [(a, c), (b, c)] {
                var points = [p]
                for k in 1..<3 { let u = Double(k) / 3; points.append((p.0 + (q.0 - p.0) * u + (h(k, Int(t * 8), 291) - 0.5) * 6, p.1 + (q.1 - p.1) * u + (h(k, Int(t * 8), 292) - 0.5) * 6)) }
                points.append(q)
                canvas.path(points, width: 1.2, rgb(0xFFF060))
            }
        }
    }

    /// Ruins of Life: pink-lit ruins on pale grass, glittering motes rising from the shrine stone.
    static func ruinsOfLife(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        ruins(&s, grass: rgb(0xB8D8A8), stone: rgb(0xB8A8B8), accent: rgb(0xFF7AC8), seed: 293)
        s.draw(&canvas)
        canvas.outline(rgb(0x3A1E38))
        let (cx, cy) = s.point(4, 4, 4)
        for i in 0..<6 {
            let age = (t + Double(i) / 6).truncatingRemainder(dividingBy: 1)
            canvas.sparkle(cx + 8 * sin(phase + Double(i) * 1.1), cy - 2 - age * 26, 0.6 + 1.6 * (1 - age), rgb(0xFF9AD8).mixed(with: .white, age * 0.5))
        }
    }

    /// Ruins of Abundance: moss-green ruins, vines hanging off the pillars, pollen drifting on the air.
    static func ruinsOfAbundance(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        ruins(&s, grass: rgb(0x4CA844), stone: rgb(0x8A9478), accent: rgb(0x8AE05A), seed: 294)
        for (x, z) in [(1, 1), (6, 6), (1, 6)] { s.add(x, 4, z, rgb(0x2E8A3A)); s.add(x + (x < 4 ? 1 : -1), 3, z, rgb(0x3EA044)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x123A14))
        for i in 0..<7 {
            let age = (t + h(i, 0, 295)).truncatingRemainder(dividingBy: 1)
            canvas.ball(h(i, 1, 295) * 56 + 4 + 3 * sin(phase + Double(i)), 50 - age * 36, 1.1, rgb(0xE8F07A), gloss: 0.1)
        }
    }

    /// Ruins of Hope: the same ruins on a small island in a blue sea, mist and water drops about them.
    static func ruinsOfHope(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        ruins(&s, grass: rgb(0xA8C8D8), stone: rgb(0xA8B4C4), accent: rgb(0x5AC8FF), seed: 296)
        for x in 0..<8 { for z in 0..<8 where !(1...6).contains(x) || !(1...6).contains(z) {
            s.add(x, 0, z, water(x, z, phase, rgb(0x2E78C8)))
        } }
        s.draw(&canvas)
        canvas.outline(rgb(0x14284A))
        for k in 0..<3 { canvas.ellipse(12 + Double(k) * 20 + 3 * sin(phase + Double(k)), 54 + Double(k % 2) * 3, 5, 1, rgb(0xE8F6FF), flat: true) }
        for i in 0..<4 {
            let age = (t * 2 + Double(i) / 4).truncatingRemainder(dividingBy: 1)
            canvas.ball(18 + Double(i) * 9, 40 - age * 16, 1, rgb(0x9AD8FF), gloss: 0.3)
        }
    }
}
