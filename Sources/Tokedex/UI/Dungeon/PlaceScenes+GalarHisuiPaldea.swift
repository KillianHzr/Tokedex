import Foundation

extension PlaceScenes {
    static let galarHisuiPaldea: [String: DungeonScene] = [
        "glimwoodTangle": DungeonScene(draw: DungeonSprites.glimwoodTangle, still: 0),
        "slumberingWeald": DungeonScene(draw: DungeonSprites.slumberingWeald, still: 0),
        "energyPlant": DungeonScene(draw: DungeonSprites.energyPlant, still: 0),
        "dynaTreeHill": DungeonScene(draw: DungeonSprites.dynaTreeHill, still: 0),
        "masterDojo": DungeonScene(draw: DungeonSprites.masterDojo, still: 0),
        "crownShrine": DungeonScene(draw: DungeonSprites.crownShrine, still: 0),
        "splitDecisionRuins": DungeonScene(draw: DungeonSprites.splitDecisionRuins, still: 0),
        "okoyaForest": DungeonScene(draw: DungeonSprites.okoyaForest, still: 0),
        "obsidianFieldlands": DungeonScene(draw: DungeonSprites.obsidianFieldlands, still: 0),
        "crimsonMirelands": DungeonScene(draw: DungeonSprites.crimsonMirelands, still: 0),
        "cobaltCoastlands": DungeonScene(draw: DungeonSprites.cobaltCoastlands, still: 0),
        "coronetHighlands": DungeonScene(draw: DungeonSprites.coronetHighlands, still: 0),
        "alabasterIcelands": DungeonScene(draw: DungeonSprites.alabasterIcelands, still: 0),
        "casseroyaLake": DungeonScene(draw: DungeonSprites.casseroyaLake, still: 0),
        "asadoDesert": DungeonScene(draw: DungeonSprites.asadoDesert, still: 0),
        "areaZero": DungeonScene(draw: DungeonSprites.areaZero, still: 0),
        "areaZeroUnderdepths": DungeonScene(draw: DungeonSprites.areaZeroUnderdepths, still: 0),
        "grasswitherShrine": DungeonScene(draw: DungeonSprites.grasswitherShrine, still: 0),
        "icerendShrine": DungeonScene(draw: DungeonSprites.icerendShrine, still: 0),
        "groundblightShrine": DungeonScene(draw: DungeonSprites.groundblightShrine, still: 0),
        "firescourgeShrine": DungeonScene(draw: DungeonSprites.firescourgeShrine, still: 0),
        "dreadedDen": DungeonScene(draw: DungeonSprites.dreadedDen, still: 0),
        "paradiseBarrens": DungeonScene(draw: DungeonSprites.paradiseBarrens, still: 0),
        "wistfulFields": DungeonScene(draw: DungeonSprites.wistfulFields, still: 0),
        "oniMountain": DungeonScene(draw: DungeonSprites.oniMountain, still: 0),
        "loyaltyPlaza": DungeonScene(draw: DungeonSprites.loyaltyPlaza, still: 0),
    ]
}

extension DungeonSprites {
    private static func puff(_ canvas: inout EggCanvas, _ x: Double, _ y: Double, _ c: C) {
        canvas.ellipse(x - 3.5, y + 0.8, 3.2, 2.4, c, flat: true)
        canvas.ellipse(x, y, 4, 3.2, c, flat: true)
        canvas.ellipse(x + 3.8, y + 0.8, 3.2, 2.4, c, flat: true)
    }

