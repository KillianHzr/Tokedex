import Foundation

extension PlaceScenes {
    static let hoennSinnoh: [String: DungeonScene] = [
        "graniteCave": DungeonScene(draw: DungeonSprites.graniteCaveLore, still: 0),
        "route119": DungeonScene(draw: DungeonSprites.route119Lore, still: 0),
        "weatherInstitute": DungeonScene(draw: DungeonSprites.weatherInstituteLore, still: 0),
        "mtPyre": DungeonScene(draw: DungeonSprites.mtPyreLore, still: 0),
        "meteorFalls": DungeonScene(draw: DungeonSprites.meteorFallsLore, still: 0),
        "shoalCave": DungeonScene(draw: DungeonSprites.shoalCaveLore, still: 0),
        "mirageIsland": DungeonScene(draw: DungeonSprites.mirageIslandLore, still: 0),
        "caveOfOrigin": DungeonScene(draw: DungeonSprites.caveOfOriginLore, still: 0),
        "skyPillar": DungeonScene(draw: DungeonSprites.skyPillarLore, still: 0),
        "desertRuins": DungeonScene(draw: DungeonSprites.desertRuinsLore, still: 0),
        "islandCave": DungeonScene(draw: DungeonSprites.islandCaveLore, still: 0),
        "ancientTomb": DungeonScene(draw: DungeonSprites.ancientTombLore, still: 0),
        "southernIsland": DungeonScene(draw: DungeonSprites.southernIslandLore, still: 0),
        "birthIsland": DungeonScene(draw: DungeonSprites.birthIslandLore, still: 0),
        "farawayIsland": DungeonScene(draw: DungeonSprites.farawayIslandLore, still: 0),
        "forina": DungeonScene(draw: DungeonSprites.forinaLore, still: 0),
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
