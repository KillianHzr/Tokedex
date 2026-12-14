import Foundation

extension PlaceScenes {
    static let hoennSinnoh: [String: DungeonScene] = [
        "graniteCave": DungeonScene(draw: DungeonSprites.graniteCave, still: 0),
        "route119": DungeonScene(draw: DungeonSprites.route119, still: 0.3),
        "weatherInstitute": DungeonScene(draw: DungeonSprites.weatherInstitute, still: 0.1),
        "mtPyre": DungeonScene(draw: DungeonSprites.mtPyre, still: 0),
        "meteorFalls": DungeonScene(draw: DungeonSprites.meteorFalls, still: 0),
        "shoalCave": DungeonScene(draw: DungeonSprites.shoalCave, still: 0.25),
        "mirageIsland": DungeonScene(draw: DungeonSprites.mirageIsland, still: 0),
        "caveOfOrigin": DungeonScene(draw: DungeonSprites.caveOfOrigin, still: 0),
        "skyPillar": DungeonScene(draw: DungeonSprites.skyPillar, still: 0),
        "desertRuins": DungeonScene(draw: DungeonSprites.desertRuins, still: 0),
        "islandCave": DungeonScene(draw: DungeonSprites.islandCave, still: 0),
        "ancientTomb": DungeonScene(draw: DungeonSprites.ancientTomb, still: 0),
        "southernIsland": DungeonScene(draw: DungeonSprites.southernIsland, still: 0),
        "birthIsland": DungeonScene(draw: DungeonSprites.birthIsland, still: 0),
        "farawayIsland": DungeonScene(draw: DungeonSprites.farawayIsland, still: 0),
        "forina": DungeonScene(draw: DungeonSprites.forina, still: 0),
        "valleyWindworks": DungeonScene(draw: DungeonSprites.valleyWindworks, still: 0),
        "oldChateau": DungeonScene(draw: DungeonSprites.oldChateau, still: 0),
        "waywardCave": DungeonScene(draw: DungeonSprites.waywardCave, still: 0),
        "pastoriaGreatMarsh": DungeonScene(draw: DungeonSprites.pastoriaGreatMarsh, still: 0),
        "ironIsland": DungeonScene(draw: DungeonSprites.ironIsland, still: 0),
        "solaceonRuins": DungeonScene(draw: DungeonSprites.solaceonRuins, still: 0),
        "spearPillar": DungeonScene(draw: DungeonSprites.spearPillar, still: 0),
        "turnbackCave": DungeonScene(draw: DungeonSprites.turnbackCave, still: 0),
        "lakeAcuity": DungeonScene(draw: DungeonSprites.lakeAcuity, still: 0),
        "lakeVerity": DungeonScene(draw: DungeonSprites.lakeVerity, still: 0),
        "lakeValor": DungeonScene(draw: DungeonSprites.lakeValor, still: 0),
        "starkMountain": DungeonScene(draw: DungeonSprites.starkMountain, still: 0),
        "snowpointTemple": DungeonScene(draw: DungeonSprites.snowpointTemple, still: 0),
        "fullmoonIsland": DungeonScene(draw: DungeonSprites.fullmoonIsland, still: 0),
        "newmoonIsland": DungeonScene(draw: DungeonSprites.newmoonIsland, still: 0),
        "flowerParadise": DungeonScene(draw: DungeonSprites.flowerParadise, still: 0),
    ]
}