    /// Glimwood Tangle: a dark violet wood of twisted trunks, pink mushrooms glowing under the canopy.
    static func glimwoodTangle(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x3E3A5E).mixed(with: rgb(0x2E2C4A), h(x, z, 297)) }, side: rgb(0x2A2438))
        for (x, z, hgt) in [(1, 1, 4), (5, 1, 3), (2, 5, 3), (6, 6, 4)] {
            for y in 1...hgt { s.add(x, y, z, rgb(0x54405E)) }
            s.box(max(0, x - 1)...min(7, x + 1), (hgt + 1)...(hgt + 1), max(0, z - 1)...min(7, z + 1), rgb(0x4A3E80).mixed(with: rgb(0x2E6A6A), h(x, z, 298)))
        }
        for (x, z) in [(3, 3), (4, 5), (6, 3), (3, 6), (1, 4)] {
            s.add(x, 1, z, rgb(0xF0F0E0))
            s.add(x, 2, z, rgb(0xFF6AB8).mixed(with: .white, 0.25 + 0.2 * sin(phase + Double(x))), glow: true)
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x120E24))
        for i in 0..<6 {
            let age = (t + h(i, 0, 299)).truncatingRemainder(dividingBy: 1)
            canvas.ball(8 + h(i, 1, 299) * 48 + 2 * sin(phase + Double(i)), 52 - age * 36, 1, rgb(0xFFB0E0).mixed(with: rgb(0x3E3A5E), age), gloss: 0)
        }
    }

    /// Slumbering Weald: a grey-green clearing in the mist, a rusted sword and a rusted shield stuck in the ground.
    static func slumberingWeald(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x6E8C80).mixed(with: rgb(0x587A70), h(x, z, 300)) }, side: rgb(0x4A5A50))
        let rust = rgb(0x9A6A44)
        s.box(2...2, 1...6, 2...2, rgb(0xA8B4BC))
        s.box(1...3, 4...4, 2...2, rust)
        s.add(2, 7, 2, rgb(0xC8D4DC))
        s.box(5...6, 1...3, 5...5, rgb(0x6A7C98))
        s.box(5...6, 4...4, 5...5, rust)
        for (x, z, hgt) in [(0, 6, 4), (6, 0, 4)] {
            for y in 1...hgt { s.add(x, y, z, rgb(0x3E4A44)) }
            s.add(x, hgt + 1, z, rgb(0x2E5A48))
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E2A28))
        for i in 0..<3 {
            puff(&canvas, (t * 20 + Double(i) * 26).truncatingRemainder(dividingBy: 80) - 8, 14 + Double(i) * 14, rgb(0xD4E4E4))
        }
    }

    /// Energy Plant: a grey reactor hall with a glowing red core on its tower, sparks jumping to a second block.
    static func energyPlant(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in x == 7 || z == 0 ? rgb(0xE8C040) : rgb(0x7A7E8A).mixed(with: rgb(0x666A78), h(x, z, 301)) }, side: rgb(0x4A4E5A))
        s.box(1...3, 1...3, 1...3, rgb(0x9AA0AE))
        s.box(2...2, 4...6, 2...2, rgb(0x70788A))
        s.add(2, 7, 2, rgb(0xFF4A3A).mixed(with: .white, 0.2 + 0.2 * sin(phase * 2)), glow: true)
        s.box(5...6, 1...2, 4...6, rgb(0x8A90A0))
        for z in 4...6 { s.add(5, 2, z, rgb(0xFFE070), glow: true) }
        for x in 4...4 { for z in 3...3 { s.add(x, 1, z, rgb(0x3A3E4A)) } }
        s.draw(&canvas)
        canvas.outline(rgb(0x16181E))
        if sin(phase * 3) > -0.4 {
            let a = s.point(2.5, 2.5, 7.6), b = s.point(5.5, 5, 3.2)
            var points = [a]
            for k in 1..<4 {
                let u = Double(k) / 4
                points.append((a.0 + (b.0 - a.0) * u + (h(k, Int(t * 8), 302) - 0.5) * 6, a.1 + (b.1 - a.1) * u + (h(k, Int(t * 8), 303) - 0.5) * 6))
            }
            points.append(b)
            canvas.path(points, width: 1, rgb(0xFFF4A0))
        }
    }

    /// Dyna Tree Hill: a grassy mound with a stone crown, a Dynamax beam of red light standing up from its top.
    static func dynaTreeHill(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 44
        func top(_ x: Int, _ z: Int) -> Int { max(1, 4 - Int(hypot(Double(x) - 3.5, Double(z) - 3.5))) }
        s.ground(top, top: { x, z, y in
            y >= 2 ? rgb(0x9A98A8).mixed(with: rgb(0x80808E), h(x, z, 304)) : rgb(0x6AB04A).mixed(with: rgb(0x52983E), h(x, z, 304))
        }, side: rgb(0x6A5A44))
        s.draw(&canvas)
        let (bx, by) = s.point(3.5, 3.5, 4)
        let width = 5 + 1.5 * sin(phase * 2)
        canvas.line(bx, by, bx, 0, width: width, rgb(0xE0305A))
        canvas.line(bx, by, bx, 0, width: width * 0.4, rgb(0xFFD0E0))
        canvas.ellipse(bx, by, 7, 3, rgb(0xE0305A), flat: true)
        canvas.outline(rgb(0x2A1A22))
        for i in 0..<5 {
            let age = (t + Double(i) / 5).truncatingRemainder(dividingBy: 1)
            canvas.ball(bx + (h(i, 0, 305) - 0.5) * 14, by - age * 40, 1, rgb(0xFFB0C8), gloss: 0)
        }
    }

    /// Master Dojo: a wooden hall under a stacked red-brown roof, a banner at its door and a bamboo grove.
    static func masterDojo(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x7CC25A).mixed(with: rgb(0x5FA848), h(x, z, 306)) }, side: rgb(0x8A5A30))
        s.box(1...5, 1...3, 1...4, rgb(0xCDA474))
        for x in 2...3 { for y in 1...2 { s.add(x, y, 4, rgb(0x3A2A1E)) } }
        s.box(0...6, 4...4, 0...5, rgb(0x8A3A2A))
        s.box(1...5, 5...5, 1...4, rgb(0xA24A34))
        s.box(2...4, 6...6, 2...3, rgb(0x8A3A2A))
        for y in 1...5 { s.add(7, y, 0, rgb(0x8AB44A)); s.add(7, y, 2, rgb(0x76A23E)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x2E1A12))
        let (fx, fy) = s.point(1.2, 5.5, 1)
        flag(&canvas, fx, fy, phase, rgb(0xE04040))
    }

    /// Crown Shrine: a snow-covered ruin, four broken pillars around a pedestal bearing a golden crown.
    static func crownShrine(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xEAF2FC).mixed(with: rgb(0xCEDCF0), h(x, z, 307)) }, side: rgb(0x8A9AB4))
        for (x, z, hgt) in [(1, 1, 4), (1, 6, 3), (6, 1, 3), (6, 6, 4)] {
            for y in 1...hgt { s.add(x, y, z, rgb(0x9AA4B8)) }
            s.add(x, hgt + 1, z, rgb(0xF4F8FF))
        }
        s.box(3...4, 1...2, 3...4, rgb(0xB8C2D4))
        s.draw(&canvas)
        let (cx, cy) = s.point(4, 4, 3)
        canvas.polygon([(cx - 4, cy + 1), (cx - 4, cy - 4), (cx - 2, cy - 2), (cx, cy - 5), (cx + 2, cy - 2), (cx + 4, cy - 4), (cx + 4, cy + 1)], rgb(0xF4C840))
        canvas.outline(rgb(0x1E2E4A))
        canvas.sparkle(cx + 5, cy - 6, 1 + 2 * max(0, sin(phase * 2)), rgb(0xFFFFFF))
        for i in 0..<8 {
            let age = (t + h(i, 0, 308)).truncatingRemainder(dividingBy: 1)
            canvas.ball(h(i, 1, 308) * 62, age * 60, 0.9, rgb(0xFFFFFF), gloss: 0)
        }
    }

    /// Split-Decision Ruins: ruined stone gateways in the snow, one filled with electric yellow, the other with dragon green.
    static func splitDecisionRuins(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        let yellow = rgb(0xFFE63A), green = rgb(0x3AD27A)
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xF0F6FC).mixed(with: rgb(0xD4E2EE), h(x, z, 309)) }, side: rgb(0x6A6458))
        let stone = rgb(0x9A9AA6)
        for (x0, color, k) in [(0, yellow, 0.0), (4, green, 2.0)] {
            for x in [x0, x0 + 3] { for y in 1...(x == 7 ? 3 : 5) { s.add(x, y, 3, stone.mixed(with: rgb(0x767684), h(x, y, 313))) } }
            for x in (x0 + 1)...(x0 + 2) where x0 == 0 || x != 6 { s.add(x, 5, 3, stone) }
            for x in (x0 + 1)...(x0 + 2) { for y in 1...4 where y < 4 || x0 == 0 || x != 6 {
                s.add(x, y, 3, color.mixed(with: .white, 0.25 * max(0, sin(phase * 2 + k + Double(y)))), glow: true)
            } }
        }
        for x in [0, 3, 4] { s.add(x, 6, 3, rgb(0xF4F8FF)) }
        s.add(5, 1, 5, stone); s.add(2, 1, 5, stone); s.add(6, 1, 6, rgb(0xB8C0CC)); s.add(1, 1, 6, rgb(0xB8C0CC))
        s.draw(&canvas)
        canvas.outline(rgb(0x2A3040))
        for (i, (x, color)) in [(2.0, yellow), (6.0, green)].enumerated() {
            let (gx, gy) = s.point(x, 3.5, 5)
            canvas.sparkle(gx, gy, 1 + 2 * max(0, sin(phase * 2 + Double(i) * 2)), color.mixed(with: .white, 0.6))
        }
        for i in 0..<8 {
            let age = (t * 2 + h(i, 0, 314)).truncatingRemainder(dividingBy: 1)
            canvas.ball(h(i, 1, 314) * 62, age * 60, 0.9, rgb(0xFFFFFF), gloss: 0)
        }
    }

    /// Okoya Forest: dark pines capped with snow on a white floor, snow still falling.
    static func okoyaForest(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xF0F6FC).mixed(with: rgb(0xD4E2EE), h(x, z, 310)) }, side: rgb(0x6A5A48))
        for (x, z) in [(1, 1), (5, 2), (2, 5), (6, 6), (4, 4)] {
            s.add(x, 1, z, rgb(0x5A3E2A))
            s.box((x - 1)...(x + 1), 2...2, (z - 1)...(z + 1), rgb(0x2E5A44))
            s.box(x...x, 3...3, z...z, rgb(0x356A4E))
            s.add(x, 4, z, rgb(0xF4F8FF))
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x14283A))
        for i in 0..<10 {
            let age = (t * 2 + h(i, 0, 311)).truncatingRemainder(dividingBy: 1)
            canvas.ball(h(i, 1, 311) * 62, age * 60, 0.9, rgb(0xFFFFFF), gloss: 0)
        }
    }

    /// Obsidian Fieldlands: golden grass plains rolling under the wind, a lone tree and shards of black glass.
    static func obsidianFieldlands(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in 1 + (sin(Double(x) * 0.8 + Double(z) * 0.6) > 0.5 ? 1 : 0) }, top: { x, z, _ in
            rgb(0xC8C060).mixed(with: rgb(0x9AB04E), h(x, z, 312))
        }, side: rgb(0x7A6A3E))
        for y in 2...4 { s.add(5, y, 2, rgb(0x6A4A2E)) }
        s.box(4...6, 5...5, 1...3, rgb(0x5E9A3E))
        s.box(5...5, 6...6, 2...2, rgb(0x6AAE48))
        for (x, z) in [(1, 5), (2, 2)] { s.add(x, 2, z, rgb(0x2A2438)); s.add(x, 3, z, rgb(0x4A3E64), glow: true) }
        s.draw(&canvas)
        canvas.outline(rgb(0x3A3414))
        for i in 0..<5 {
            let x = (t * 40 + Double(i) * 17).truncatingRemainder(dividingBy: 80) - 10
            canvas.path([(x, 14 + Double(i) * 8), (x + 5, 13 + Double(i) * 8 + sin(phase + Double(i))), (x + 10, 14 + Double(i) * 8)], width: 1, rgb(0xF8F4D0))
        }
    }

    /// Crimson Mirelands: a red marsh of rust mud and dark crimson pools, dead stumps and bubbles breaking the surface.
    static func crimsonMirelands(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            h(x, z, 313) > 0.5 ? water(x, z, phase, rgb(0x8A2E4A)) : rgb(0x9A5A3E).mixed(with: rgb(0x7A4632), h(x, z, 314))
        }, side: rgb(0x5A3226))
        for (x, z, hgt) in [(1, 1, 3), (6, 2, 2), (2, 6, 3)] where h(x, z, 313) <= 0.5 {
            for y in 1...hgt { s.add(x, y, z, rgb(0x4A3238)) }
            s.add(x + 1 > 7 ? x - 1 : x + 1, hgt, z, rgb(0x4A3238))
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x2A1018))
        for i in 0..<6 {
            let age = (t + h(i, 0, 315)).truncatingRemainder(dividingBy: 1)
            canvas.ball(10 + h(i, 1, 315) * 44, 46 - age * 22, 1 + age, rgb(0xE05A7A).mixed(with: .white, 0.2), gloss: 0.4)
        }
    }

    /// Cobalt Coastlands: a sandy shore with grass behind, a wooden jetty over the sea and a rock stack in the waves.
    static func cobaltCoastlands(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, z in z > 3 ? 1 : 2 }, top: { x, z, _ in
            if z > 3 { return water(x, z, phase, rgb(0x2E7AC8)) }
            return z > 1 ? rgb(0xF0DCA0).mixed(with: rgb(0xDCC584), h(x, z, 316)) : rgb(0x6AB04A).mixed(with: rgb(0x52983E), h(x, z, 316))
        }, side: rgb(0xA89060))
        for z in 3...7 { for x in 2...3 { s.add(x, 1, z, rgb(0x9A6A3E)) } }
        s.box(6...6, 1...3, 6...7, rgb(0x7A7E88))
        s.draw(&canvas)
        canvas.outline(rgb(0x14304A))
        let gx = (t * 70).truncatingRemainder(dividingBy: 80) - 8
        canvas.path([(gx, 14), (gx + 3, 12 + sin(phase * 3)), (gx + 6, 14)], width: 1, rgb(0xFFFFFF))
    }

    /// Coronet Highlands: a tall grey peak with a snow cap above green slopes, clouds drifting at its foot.
    static func coronetHighlands(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 46
        s.ground({ x, z in 1 + max(0, 6 - Int(1.4 * hypot(Double(x) - 3.5, Double(z) - 3.5))) }, top: { x, z, y in
            if y >= 5 { return rgb(0xF4F8FF) }
            return y >= 3 ? rgb(0x8E8E9A).mixed(with: rgb(0x767684), h(x, z, 317)) : rgb(0x5CA042).mixed(with: rgb(0x468A38), h(x, z, 317))
        }, side: rgb(0x6A6270))
        s.draw(&canvas)
        canvas.outline(rgb(0x20243A))
        for i in 0..<3 {
            puff(&canvas, (t * 80 + Double(i) * 30).truncatingRemainder(dividingBy: 90) - 14, 46 + Double(i) * 5, rgb(0xFFFFFF))
        }
    }

    /// Alabaster Icelands: a pale blue ice field cracked in lines, ice blocks piled up and a glint crossing them.
    static func alabasterIcelands(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            x == z || x == z + 3 ? rgb(0x8AB4D8) : rgb(0xD4ECFA).mixed(with: rgb(0xBEDDF2), h(x, z, 318))
        }, side: rgb(0x7AA0C4))
        s.box(1...2, 1...3, 1...2, rgb(0xB4DCF4))
        s.box(1...1, 4...4, 1...1, rgb(0xCCE8FA))
        s.box(5...6, 1...2, 4...6, rgb(0xA4D0EE))
        s.add(5, 3, 5, rgb(0xCCE8FA))
        s.draw(&canvas)
        canvas.outline(rgb(0x1E3E5E))
        let (gx, gy) = s.point(1.5, 1.5, 3.5)
        canvas.sparkle(gx + 2, gy, 1 + 2 * max(0, sin(phase * 2)), rgb(0xFFFFFF))
        for i in 0..<8 {
            let age = (t + h(i, 0, 319)).truncatingRemainder(dividingBy: 1)
            canvas.ball(h(i, 1, 319) * 62, age * 60, 0.9, rgb(0xFFFFFF), gloss: 0)
        }
    }

    /// Casseroya Lake: a wide blue lake in a grassy rim, a green islet with a tree and lily pads on the water.
    static func casseroyaLake(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        func rim(_ x: Int, _ z: Int) -> Bool { x == 0 || z == 0 || x == 7 || z == 7 }
        func islet(_ x: Int, _ z: Int) -> Bool { (4...5).contains(x) && (4...5).contains(z) }
        s.ground({ x, z in rim(x, z) || islet(x, z) ? 2 : 1 }, top: { x, z, _ in
            if rim(x, z) || islet(x, z) { return rgb(0x6CB84C).mixed(with: rgb(0x52983E), h(x, z, 320)) }
            return h(x, z, 321) > 0.82 ? rgb(0x4E9A44) : water(x, z, phase, rgb(0x3E8ED8))
        }, side: rgb(0x8A6A3E))
        for y in 2...3 { s.add(4, y, 4, rgb(0x6A4A2E)) }
        s.box(3...5, 4...4, 3...5, rgb(0x4E9A3E))
        s.draw(&canvas)
        canvas.outline(rgb(0x123058))
        let (rx, ry) = s.point(2.5, 5.5, 1)
        canvas.ellipse(rx, ry, 4 + 2 * abs(sin(phase)), 1.5 + abs(sin(phase)), rgb(0xBEE4FF), flat: true)
    }

    /// Asado Desert: orange dunes with red mesas, a saguaro and heat shimmering above the sand.
    static func asadoDesert(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xEAB06A).mixed(with: rgb(0xD69A52), h(x, z, 322)) }, side: rgb(0xB07A3E))
        s.box(1...2, 1...3, 1...2, rgb(0xC4683E))
        s.box(1...1, 4...4, 1...1, rgb(0xB05A34))
        s.box(5...6, 1...2, 0...1, rgb(0xB85A34))
        for y in 1...4 { s.add(5, y, 5, rgb(0x4E9A44)) }
        s.add(4, 3, 5, rgb(0x4E9A44)); s.add(4, 4, 5, rgb(0x4E9A44))
        s.add(6, 2, 5, rgb(0x4E9A44)); s.add(6, 3, 5, rgb(0x4E9A44))
        s.draw(&canvas)
        canvas.outline(rgb(0x4A2A10))
        for i in 0..<3 {
            var points: [(Double, Double)] = []
            for k in 0..<6 { points.append((6 + Double(i) * 22 + Double(k) * 4, 14 + Double(i) * 3 + 1.5 * sin(phase + Double(k) + Double(i)))) }
            canvas.path(points, width: 1, rgb(0xFFE8B8))
        }
    }

    /// Area Zero: a huge crater of stepped brown rock around a glowing hole, a violet-and-teal Terastal crystal in it.
    static func areaZero(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 42
        func ring(_ x: Int, _ z: Int) -> Int { Int(max(abs(Double(x) - 3.5), abs(Double(z) - 3.5))) }
        s.ground({ x, z in 1 + ring(x, z) }, top: { x, z, y in
            if y == 0 { return rgb(0x8A3EE0).mixed(with: rgb(0x3EE0C8), 0.5 + 0.5 * sin(phase + Double(x + z))) }
            return y == 3 ? rgb(0x6AA84A).mixed(with: rgb(0x52903E), h(x, z, 323)) : rgb(0x9A8670).mixed(with: rgb(0x7E6C58), h(x, z, 323))
        }, side: rgb(0x5E4E3E))
        s.draw(&canvas)
        let (cx, cy) = s.point(4, 4, 1)
        let lift = 2 * sin(phase)
        canvas.polygon([(cx, cy - 12 + lift), (cx + 5, cy - 5 + lift), (cx, cy + 1 + lift), (cx - 5, cy - 5 + lift)], rgb(0xB070FF))
        canvas.polygon([(cx, cy - 12 + lift), (cx + 5, cy - 5 + lift), (cx, cy - 5 + lift)], rgb(0x70F0E0))
        canvas.outline(rgb(0x20143A))
        canvas.sparkle(cx + 7, cy - 12 + lift, 1 + 2 * max(0, sin(phase * 2)), rgb(0xFFFFFF))
    }

    /// Area Zero Underdepths: a dark lab floor with glowing conduits, a time machine at its core and crystals floating.
    static func areaZeroUnderdepths(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            x == 7 || z == 0 ? rgb(0x7A4AE0).mixed(with: .white, 0.2 + 0.2 * sin(phase * 2 - Double(x + z))) : rgb(0x3A3646).mixed(with: rgb(0x2C2838), h(x, z, 324))
        }, side: rgb(0x22202E))
        s.box(3...4, 1...3, 3...4, rgb(0x6A6A86))
        s.box(3...4, 4...4, 3...4, rgb(0xFF8A3A).mixed(with: .white, 0.2 + 0.2 * sin(phase * 2)))
        for (x, z) in [(1, 1), (6, 6)] { s.box(x...x, 1...4, z...z, rgb(0x54546A)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x0E0C1A))
        let bob = 2 * sin(phase)
        for (k, c) in [rgb(0xFF8A3A), rgb(0xA070FF), rgb(0x40E0D0)].enumerated() {
            let (x, y) = s.point(1.5 + Double(k) * 2.5, 5.5 - Double(k) * 1.5, 6 + (k % 2 == 0 ? bob : -bob) * 0.5)
            canvas.polygon([(x, y - 4), (x + 2.4, y), (x, y + 4), (x - 2.4, y)], c)
        }
    }

    private static func paldeaShrine(_ s: inout Scene, stake: C) {
        s.box(3...4, 1...1, 3...4, rgb(0xA8A8A4))
        s.box(3...4, 2...3, 3...4, rgb(0x8A8A88))
        s.box(3...4, 4...4, 3...4, rgb(0x6A6A6C))
        for (x, z) in [(1, 1), (1, 3), (1, 6), (3, 1), (4, 6), (6, 1), (6, 4), (6, 6)] {
            for y in 1...3 { s.add(x, y, z, rgb(0xC8C4B8)) }
            s.add(x, 4, z, stake, glow: true)
        }
    }

    /// Grasswither Shrine: a stone shrine ringed by eight green stakes over withered grass, leaves falling.
    static func grasswitherShrine(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x98A650).mixed(with: rgb(0x7A8A3E), h(x, z, 325)) }, side: rgb(0x6A5A34))
        paldeaShrine(&s, stake: rgb(0x3EE05A))
        for y in 1...3 { s.add(5, y, 5, rgb(0x5A4A32)) }
        s.add(4, 3, 5, rgb(0x5A4A32)); s.add(6, 3, 5, rgb(0x5A4A32))
        s.draw(&canvas)
        canvas.outline(rgb(0x2A2A10))
        for i in 0..<6 {
            let age = (t + h(i, 0, 326)).truncatingRemainder(dividingBy: 1)
            canvas.ball(h(i, 1, 326) * 60 + 3 * sin(age * 6 + Double(i)), age * 56, 1, rgb(0x6ACB4A), gloss: 0)
        }
    }

    /// Icerend Shrine: the same ring of stakes, blue, on snow with ice spikes around it and flakes falling.
    static func icerendShrine(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xEAF2FC).mixed(with: rgb(0xCADCF0), h(x, z, 327)) }, side: rgb(0x7E96B4))
        paldeaShrine(&s, stake: rgb(0x5AB8FF))
        for (x, z, hgt) in [(0, 4, 2), (7, 2, 3), (2, 7, 2), (5, 0, 2)] { for y in 1...hgt { s.add(x, y, z, rgb(0xB4E0F8)) } }
        s.draw(&canvas)
        canvas.outline(rgb(0x142C4E))
        let (sx, sy) = s.point(4, 4, 5)
        canvas.sparkle(sx, sy - 1, 1 + 2 * max(0, sin(phase * 2)), rgb(0xFFFFFF))
        for i in 0..<8 {
            let age = (t + h(i, 0, 328)).truncatingRemainder(dividingBy: 1)
            canvas.ball(h(i, 1, 328) * 62, age * 60, 0.9, rgb(0xFFFFFF), gloss: 0)
        }
    }

    /// Groundblight Shrine: yellow stakes around a shrine on dry cracked earth, dust blowing across.
    static func groundblightShrine(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            (x + z) % 4 == 0 && h(x, z, 329) > 0.3 ? rgb(0x5A4228) : rgb(0xB08A54).mixed(with: rgb(0x94703E), h(x, z, 330))
        }, side: rgb(0x6A4E2E))
        paldeaShrine(&s, stake: rgb(0xFFD030))
        s.box(0...0, 1...2, 5...5, rgb(0x7A6A58))
        s.box(7...7, 1...1, 3...3, rgb(0x7A6A58))
        s.draw(&canvas)
        canvas.outline(rgb(0x3A2610))
        for i in 0..<6 {
            let x = (t * 60 + Double(i) * 14).truncatingRemainder(dividingBy: 80) - 10
            canvas.line(x, 18 + Double(i) * 6, x + 8, 18 + Double(i) * 6, width: 1, rgb(0xE8D0A0))
        }
    }

    /// Firescourge Shrine: red stakes and a burning shrine on scorched ground cut by veins of lava.
    static func firescourgeShrine(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            h(x, z, 331) > 0.78 ? rgb(0xFF7A2A).mixed(with: rgb(0xFFD060), 0.5 + 0.5 * sin(phase * 2 + Double(x))) : rgb(0x4A3A3A).mixed(with: rgb(0x362A2A), h(x, z, 332))
        }, side: rgb(0x2A2020))
        paldeaShrine(&s, stake: rgb(0xFF3A2A))
        s.draw(&canvas)
        let (fx, fy) = s.point(4, 4, 5)
        canvas.flame(baseX: fx, baseY: fy, height: 12 + 2 * sin(phase * 2), width: 4, lean: 0.15 * sin(phase),
                     outer: rgb(0xFF4A1A), middle: rgb(0xFF9A2A), core: rgb(0xFFEA80))
        canvas.outline(rgb(0x1A0A0A))
    }

    /// Dreaded Den: a dark purple rock mound with a black mouth, two red eyes glowing in it and a violet fog about it.
    static func dreadedDen(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 42
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x4A4458).mixed(with: rgb(0x3A3448), h(x, z, 333)) }, side: rgb(0x2E2A3A))
        s.box(1...6, 1...4, 1...6, rgb(0x5A5268))
        s.box(2...5, 5...5, 2...5, rgb(0x4E4660))
        for x in 3...4 { for y in 1...3 { s.add(x, y, 6, rgb(0x08060E)) } }
        s.draw(&canvas)
        canvas.outline(rgb(0x120E1C))
        let glow = 0.5 + 0.5 * sin(phase * 2)
        for dx in [3.2, 3.8] {
            let (ex, ey) = s.point(dx + 0.3, 7, 2)
            canvas.ball(ex, ey, 1.2, rgb(0xFF2A3A).mixed(with: .white, 0.4 * glow), gloss: 0)
        }
        for i in 0..<3 {
            let x = (t * 30 + Double(i) * 28).truncatingRemainder(dividingBy: 90) - 12
            puff(&canvas, x, 52 - Double(i) * 3, rgb(0x8A5ACB))
        }
    }

    /// Paradise Barrens: a bleached stony plateau split by a deep crack, a dead tree leaning over it and dust blowing.
    static func paradiseBarrens(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        s.ground({ x, z in z == 4 && x < 6 ? 1 : 2 }, top: { x, z, _ in
            z == 4 && x < 6 ? rgb(0x2E2824) : rgb(0xC4B498).mixed(with: rgb(0xA89A80), h(x, z, 334))
        }, side: rgb(0x7A6E58))
        for y in 2...4 { s.add(1, y, 1, rgb(0x5A4A3C)) }
        s.add(2, 4, 1, rgb(0x5A4A3C)); s.add(2, 5, 1, rgb(0x5A4A3C)); s.add(0, 5, 1, rgb(0x5A4A3C))
        s.box(5...6, 2...2, 6...7, rgb(0x8A7E6C))
        s.add(5, 3, 1, rgb(0x8A7E6C))
        s.draw(&canvas)
        canvas.outline(rgb(0x2E2418))
        for i in 0..<5 {
            let x = (t * 50 + Double(i) * 18).truncatingRemainder(dividingBy: 85) - 10
            canvas.line(x, 12 + Double(i) * 8, x + 9, 12 + Double(i) * 8, width: 1, rgb(0xE8DCC0))
        }
    }

    /// Wistful Fields: a green meadow flecked with lilac flowers under wisteria trees dripping with blossoms.
    static func wistfulFields(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            h(x, z, 335) > 0.8 ? rgb(0xC8A8F0) : rgb(0x6CC24A).mixed(with: rgb(0x52A83E), h(x, z, 336))
        }, side: rgb(0x7A5A30))
        for (x, z) in [(1, 1), (5, 2), (2, 5), (6, 6)] {
            for y in 1...3 { s.add(x, y, z, rgb(0x6A4A30)) }
            s.box(max(0, x - 1)...min(7, x + 1), 4...4, max(0, z - 1)...min(7, z + 1), rgb(0xA67AE0))
            for (dx, dz) in [(1, 0), (0, 1)] where x + dx <= 7 && z + dz <= 7 { s.add(x + dx, 3, z + dz, rgb(0xC8A8F0)) }
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x2A1E44))
        for i in 0..<6 {
            let age = (t + h(i, 0, 337)).truncatingRemainder(dividingBy: 1)
            canvas.ball(h(i, 1, 337) * 60 + 3 * sin(phase + Double(i)), 10 + age * 46, 1, rgb(0xD8B8FF), gloss: 0)
        }
    }

    /// Oni Mountain: a steep red-brown peak crowned with two pale horns, mist about its foot.
    static func oniMountain(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 46
        func top(_ x: Int, _ z: Int) -> Int { 1 + max(0, 5 - Int(1.3 * hypot(Double(x) - 3.5, Double(z) - 3.5))) }
        s.ground(top, top: { x, z, y in
            y >= 4 ? rgb(0x8A4A44).mixed(with: rgb(0x6E3A38), h(x, z, 338)) : rgb(0x6A5A4E).mixed(with: rgb(0x544840), h(x, z, 338))
        }, side: rgb(0x4A3A34))
        for (x, z) in [(3, 3), (4, 4)] {
            for y in top(x, z)...(top(x, z) + 2) { s.add(x, y, z, rgb(0xF0E8D8)) }
            s.add(x, top(x, z) + 3, z, rgb(0xE04040), glow: true)
        }
        for z in [5, 7] { for y in 1...3 { s.add(0, y, z, rgb(0xD83A2A)) } }
        s.box(0...0, 3...3, 5...7, rgb(0xD83A2A))
        s.draw(&canvas)
        canvas.outline(rgb(0x2A1414))
        for i in 0..<3 {
            let x = 8 + Double(i) * 22 + 3 * sin(phase + Double(i))
            puff(&canvas, x, 50 + Double(i % 2) * 4, rgb(0xE8DCDC))
        }
    }

    /// Loyalty Plaza: a tiled stone plaza with three statues on plinths around a cherry tree, a banner fluttering.
    static func loyaltyPlaza(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in (x + z).isMultiple(of: 2) ? rgb(0xDCD4C4) : rgb(0xC6BEAE) }, side: rgb(0x8A8272))
        for (x, z, c) in [(1, 1, 0x8A4AB0), (5, 1, 0xD86A8A), (1, 5, 0xE0B030)] {
            s.box(x...(x + 1), 1...1, z...(z + 1), rgb(0x9A9A98))
            s.box(x...x, 2...3, z...z, rgb(c))
            s.add(x, 4, z, rgb(c).mixed(with: .white, 0.2))
        }
        for y in 1...3 { s.add(5, y, 5, rgb(0x6A4A30)) }
        s.box(4...6, 4...4, 4...6, rgb(0xF4A0C0))
        s.box(5...5, 5...5, 5...5, rgb(0xFFC8DC))
        s.draw(&canvas)
        canvas.outline(rgb(0x3A2A2A))
        let (fx, fy) = s.point(3.2, 3.2, 1)
        flag(&canvas, fx, fy, phase, rgb(0xE04060))
        for i in 0..<4 {
            let age = (t + h(i, 0, 339)).truncatingRemainder(dividingBy: 1)
            canvas.ball(36 + h(i, 1, 339) * 24, 22 + age * 30, 1, rgb(0xFFC8DC), gloss: 0)
        }
    }
}
