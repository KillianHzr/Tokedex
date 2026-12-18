import Foundation

extension PlaceScenes {
    static let unovaKalosAlola: [String: DungeonScene] = [
        "relicCastle": DungeonScene(draw: DungeonSprites.relicCastleLore, still: 0),
        "desertResort": DungeonScene(draw: DungeonSprites.desertResortLore, still: 0),
        "chargestoneCave": DungeonScene(draw: DungeonSprites.chargestoneCaveLore, still: 0),
        "celestialTower": DungeonScene(draw: DungeonSprites.celestialTowerLore, still: 0),
        "moorOfIcirrus": DungeonScene(draw: DungeonSprites.moorOfIcirrusLore, still: 0),
        "dragonspiralTower": DungeonScene(draw: DungeonSprites.dragonspiralTowerLore, still: 0),
        "giantChasm": DungeonScene(draw: DungeonSprites.giantChasmLore, still: 0),
        "mistraltonCave": DungeonScene(draw: DungeonSprites.mistraltonCaveLore, still: 0),
        "victoryRoadUnova": DungeonScene(draw: DungeonSprites.victoryRoadUnovaLore, still: 0),
        "pinwheelForest": DungeonScene(draw: DungeonSprites.pinwheelForestLore, still: 0),
        "abundantShrine": DungeonScene(draw: DungeonSprites.abundantShrineLore, still: 0),
        "libertyGarden": DungeonScene(draw: DungeonSprites.libertyGardenLore, still: 0),
        "towerOfMastery": DungeonScene(draw: DungeonSprites.towerOfMastery, still: 0),
        "glitteringCave": DungeonScene(draw: DungeonSprites.glitteringCave, still: 0),
        "pokemonVillage": DungeonScene(draw: DungeonSprites.pokemonVillage, still: 0),
        "frostCavern": DungeonScene(draw: DungeonSprites.frostCavern, still: 0),
        "terminusCave": DungeonScene(draw: DungeonSprites.terminusCave, still: 0),
        "teamFlareSecretHq": DungeonScene(draw: DungeonSprites.teamFlareSecretHq, still: 0),
        "lumioseCity": DungeonScene(draw: DungeonSprites.lumioseCity, still: 0),
        "thriftyMegamartAbandonedSite": DungeonScene(draw: DungeonSprites.thriftyMegamartAbandonedSiteLore, still: 0),
        "vastPoniCanyon": DungeonScene(draw: DungeonSprites.vastPoniCanyonLore, still: 0),
        "tenCaratHill": DungeonScene(draw: DungeonSprites.tenCaratHillLore, still: 0),
        "aetherParadise": DungeonScene(draw: DungeonSprites.aetherParadiseLore, still: 0),
        "altarOfTheSunne": DungeonScene(draw: DungeonSprites.altarOfTheSunneLore, still: 0),
        "altarOfTheMoone": DungeonScene(draw: DungeonSprites.altarOfTheMooneLore, still: 0),
        "ruinsOfConflict": DungeonScene(draw: DungeonSprites.ruinsOfConflictLore, still: 0),
        "ruinsOfLife": DungeonScene(draw: DungeonSprites.ruinsOfLifeLore, still: 0),
        "ruinsOfAbundance": DungeonScene(draw: DungeonSprites.ruinsOfAbundanceLore, still: 0),
        "ruinsOfHope": DungeonScene(draw: DungeonSprites.ruinsOfHopeLore, still: 0),
    ]
}

extension DungeonSprites {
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
}