extension DungeonSprites {
    /// Granite Cave: a dark grey cave of stepped rock, a pale Flash light drifting through it.
    static func graniteCave(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in 1 + Int(h(x, z, 151) * 3) + (x + z > 9 ? 1 : 0) }, top: { x, z, _ in
            rgb(0x8A8E9A).mixed(with: rgb(0x6A6E7C), h(x, z, 153))
        }, side: rgb(0x555966))
        for (x, z) in [(1, 6), (6, 2)] { for y in 4...6 { s.add(x, y, z, rgb(0x70747F)) } }
        s.add(3, 5, 3, rgb(0x9CD8F4), glow: true)
        s.draw(&canvas)
        canvas.outline(rgb(0x1A1C26))
        let (fx, fy) = s.point(4, 4, 6)
        let x = fx + 9 * sin(phase), y = fy - 4 + 3 * sin(phase * 2)
        canvas.ball(x, y, 2.4, rgb(0xFFF6B8), gloss: 0.5)
        for k in 0..<4 { EggDesigns.light(&canvas, x + cos(phase * 3 + Double(k) * 1.6) * 5, y + sin(phase * 3 + Double(k) * 1.6) * 5, rgb(0xFFF6B8), behind: false) }
    }

    /// Route 119: a muddy river under a plank bridge in a rainforest, the rain pouring.
    static func route119(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 36
        s.ground({ _, z in (3...4).contains(z) ? 1 : 2 }, top: { x, z, y in
            (3...4).contains(z) ? water(x, z, phase, rgb(0x6A8A52)) : rgb(0x3FA044).mixed(with: rgb(0x2E8A3A), h(x, z, 155))
        }, side: rgb(0x6A4A2C))
        for x in 2...5 { for z in 3...4 { s.add(x, 1, z, x.isMultiple(of: 2) ? rgb(0xB88A55) : rgb(0xA27440)) } }
        for (x, z) in [(0, 0), (6, 1), (1, 6), (7, 7)] {
            for y in 2...3 { s.add(x, y, z, rgb(0x5A3A20)) }
            s.box(max(0, x - 1)...min(7, x + 1), 4...4, max(0, z - 1)...min(7, z + 1), rgb(0x1E7A34))
            s.add(x, 5, z, rgb(0x3EA044))
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x10301A))
        for i in 0..<14 {
            let age = (t * 3 + h(i, 1, 157)).truncatingRemainder(dividingBy: 1)
            canvas.line(6 + h(i, 0, 157) * 52, age * 60, 5 + h(i, 0, 157) * 52, age * 60 + 4, width: 1, rgb(0xB8D8F8))
        }
    }

    /// Weather Institute: a white lab under a spinning radar dish, a small cloud above it dropping rain.
    static func weatherInstitute(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xA8B4C4).mixed(with: rgb(0x94A0B2), h(x, z, 159)) }, side: rgb(0x6E7A8C))
        for x in 1...5 { for y in 1...3 { for z in 1...4 {
            s.add(x, y, z, rgb(0xEEF0F4), left: z == 4 && y == 2 && x != 3 ? rgb(0x4F86C8) : nil)
        } } }
        s.box(1...5, 4...4, 1...4, rgb(0x5A7AB0))
        s.add(3, 5, 2, rgb(0xC8CED8))
        s.draw(&canvas)
        let (dx, dy) = s.point(3.5, 2.5, 6)
        let spin = cos(phase)
        canvas.ellipse(dx, dy - 2, 5 * abs(spin) + 1, 2.4, rgb(0xE8ECF2), gloss: 0.3)
        canvas.line(dx, dy, dx, dy - 2, width: 1, rgb(0x6E7A8C))
        canvas.outline(rgb(0x1E2634))
        let (cx, cy) = (46.0 + 2 * sin(phase), 12.0)
        for (ox, r) in [(-4.0, 3.4), (0.0, 4.4), (4.5, 3.2)] { canvas.ball(cx + ox, cy, r, rgb(0xC4CCD8), gloss: 0.2) }
        for i in 0..<4 {
            let age = (t * 2 + Double(i) / 4).truncatingRemainder(dividingBy: 1)
            canvas.line(cx - 4 + Double(i) * 3, cy + 5 + age * 18, cx - 4 + Double(i) * 3, cy + 8 + age * 18, width: 1, rgb(0x7AB8F0))
        }
    }

    /// Mt. Pyre: a grey tower of graveyard steps, gravestones in rows, purple wisps drifting up between them.
    static func mtPyre(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 42
        s.ground({ x, z in 1 + (x + z) / 4 }, top: { x, z, _ in rgb(0x8E8CA0).mixed(with: rgb(0x726F86), h(x, z, 161)) }, side: rgb(0x58566A))
        for (x, z) in [(1, 1), (3, 0), (5, 1), (0, 3), (2, 3), (4, 3), (1, 5), (3, 5), (6, 5)] {
            let base = 1 + (x + z) / 4
            s.add(x, base, z, rgb(0xC8C6D6)); s.add(x, base + 1, z, rgb(0xD8D6E4))
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x1C1A2E))
        for i in 0..<5 {
            let age = (t + Double(i) / 5).truncatingRemainder(dividingBy: 1)
            let x = 10 + h(i, 0, 163) * 44 + 3 * sin(phase + Double(i)), y = 44 - age * 36
            canvas.ball(x, y, 1.8 * (1 - age * 0.5), rgb(0xB48CFF), gloss: 0.5)
            EggDesigns.light(&canvas, x, y - 2.5, rgb(0xE0CCFF), behind: false)
        }
    }

    /// Meteor Falls: a cave wall under a waterfall, a glowing blue meteorite lying in the pool, a star glinting on it.
    static func meteorFalls(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in x <= 2 ? 6 - x : (z >= 5 && x <= 5 ? 2 : 1) }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x4A7CD8)) : rgb(0x8A7C98).mixed(with: rgb(0x6A5E7A), h(x, z, 165))
        }, side: rgb(0x5E5470))
        for y in 1...5 {
            s.add(3, y, 2, rgb(0x8A7C98), left: rgb(0x8AD0F8).mixed(with: .white, max(0, sin(Double(y) * 1.4 - phase * 3)) * 0.5))
        }
        s.draw(&canvas)
        let (mx, my) = s.point(4.5, 5.5, 1)
        canvas.ball(mx, my - 2, 4.4, rgb(0x6A5AB0), gloss: 0.4)
        canvas.ball(mx - 1, my - 3, 1.8, rgb(0x9CD8F4), gloss: 0.6)
        canvas.outline(rgb(0x1E1A2E))
        canvas.sparkle(mx + 2, my - 6, 1 + 2 * max(0, sin(phase * 2)), rgb(0xE8F6FF))
    }

    /// Shoal Cave: a sandy cave opening on the sea, the tide climbing and falling over its floor, shells left on the sand.
    static func shoalCave(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        let tide = 3.5 + 2.5 * sin(phase)
        var s = Scene()
        s.base = 38
        s.ground({ x, z in z >= 5 ? 3 + Int(h(x, z, 167) * 2) : 1 + (x < 3 ? 1 : 0) }, top: { x, z, y in
            Double(z) + Double(x) * 0.3 < tide ? water(x, z, phase, rgb(0x4A9AE0)) : rgb(0xE4D2A0).mixed(with: rgb(0xCDB880), h(x, z, 169))
        }, side: rgb(0x8A7A58))
        for (x, z) in [(2, 1), (5, 2), (1, 3)] { s.add(x, 2, z, rgb(0xF2C8D0)) }
        s.box(0...7, 4...4, 7...7, rgb(0x6E624A))
        s.draw(&canvas)
        canvas.outline(rgb(0x2A2418))
    }

    /// Mirage Island: a small palm island over the sea that shimmers in and out of the haze.
    static func mirageIsland(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in (2...5).contains(x) && (2...5).contains(z) ? 2 : 1 }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x3EA8E0)) : rgb(0xF0DCA0).mixed(with: rgb(0xDCC680), h(x, z, 171))
        }, side: rgb(0x8A6A3A))
        for y in 2...5 { s.add(3, y, 3, rgb(0x8A5A30)) }
        s.box(2...4, 6...6, 2...4, rgb(0x2FA04A))
        s.box(3...3, 7...7, 3...3, rgb(0x5BC85A))
        s.draw(&canvas)
        canvas.outline(rgb(0x14304A))
        for i in 0..<2 {
            let k = Double(i)
            let a = 0.5 + 0.5 * sin(phase * 2 + k * 3)
            canvas.ellipse(32 + 8 * sin(phase + k), 46 + k * 7, 8 + a * 8, 0.7, rgb(0xFFFFFF).mixed(with: rgb(0xBFE8FF), 0.5), flat: true)
        }
        canvas.sparkle(44, 16 - 2 * sin(phase), 1 + 2 * max(0, sin(phase * 2)), rgb(0xFFF6D0))
    }

    /// Cave of Origin: a wide cave of blue-grey stone, a red orb and a blue orb pulsing on two altars.
    static func caveOfOrigin(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in 1 + (x == 0 || z == 7 ? 2 : 0) }, top: { x, z, _ in rgb(0x7A8AA6).mixed(with: rgb(0x5E6E8A), h(x, z, 173)) }, side: rgb(0x46546E))
        for (x, z) in [(2, 5), (5, 2)] { s.box(x...x, 1...2, z...z, rgb(0xB8C4D8)) }
        for y in 2...4 { s.add(0, y, 4, rgb(0x6A7A96)); s.add(4, y, 7, rgb(0x6A7A96)) }
        s.draw(&canvas)
        let (rx, ry) = s.point(2.5, 5.5, 3)
        let (bx, by) = s.point(5.5, 2.5, 3)
        let pulse = 0.5 + 0.5 * sin(phase)
        canvas.ball(rx, ry - 2, 3 + pulse, rgb(0xE83A2A), gloss: 0.6)
        canvas.ball(bx, by - 2, 3 + 1 - pulse, rgb(0x3A6AE8), gloss: 0.6)
        canvas.outline(rgb(0x181E2E))
        EggDesigns.light(&canvas, rx, ry - 6, rgb(0xFF9A8A), behind: false)
        EggDesigns.light(&canvas, bx, by - 6, rgb(0x9AB4FF), behind: false)
    }

    /// Sky Pillar: a ruined stone tower above the clouds, a green serpent coiled up around it.
    static func skyPillar(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 44
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xD4DAE4).mixed(with: rgb(0xBCC4D2), h(x, z, 175)) }, side: rgb(0x8E98AC))
        for y in 1...9 { for x in 3...4 { for z in 3...4 {
            if y >= 8 && x == 4 && z == 3 { continue }
            s.add(x, y, z, rgb(0xB8B2A0).mixed(with: rgb(0x9A9484), h(x + y, z, 177)))
        } } }
        s.box(2...5, 1...1, 2...5, rgb(0xA8A290))
        s.draw(&canvas)
        let green = rgb(0x2EB86A), band = rgb(0xF4D84A)
        for k in 0..<14 {
            let u = Double(k) / 13
            let a = u * 3 * Double.pi + phase
            let x = 32 + 9 * sin(a), y = 52 - u * 40
            canvas.ball(x, y, 2.6, cos(a) > 0 ? green : green.mixed(with: .black, 0.3), gloss: 0.4)
            if k % 3 == 0 { canvas.ball(x, y, 1.2, band, gloss: 0.2) }
        }
        canvas.ball(32 + 9 * sin(3 * Double.pi + phase) + 1, 12, 3.4, green, gloss: 0.4)
        canvas.outline(rgb(0x14301E))
        for k in 0..<3 {
            let drift = (t + Double(k) / 3).truncatingRemainder(dividingBy: 1)
            canvas.ellipse(drift * 80 - 8, 22 + Double(k) * 14, 9, 2.2, rgb(0xFFFFFF).mixed(with: rgb(0xDCE8F8), 0.3), flat: true)
        }
    }

    /// Desert Ruins: a sand-blown ruin, a rock slab dotted with glowing braille at its doorway, sand streaming past.
    static func desertRuins(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in 1 + (x == 0 ? 1 : 0) }, top: { x, z, _ in rgb(0xE8C47A).mixed(with: rgb(0xD0A85A), h(x, z, 179)) }, side: rgb(0x9A7A44))
        s.box(2...5, 1...3, 2...4, rgb(0xB89A6A))
        s.box(3...4, 1...2, 4...4, rgb(0x8A7048))
        for x in [2, 5] { s.add(x, 4, 4, rgb(0xC8AA78)) }
        s.add(1, 1, 5, rgb(0xB89A6A)); s.add(6, 1, 1, rgb(0xB89A6A))
        s.draw(&canvas)
        let (bx, by) = s.point(4, 5, 1.8)
        for (i, dx) in [-2.5, 0.0, 2.5].enumerated() {
            EggDesigns.light(&canvas, bx + dx, by + (i == 1 ? 1.5 : -1), rgb(0xFFE070).mixed(with: .white, 0.4 * max(0, sin(phase * 2 + Double(i)))), behind: false)
        }
        canvas.outline(rgb(0x3A2A12))
        for i in 0..<8 {
            let age = (t * 2 + h(i, 1, 181)).truncatingRemainder(dividingBy: 1)
            canvas.line(age * 70 - 6, 8 + h(i, 0, 181) * 48, age * 70 - 1, 8 + h(i, 0, 181) * 48 + 1, width: 1, rgb(0xF2DCA0))
        }
    }

    /// Island Cave: an ice cave, a slab dotted with braille at its end, ice crystals glinting and cold mist on the floor.
    static func islandCave(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in 1 + (x + z > 10 ? 1 : 0) }, top: { x, z, _ in rgb(0xC8E4F4).mixed(with: rgb(0xA4CCE4), h(x, z, 183)) }, side: rgb(0x6E96B4))
        s.box(2...5, 1...3, 1...2, rgb(0x9CC0DC))
        for (x, z, hgt) in [(1, 5, 3), (6, 4, 2), (5, 6, 4), (0, 2, 2)] { for y in 1...hgt { s.add(x, y, z, rgb(0xE4F6FF), left: rgb(0xB4DCF4), right: rgb(0x8AB4D8)) } }
        s.draw(&canvas)
        let (bx, by) = s.point(3.5, 3, 2)
        for (i, dx) in [-2.5, 0.0, 2.5].enumerated() {
            EggDesigns.light(&canvas, bx + dx, by + (i == 1 ? 1.5 : -1), rgb(0xFFFFFF), behind: false)
        }
        canvas.outline(rgb(0x1E3A52))
        for (i, (x, z)) in [(1.0, 5.0), (5.0, 6.0), (6.0, 4.0)].enumerated() {
            let (sx, sy) = s.point(x + 0.5, z + 0.5, 4.5)
            canvas.sparkle(sx, sy, 1 + 2 * max(0, sin(phase * 2 + Double(i) * 2)), rgb(0xFFFFFF))
        }
        for k in 0..<3 {
            canvas.ellipse(20 + Double(k) * 14 + 4 * sin(phase + Double(k)), 52, 9, 1.6, rgb(0xE8F6FF), flat: true)
        }
    }

    /// Ancient Tomb: a sealed tomb of grey steel-blue blocks sunk in the sand, a braille door lit above its entrance.
    static func ancientTomb(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xD8BC84).mixed(with: rgb(0xC0A26A), h(x, z, 185)) }, side: rgb(0x8A7248))
        let steel = rgb(0x8C98AC)
        s.box(1...5, 1...3, 1...4, steel)
        s.box(2...4, 4...4, 2...3, steel.mixed(with: .white, 0.15))
        for y in 1...2 { s.add(3, y, 5, rgb(0x2A3040)) }
        for x in [1, 5] { s.add(x, 1, 5, steel.mixed(with: .white, 0.2)); s.add(x, 2, 5, steel.mixed(with: .white, 0.2)) }
        s.draw(&canvas)
        let (bx, by) = s.point(3.5, 5, 3.2)
        for (i, dx) in [-2.5, 0.0, 2.5].enumerated() {
            EggDesigns.light(&canvas, bx + dx, by + (i == 1 ? 1.5 : -1), rgb(0xFFE070).mixed(with: .white, 0.4 * max(0, sin(phase * 2 + Double(i)))), behind: false)
        }
        canvas.outline(rgb(0x1E2434))
    }

    /// Southern Island: a wooded island closed in by trees around a clearing, one huge tree in the middle, a red and a blue light circling it.
    static func southernIsland(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in (1...6).contains(x) && (1...6).contains(z) ? 2 : 1 }, top: { x, z, y in
            if y == 0 { return water(x, z, phase, rgb(0x3EA0E0)) }
            if (2...5).contains(x) && (2...5).contains(z) { return rgb(0xCDEA8A).mixed(with: rgb(0xB4DC74), h(x, z, 187)) }
            return rgb(0x5FA848).mixed(with: rgb(0x4A9040), h(x, z, 188))
        }, side: rgb(0x8A5A30))
        for x in 1...6 { for z in 1...6 where x == 1 || z == 1 || x == 6 || z == 6 {
            let back = x + z < 8
            let top = back ? 4 : 3
            if !back { s.add(x, 2, z, rgb(0x2F8A3A)) }
            for y in (back ? 2 : 3)...top { s.add(x, y, z, y == top ? rgb(0x3B9E44).mixed(with: rgb(0x2F8A3A), h(x, z, 190)) : rgb(0x23703A)) }
        } }
        for y in 2...5 { s.add(3, y, 3, rgb(0x7A4A24)); s.add(4, y, 3, rgb(0x6A4020)) }
        s.box(2...5, 6...6, 2...4, rgb(0x2F8A3A))
        s.box(3...4, 7...7, 2...4, rgb(0x3B9E44))
        s.box(3...3, 8...8, 3...3, rgb(0x5BC85A))
        s.draw(&canvas)
        canvas.outline(rgb(0x14304A))
        let (cx, cy) = s.point(4, 4, 4)
        for (k, color) in [rgb(0xFF4A5A), rgb(0x4A8AFF)].enumerated() {
            let a = phase * 1.5 + Double(k) * Double.pi
            let x = cx + cos(a) * 14, y = cy + sin(a) * 4
            canvas.ball(x, y, 2.2, color, gloss: 0.6)
            EggDesigns.light(&canvas, x - cos(a) * 3, y - sin(a), color.mixed(with: .white, 0.5), behind: true)
        }
    }

    /// Birth Island: a dark rock islet alone in the sea, a big upright triangle of pale stone on it, its three corners lighting in turn.
    static func birthIsland(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in
            if [(7, 7), (0, 7), (7, 0), (0, 0)].contains(where: { $0 == (x, z) }) { return 1 }
            return (2...5).contains(x) && (2...5).contains(z) ? 4 : (1...6).contains(x) && (1...6).contains(z) ? 3 : 2
        }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x3E8ED8)) : rgb(0x4E4A52).mixed(with: rgb(0x34303A), h(x, z, 189))
        }, side: rgb(0x2E2A34))
        s.draw(&canvas)
        let apex = (32.0, 6.0), left = (14.0, 40.0), right = (50.0, 40.0)
        canvas.polygon([apex, right, left], rgb(0xDCE0EC), shade: false)
        canvas.polygon([(32, 17), (42, 35), (22, 35)], rgb(0x2C2C40), shade: false)
        let lit = Int(t * 3) % 3
        for (k, p) in [apex, right, left].enumerated() {
            canvas.ball(p.0, p.1 + (k == 0 ? 4 : -3), 2.6, k == lit ? rgb(0xFF9A4A) : rgb(0xA8AEC0), gloss: 0.4)
        }
        canvas.outline(rgb(0x14142A))
        let on = [apex, right, left][lit]
        canvas.sparkle(on.0, on.1 + (lit == 0 ? 4 : -3), 1 + 2 * max(0, sin(phase * 2)), rgb(0xFFC27A))
    }

    /// Faraway Island: a thick green jungle islet, a small pink creature bobbing between the leaves.
    static func farawayIsland(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in (1...6).contains(x) && (1...6).contains(z) ? 2 : 1 }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x3EB0D8)) : rgb(0x4CB84A).mixed(with: rgb(0x2E8A3A), h(x, z, 191))
        }, side: rgb(0x7A5A30))
        for (x, z, hgt) in [(2, 2, 4), (5, 2, 5), (2, 5, 5), (5, 5, 4), (4, 4, 3)] {
            for y in 2...hgt { s.add(x, y, z, rgb(0x6A4A24)) }
            s.box(x - 1...x + 1, (hgt + 1)...(hgt + 1), z - 1...z + 1, rgb(0x2E9A3E))
            s.add(x, hgt + 2, z, rgb(0x5BC85A))
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x123A1E))
        let (mx, my) = s.point(3.5, 3.5, 3)
        let x = mx + 5 * sin(phase), y = my - 4 + 3 * sin(phase * 2)
        canvas.ball(x, y, 2.6, rgb(0xFFB4D2), gloss: 0.4)
        canvas.path([(x - 2.5, y + 1), (x - 5, y + 3), (x - 4, y + 6)], width: 1, rgb(0xFFB4D2))
        canvas.sparkle(x + 4, y - 3, 1 + 2 * max(0, sin(phase * 2)), rgb(0xFFE8F4))
    }

    /// Forina: a seaside islet under a night sky, a stone tower topped with a star, a comet streaking over it.
    static func forina(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ x, z in (1...6).contains(x) && (1...6).contains(z) ? 2 : 1 }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x2A4A9A)) : rgb(0x6AA860).mixed(with: rgb(0x4E8A4A), h(x, z, 193))
        }, side: rgb(0x5A4A38))
        for y in 2...6 { for x in 3...4 { for z in 3...4 { s.add(x, y, z, rgb(0xC8BEA4).mixed(with: rgb(0xA89E84), h(x + y, z, 195))) } } }
        s.box(2...5, 7...7, 2...5, rgb(0x8A6A9A))
        s.draw(&canvas)
        let (sx, sy) = s.point(4, 4, 8)
        canvas.sparkle(sx, sy - 2, 2 + 2 * max(0, sin(phase * 2)), rgb(0xFFE070))
        canvas.outline(rgb(0x12183A))
        let age = t.truncatingRemainder(dividingBy: 1)
        let cx = 62 - age * 60, cy = 4 + age * 18
        for k in 0..<8 { canvas.ball(cx + Double(k) * 2.4, cy - Double(k) * 0.9, 2 - Double(k) * 0.22, rgb(0xFFF6C8).mixed(with: rgb(0x8AB4FF), Double(k) / 8), gloss: 0.3) }
        for i in 0..<5 { EggDesigns.light(&canvas, 6 + h(i, 0, 197) * 52, 4 + h(i, 1, 197) * 18, .white, behind: true) }
    }

    /// Valley Windworks: three white wind turbines turning on a green hill above a small power station.
    static func valleyWindworks(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ x, z in 1 + (x >= 5 ? 1 : 0) + (x >= 6 ? 1 : 0) }, top: { x, z, _ in rgb(0x7CC25A).mixed(with: rgb(0x5FA848), h(x, z, 199)) }, side: rgb(0x8A5A30))
        s.box(1...3, 1...2, 4...5, rgb(0xDADEE4))
        s.box(1...3, 3...3, 4...5, rgb(0x6A7A9A))
        for (x, z, hgt) in [(5, 1, 7), (6, 4, 8), (4, 6, 6)] { for y in 3...hgt { s.add(x, y, z, rgb(0xF2F4F8)) } }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E3A14))
        for (k, (x, z, hgt)) in [(5.5, 1.5, 8.0), (6.5, 4.5, 9.0), (4.5, 6.5, 7.0)].enumerated() {
            let (hx, hy) = s.point(x, z, hgt)
            for blade in 0..<3 {
                let a = phase * 2 + Double(blade) * 2 * Double.pi / 3 + Double(k)
                canvas.line(hx, hy, hx + cos(a) * 6.5, hy + sin(a) * 6.5, width: 1.2, rgb(0xFFFFFF))
            }
            canvas.ball(hx, hy, 1.4, rgb(0xC8CED8), gloss: 0.3)
        }
    }

    /// Old Chateau: a dark mansion of crooked roofs, one window flickering, a pale ghost light slipping past it.
    static func oldChateau(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x4A5A44).mixed(with: rgb(0x364434), h(x, z, 201)) }, side: rgb(0x2E2A26))
        let wall = rgb(0x6E5A52)
        for x in 1...5 { for y in 1...4 { for z in 1...4 {
            let flick = sin(phase * 5) > -0.2
            let lit = z == 4 && y == 2 && x == 3 && flick
            s.add(x, y, z, wall, left: z == 4 && y == 2 && (x == 2 || x == 4 || x == 3) ? (lit ? rgb(0xFFD84A) : rgb(0x1E1A22)) : nil)
        } } }
        s.box(1...5, 5...5, 1...4, rgb(0x3A2E48))
        s.box(2...4, 6...6, 2...3, rgb(0x3A2E48))
        s.add(3, 7, 2, rgb(0x2E2438))
        s.box(6...6, 1...5, 5...5, rgb(0x5A4A44))
        s.draw(&canvas)
        canvas.outline(rgb(0x120E18))
        let (gx, gy) = s.point(5.5, 5, 4)
        let x = gx + 8 * sin(phase), y = gy - 3 * sin(phase * 2)
        canvas.ellipse(x, y, 2.4, 3, rgb(0xE8E4F8), gloss: 0.2)
        canvas.polygon([(x - 2.4, y + 2), (x - 1.2, y + 4.5), (x, y + 2.6), (x + 1.2, y + 4.5), (x + 2.4, y + 2)], rgb(0xE8E4F8))
        EggDesigns.light(&canvas, x - 0.8, y - 0.6, .black, behind: false)
        EggDesigns.light(&canvas, x + 0.8, y - 0.6, .black, behind: false)
    }

    /// Wayward Cave: a brown cave front with a narrow dark gap, a faint light inside, dust falling off the rock above.
    static func waywardCave(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x9A8A6A).mixed(with: rgb(0x7E6E52), h(x, z, 203)) }, side: rgb(0x5E5038))
        for x in 0...6 { for y in 1...5 { for z in 2...5 {
            if y == 5 && (x < 2 || x > 4) { continue }
            let gap = z == 5 && (3...4).contains(x) && y <= 3
            s.add(x, y, z, rgb(0x86766A).mixed(with: rgb(0x6A5C52), h(x + y, z, 205)),
                  left: gap ? (y == 3 ? rgb(0x2A2018) : rgb(0xFFE8A0).mixed(with: rgb(0x2A2018), 0.35 + 0.2 * sin(phase * 2 + Double(y)))) : nil)
        } } }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E160E))
        let (dx, dy) = s.point(3.5, 5, 6)
        for i in 0..<3 {
            let age = (t + Double(i) / 3).truncatingRemainder(dividingBy: 1)
            canvas.ball(dx + Double(i) * 3 - 3, dy - 4 + age * 18, 0.9, rgb(0xC8B898), gloss: 0.1)
        }
    }

    /// Pastoria Great Marsh: a green swamp, a plank walk winding through murky water and reeds, bubbles rising.
    static func pastoriaGreatMarsh(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 36
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            (x == z || x == z + 1) ? (x.isMultiple(of: 2) ? rgb(0xB88A55) : rgb(0xA27440)) : water(x, z, phase, rgb(0x6E8A3E).mixed(with: rgb(0x4E6A2E), h(x, z, 207)))
        }, side: rgb(0x4A4A2A))
        for (x, z) in [(1, 4), (5, 1), (6, 5), (3, 6), (0, 2)] { for y in 1...3 { s.add(x, y, z, rgb(0x7AA24A).mixed(with: rgb(0x5E8A38), h(x, y, 209))) } }
        for (x, z) in [(1, 4), (6, 5)] { s.add(x, 4, z, rgb(0x8A4A2A)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x1A2A12))
        for i in 0..<4 {
            let age = (t + Double(i) / 4).truncatingRemainder(dividingBy: 1)
            canvas.ball(14 + Double(i) * 12 + h(i, 0, 211) * 4, 50 - age * 12, 1 + age * 0.8, rgb(0xC8E8A0), gloss: 0.5)
        }
    }

    /// Iron Island: a rust-red isle of steel mine works, a chimney smoking, sparks flying from a cart of ore.
    static func ironIsland(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ x, z in (1...6).contains(x) && (1...6).contains(z) ? 3 : 1 }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x3E6EB0)) : rgb(0x8A5A44).mixed(with: rgb(0x6A4636), h(x, z, 213))
        }, side: rgb(0x5E4234))
        s.box(1...3, 3...4, 1...3, rgb(0x9AA4B4))
        for y in 3...8 { s.add(5, y, 5, rgb(0x6E7686)) }
        s.box(4...6, 3...3, 3...4, rgb(0x3A4254))
        s.draw(&canvas)
        canvas.outline(rgb(0x1E1620))
        let (cx, cy) = s.point(5.5, 5.5, 9)
        for k in 0..<3 {
            let age = (t + Double(k) / 3).truncatingRemainder(dividingBy: 1)
            canvas.ball(cx + age * 8, cy - age * 14, 2 + age * 2.4, rgb(0x8A8A94).mixed(with: rgb(0xC8C8D0), age), gloss: 0.1)
        }
        let (sx, sy) = s.point(5, 3.5, 4)
        for k in 0..<4 {
            let age = (t * 2 + Double(k) / 4).truncatingRemainder(dividingBy: 1)
            EggDesigns.light(&canvas, sx + (Double(k) - 1.5) * age * 3, sy - age * 8 + age * age * 10, rgb(0xFFC23A), behind: false)
        }
    }

    /// Solaceon Ruins: sandy ruin walls in a maze, an Unown floating over them, its one eye blinking.
    static func solaceonRuins(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xC8B484).mixed(with: rgb(0xB09C6C), h(x, z, 215)) }, side: rgb(0x8A7A52))
        for (x, z) in [(1, 1), (2, 1), (3, 1), (3, 2), (3, 3), (5, 1), (5, 2), (5, 4), (5, 5), (4, 5), (1, 4), (1, 5), (1, 6), (2, 6)] {
            for y in 1...(2 + Int(h(x, z, 217) * 2)) { s.add(x, y, z, rgb(0xA89464).mixed(with: rgb(0x8E7A4E), h(x + y, z, 219))) }
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x2A2210))
        let (ux, uy) = s.point(3.5, 3.5, 5)
        let x = ux + 2 * sin(phase), y = uy - 6 + 3 * sin(phase * 2)
        canvas.ball(x, y, 4, rgb(0x2E2A34), gloss: 0.3)
        canvas.ball(x, y, 2.2, .white, gloss: 0.1)
        if sin(phase * 3) > -0.8 { EggDesigns.light(&canvas, x, y, .black, behind: false) }
    }

    /// Spear Pillar: a round stone platform ringed with pillars in the sky, a blue and a pink light turning over it.
    static func spearPillar(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ x, z in (x - 3) * (x - 3) + (z - 3) * (z - 3) <= 14 ? 1 : 0 }, top: { x, z, _ in
            rgb(0xCDD2DC).mixed(with: rgb(0xB0B8C8), h(x, z, 221))
        }, side: rgb(0x7E8698))
        for (x, z) in [(1, 2), (1, 5), (3, 0), (3, 6), (5, 2), (5, 5)] where (x - 3) * (x - 3) + (z - 3) * (z - 3) <= 14 {
            for y in 1...6 { s.add(x, y, z, rgb(0xE4E8F0).mixed(with: rgb(0xC8CED8), h(x, y, 223))) }
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x2A3042))
        let (cx, cy) = s.point(3.5, 3.5, 4)
        for (k, color) in [rgb(0x4A8AFF), rgb(0xFF7AC8)].enumerated() {
            let a = phase + Double(k) * Double.pi
            let x = cx + cos(a) * 10, y = cy + sin(a) * 4
            canvas.ball(x, y, 2.4, color, gloss: 0.6)
            EggDesigns.light(&canvas, x, y - 3.5, color.mixed(with: .white, 0.5), behind: false)
        }
        for k in 0..<3 {
            let drift = (t + Double(k) / 3).truncatingRemainder(dividingBy: 1)
            canvas.ellipse(drift * 80 - 8, 50 + Double(k) * 4, 9, 2, rgb(0xFFFFFF).mixed(with: rgb(0xDCE8F8), 0.3), flat: true)
        }
    }

    /// Turnback Cave: a dark violet cave whose rocks float upside down over a crooked stair, a red glint in the void.
    static func turnbackCave(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 42
        s.ground({ x, z in 1 + max(0, 4 - abs(x - z - 1) - z / 2) / 2 }, top: { x, z, _ in rgb(0x5E4A78).mixed(with: rgb(0x46345E), h(x, z, 225)) }, side: rgb(0x2E2440))
        for (k, (x, z)) in [(1, 5), (4, 6), (6, 2), (2, 1), (5, 4)].enumerated() {
            let y = 6 + k % 3
            s.add(x, y, z, rgb(0x6A5688), left: rgb(0x3A2E52), right: rgb(0x2A2040))
            s.add(x, y + 1, z, rgb(0x6A5688))
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x0E0A18))
        let (ex, ey) = s.point(3.5, 3.5, 7)
        let open = 0.5 + 0.5 * sin(phase)
        canvas.ellipse(ex - 2.4, ey, 1.4, 0.5 + open, rgb(0xFF2A3A), flat: true)
        canvas.ellipse(ex + 2.4, ey, 1.4, 0.5 + open, rgb(0xFF2A3A), flat: true)
        for k in 0..<4 {
            let age = (t + Double(k) / 4).truncatingRemainder(dividingBy: 1)
            EggDesigns.light(&canvas, 12 + Double(k) * 14, 52 - age * 40, rgb(0xB48CFF), behind: true)
        }
    }

    /// Lake Acuity: a frozen mountain lake ringed with snow, snow falling, a yellow spark twinkling over the ice.
    static func lakeAcuity(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in x == 0 || z == 0 || x == 7 || z == 7 ? 3 : (x == 1 || z == 1 || x == 6 || z == 6 ? 2 : 1) }, top: { x, z, y in
            y == 0 ? rgb(0xB4DCF4).mixed(with: rgb(0x8EC4E8), h(x, z, 227)) : rgb(0xF4F8FF).mixed(with: rgb(0xDCE8F4), h(x, z, 229))
        }, side: rgb(0x8AA4C0))
        for (x, z) in [(0, 0), (0, 7), (7, 0)] { for y in 4...6 { s.add(x, y, z, rgb(0x6A7A8C)) }; s.add(x, 7, z, rgb(0xF4F8FF)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x24344A))
        let (lx, ly) = s.point(4, 4, 3)
        canvas.sparkle(lx + 4 * sin(phase), ly - 2, 1.5 + 2 * max(0, sin(phase * 2)), rgb(0xFFE070))
        for i in 0..<9 {
            let age = (t + h(i, 1, 231)).truncatingRemainder(dividingBy: 1)
            EggDesigns.light(&canvas, 4 + h(i, 0, 231) * 56 + 2 * sin(age * 6 + Double(i)), 2 + age * 52, .white, behind: true)
        }
    }

    /// Lake Verity: a calm lake in a green meadow with a small isle in its middle, a pink light rippling over the water.
    static func lakeVerity(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        let flowers = [rgb(0xFF8AB8), rgb(0xFFE070), rgb(0xFFFFFF)]
        var s = Scene()
        s.base = 38
        s.ground({ x, z in x == 0 || z == 0 || x == 7 || z == 7 || (x == 4 && z == 3) ? 2 : 1 }, top: { x, z, y in
            if y == 0 { return water(x, z, phase, rgb(0x4AA6E8)) }
            let f = h(x, z, 233)
            return f > 0.75 ? flowers[Int(f * 10) % 3] : rgb(0x84CC5E).mixed(with: rgb(0x68B048), f)
        }, side: rgb(0x8A5A30))
        for (x, z) in [(0, 1), (7, 6)] { for y in 2...3 { s.add(x, y, z, rgb(0x7A4A24)) }; s.box(max(0, x - 1)...min(7, x + 1), 4...4, max(0, z - 1)...min(7, z + 1), rgb(0x3EA044)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E3A14))
        let (px, py) = s.point(4.5, 3.5, 3)
        canvas.ball(px, py - 1, 2 + 0.5 * sin(phase * 2), rgb(0xFF8AC0), gloss: 0.5)
        EggDesigns.light(&canvas, px, py - 4.5, rgb(0xFFD0E8), behind: false)
        for k in 0..<2 { canvas.ellipse(px, py + 3 + Double(k), 5 + Double(k) * 3 + 2 * sin(phase + Double(k)), 1, rgb(0xFFD0E8), flat: true) }
    }

    /// Lake Valor: a lake under a red dusk, bare rust cliffs along its shore, a red light burning on the far rock.
    static func lakeValor(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in x == 0 || z == 0 ? 4 : (x == 7 ? 2 : 1) }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0xC8504A)) : rgb(0xB8664A).mixed(with: rgb(0x964E3A), h(x, z, 235))
        }, side: rgb(0x6E382C))
        for (x, z, hgt) in [(0, 2, 6), (2, 0, 7), (0, 5, 5)] { for y in 4...hgt { s.add(x, y, z, rgb(0x9A5A44)) } }
        s.draw(&canvas)
        canvas.outline(rgb(0x2E1210))
        let (fx, fy) = s.point(2.5, 0.5, 8)
        canvas.flame(baseX: fx, baseY: fy, height: 6 + 2 * sin(phase * 3), width: 2, lean: 0.1 * sin(phase * 2),
                     outer: rgb(0xFF3A2A), middle: rgb(0xFF8A3A), core: rgb(0xFFE070))
        for k in 0..<4 { canvas.ellipse(34 + Double(k) * 6, 50 + Double(k % 2) * 2, 4 + 2 * sin(phase + Double(k)), 0.8, rgb(0xFFB8A0), flat: true) }
    }

    /// Stark Mountain: a black volcanic peak, glowing lava cracking its flanks, smoke rolling from its crater.
    static func starkMountain(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 46
        s.ground({ x, z in
            let d = ((Double(x) - 3.5) * (Double(x) - 3.5) + (Double(z) - 3.5) * (Double(z) - 3.5)).squareRoot()
            return max(1, Int((10 - d * 2.4).rounded()))
        }, top: { x, z, y in
            let flow = (x + z).isMultiple(of: 3) && y > 1
            return flow ? rgb(0xFF7A1A).mixed(with: rgb(0xFFC23A), 0.5 + 0.5 * sin(phase * 2 + Double(x))) : rgb(0x4A423E).mixed(with: rgb(0x362E2C), h(x, z, 237))
        }, side: rgb(0x2E2624))
        s.draw(&canvas)
        canvas.outline(rgb(0x120C0A))
        let (cx, cy) = s.point(3.5, 3.5, 10)
        for k in 0..<3 {
            let age = (t + Double(k) / 3).truncatingRemainder(dividingBy: 1)
            canvas.ball(cx + 5 * age, cy - 2 - age * 12, 2 + age * 2.6, rgb(0x6A6470).mixed(with: rgb(0xB8B4C0), age), gloss: 0.1)
        }
        canvas.flame(baseX: cx, baseY: cy + 1, height: 5 + 2 * sin(phase * 3), width: 2, lean: 0, outer: rgb(0xFF5A1A), middle: rgb(0xFFA02A), core: rgb(0xFFE070))
    }

    /// Snowpoint Temple: a snow-roofed stone temple with a triangular front, its great door lit, snow falling.
    static func snowpointTemple(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xF0F6FF).mixed(with: rgb(0xD4E2F2), h(x, z, 239)) }, side: rgb(0x8AA0BC))
        let stone = rgb(0x8E98AC)
        for y in 1...3 { for x in 1...5 { for z in 1...4 {
            let door = z == 4 && x == 3 && y <= 2
            s.add(x, y, z, stone.mixed(with: rgb(0x727C90), h(x + y, z, 241)), left: door ? rgb(0xFFD870).mixed(with: rgb(0x3A2A18), 0.3 + 0.2 * sin(phase * 2)) : nil)
        } } }
        s.box(2...4, 4...4, 1...4, rgb(0xF4F8FF))
        s.box(3...3, 5...5, 2...3, rgb(0xF4F8FF))
        for x in [1, 5] { s.box(x...x, 4...4, 1...4, rgb(0xE4ECF8)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x2A3650))
        for i in 0..<9 {
            let age = (t + h(i, 1, 243)).truncatingRemainder(dividingBy: 1)
            EggDesigns.light(&canvas, 4 + h(i, 0, 243) * 56 + 2 * sin(age * 6 + Double(i)), 2 + age * 52, .white, behind: true)
        }
    }

    /// Fullmoon Island: a quiet isle under a great white moon, soft feathery ribbons of light drifting over the water.
    static func fullmoonIsland(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        canvas.ball(44, 17, 10, rgb(0xFFF8E0), gloss: 0.1)
        canvas.ball(41, 14, 2.4, rgb(0xE8E0C0), gloss: 0.0)
        canvas.ball(47, 20, 1.8, rgb(0xE8E0C0), gloss: 0.0)
        var s = Scene()
        s.base = 40
        s.ground({ x, z in (1...6).contains(x) && (1...6).contains(z) ? 2 : 1 }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x2A4A9A)) : rgb(0x6A9A7A).mixed(with: rgb(0x4E7E62), h(x, z, 245))
        }, side: rgb(0x4A4A52))
        for y in 2...3 { s.add(3, y, 3, rgb(0x6A5A52)) }
        s.box(2...4, 4...4, 2...4, rgb(0x5E9A6A))
        s.add(3, 5, 3, rgb(0x84C48A))
        s.draw(&canvas)
        canvas.outline(rgb(0x121A3A))
        for k in 0..<3 {
            let a = phase + Double(k) * 2.1
            let x = 20 + Double(k) * 8 + 4 * sin(a), y = 26 + 3 * sin(a * 1.3) - Double(k) * 3
            canvas.path([(x - 5, y + 2), (x, y - 1), (x + 5, y + 2)], width: 1.4, rgb(0xFFE8F8))
            EggDesigns.light(&canvas, x, y - 2, rgb(0xFFE8F8), behind: false)
        }
    }

    /// Newmoon Island: a dark isle under a thin crescent moon, black mist curling off its shore, nothing else stirring.
    static func newmoonIsland(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        canvas.ball(46, 15, 7, rgb(0xE4E8F8), gloss: 0.1)
        canvas.ball(49, 13, 6.4, rgb(0x0E1030), gloss: 0.0)
        var s = Scene()
        s.base = 40
        s.ground({ x, z in (1...6).contains(x) && (1...6).contains(z) ? 2 : 1 }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x1A2250)) : rgb(0x3A3A56).mixed(with: rgb(0x2A2A42), h(x, z, 247))
        }, side: rgb(0x22223A))
        for (x, z, hgt) in [(2, 2, 4), (5, 3, 5), (3, 5, 3)] { for y in 2...hgt { s.add(x, y, z, rgb(0x2E2A44)) } }
        s.draw(&canvas)
        canvas.outline(rgb(0x06081A))
        for k in 0..<5 {
            let a = phase + Double(k) * 1.3
            canvas.ellipse(14 + Double(k) * 9 + 3 * sin(a), 40 + 3 * sin(a * 0.7 + Double(k)), 7, 2.4, rgb(0x2A1E4A), flat: true)
        }
        EggDesigns.light(&canvas, 22, 22 + 2 * sin(phase), rgb(0xE04A6A), behind: false)
        EggDesigns.light(&canvas, 27, 22 + 2 * sin(phase), rgb(0xE04A6A), behind: false)
    }

    /// Flower Paradise: a meadow thick with pink and yellow flowers swaying in the wind, petals blowing across it.
    static func flowerParadise(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        let petals = [rgb(0xFF7AB8), rgb(0xFFE070), rgb(0xFFFFFF), rgb(0xFF9A5A)]
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x84CC5E).mixed(with: rgb(0x68B048), h(x, z, 249)) }, side: rgb(0x8A5A30))
        s.draw(&canvas)
        canvas.outline(rgb(0x1E3A14))
        for i in 0..<18 {
            let gx = h(i, 0, 251) * 7, gz = h(i, 1, 251) * 7
            let (fx, fy) = s.point(gx, gz, 1)
            let sway = 1.5 * sin(phase * 2 + Double(i))
            canvas.line(fx, fy, fx + sway, fy - 5, width: 1, rgb(0x2E8A3A))
            canvas.ball(fx + sway, fy - 6, 1.8, petals[i % 4], gloss: 0.3)
            canvas.ball(fx + sway, fy - 6, 0.7, rgb(0xFFF3B0), gloss: 0.0)
        }
        for k in 0..<4 {
            let age = (t + Double(k) / 4).truncatingRemainder(dividingBy: 1)
            EggDesigns.light(&canvas, age * 70 - 4, 10 + Double(k) * 7 + 3 * sin(age * 8), petals[k], behind: false)
        }
    }
}
