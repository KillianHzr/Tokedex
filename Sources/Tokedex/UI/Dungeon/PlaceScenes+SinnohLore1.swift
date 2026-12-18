import Foundation

extension DungeonSprites {
    private static func block(_ s: inout Scene, _ x: Int, _ y: Int, _ z: Int, top: C, side: C) {
        s.add(x, y, z, top, left: side.mixed(with: .black, 0.2), right: side.mixed(with: .black, 0.38))
    }

    private static func sinnohFir(_ s: inout Scene, _ x: Int, _ z: Int, _ base: Int, _ leaf: C, tall: Int = 1, snow: Bool = false) {
        s.add(x, base, z, rgb(0x5A3A22))
        var y = base + 1
        for layer in 0...tall {
            for (dx, dz) in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)] where (0..<8).contains(x + dx) && (0..<8).contains(z + dz) {
                block(&s, x + dx, y, z + dz, top: snow && layer == tall ? rgb(0xEAF2FA) : leaf, side: leaf.mixed(with: .white, Double(layer) * 0.05))
            }
            y += 1
        }
        s.add(x, y, z, snow ? rgb(0xF4F8FF) : leaf.mixed(with: .white, 0.15))
    }

    /// A stepped pyramid islet with a cave arch on its front face, shared by the three lakes.
    private static func lakeIslet(_ s: inout Scene, rock: C, cap: C, platform: C, arch: C) {
        for x in 2...5 { for z in 2...5 { block(&s, x, 1, z, top: platform, side: rock) } }
        for x in 2...5 { for z in 2...4 { for y in 2...4 {
            block(&s, x, y, z, top: y == 4 ? cap : rock, side: rock.mixed(with: .white, y == 3 ? 0.08 : 0))
        } } }
        for x in 3...4 { for z in 2...3 { for y in 5...6 { block(&s, x, y, z, top: cap, side: rock) } } }
        for x in 3...4 { for y in 2...3 { s.add(x, y, 4, arch.mixed(with: .black, 0.3), left: arch.mixed(with: .black, 0.55), right: arch.mixed(with: .black, 0.55)) } }
        for x in [2, 5] { for y in 2...3 { block(&s, x, y, 4, top: rock.mixed(with: .white, 0.12), side: rock.mixed(with: .white, 0.1)) } }
    }

    /// Lake Acuity: a bright blue lake edged with snow, a pink-brown stepped islet capped with snow and a cave arch, two snowy firs.
    static func lakeAcuityLore(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ x, z in x == 0 || z == 0 ? 2 : 1 }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x2E86F0)) : rgb(0xF4F8FF).mixed(with: rgb(0xD8E6F4), h(x, z, 301))
        }, side: rgb(0xB4C8DE))
        lakeIslet(&s, rock: rgb(0xA8736A), cap: rgb(0xF6FAFF), platform: rgb(0x8A6254), arch: rgb(0x2A1A24))
        sinnohFir(&s, 0, 2, 2, rgb(0x2E7A5A), tall: 2, snow: true)
        sinnohFir(&s, 2, 0, 2, rgb(0x2A7054), tall: 2, snow: true)
        sinnohFir(&s, 0, 5, 2, rgb(0x2E7A5A), tall: 0, snow: true)
        s.draw(&canvas)
        canvas.outline(rgb(0x1C2A44))
    }

    /// Lake Verity: a calm blue lake ringed by dense dark forest, a terracotta stepped islet with a cave arch, a patch of bright tall grass on the shore.
    static func lakeVerityLore(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ x, z in x == 0 || z == 0 || (x >= 6 && z >= 5 && x + z >= 12) ? 2 : 1 }, top: { x, z, y in
            if y == 0 { return water(x, z, phase, rgb(0x3E96E4)) }
            if x >= 6 && z >= 5 { return rgb(0x7ADC44) }
            return rgb(0x2E7A38).mixed(with: rgb(0x246A30), h(x, z, 303))
        }, side: rgb(0x6A4A2C))
        lakeIslet(&s, rock: rgb(0xC8703A), cap: rgb(0xE8A060), platform: rgb(0xA05A34), arch: rgb(0x2A1410))
        let leaf = rgb(0x1F6A30)
        for x in 0...7 { for z in 0...7 where (x == 0 || z == 0) && (x + z).isMultiple(of: 2) {
            sinnohFir(&s, x, z, 2, leaf.mixed(with: rgb(0x2E8A3E), h(x, z, 305)), tall: 1)
        } }
        for (x, z) in [(6, 6), (7, 6), (7, 5)] { s.add(x, 2, z, rgb(0x8AEC50)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x10301A))
    }

    /// Lake Valor: a dark violet lake under black firs, a sand-ocre stepped islet with a red-brown platform and a black cave arch.
    static func lakeValorLore(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ x, z in x == 0 || z == 0 ? 2 : 1 }, top: { x, z, y in
            y == 0 ? water(x, z, phase, rgb(0x3A3A8A)) : rgb(0x1A3A2A).mixed(with: rgb(0x12281E), h(x, z, 307))
        }, side: rgb(0x3A2A24))
        lakeIslet(&s, rock: rgb(0xC0A468), cap: rgb(0xF0DC9C), platform: rgb(0xB0583C), arch: rgb(0x0A0810))
        let leaf = rgb(0x123A26)
        for x in 0...7 { for z in 0...7 where (x == 0 || z == 0) && (x + z).isMultiple(of: 2) {
            sinnohFir(&s, x, z, 2, leaf.mixed(with: rgb(0x1E5636), h(x, z, 309)), tall: 2)
        } }
        s.draw(&canvas)
        canvas.outline(rgb(0x080C14))
    }

    /// Fullmoon Island: a round clearing of grass shut in by a crown of dark firs, orange and pale blue flowers, a small pond, a pale halo at its heart.
    static func fullmoonIslandLore(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        func inClearing(_ x: Int, _ z: Int) -> Bool { pow(Double(x) - 3.5, 2) + pow(Double(z) - 3.5, 2) <= 13.2 }
        let pond: Set<[Int]> = [[2, 4], [2, 5], [3, 5]]
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            if pond.contains([x, z]) { return water(x, z, phase, rgb(0x4AA0E8)) }
            return inClearing(x, z) ? rgb(0x84D060).mixed(with: rgb(0x6CBC52), h(x, z, 311)) : rgb(0x2C6A34).mixed(with: rgb(0x245A2C), h(x, z, 311))
        }, side: rgb(0x5A4A2C))
        for (x, z) in [(2, 1), (1, 3), (5, 2), (6, 5), (4, 6), (5, 1), (1, 2)] { s.add(x, 1, z, rgb(0xFF8A2A)) }
        for (x, z) in [(1, 4), (5, 6), (4, 1), (6, 3), (3, 2)] { s.add(x, 1, z, rgb(0x9CCBFF)) }
        s.add(3, 1, 3, rgb(0xFFF4C0), glow: true)
        let leaf = rgb(0x1E5A2C)
        for x in 0...7 { for z in 0...7 where !inClearing(x, z) && x + z < 10 && (x + z).isMultiple(of: 2) {
            sinnohFir(&s, x, z, 1, leaf.mixed(with: rgb(0x2E8A3E), h(x, z, 313)), tall: 2)
        } }
        s.draw(&canvas)
        canvas.outline(rgb(0x0E2A14))
        let (hx, hy) = s.point(3.5, 3.5, 2)
        canvas.ellipse(hx, hy - 2, 4.5, 3.4, rgb(0xFFF8D0), flat: true)
        canvas.ellipse(hx, hy - 2, 2.6, 2, .white, flat: true)
        for (dx, dy) in [(-7.0, -2.0), (7.0, -5.0), (-3.0, -9.0), (4.0, 1.0)] { EggDesigns.light(&canvas, hx + dx, hy + dy, rgb(0xFFF8D0), behind: false) }
    }

    /// New Moon Island: a bowl of brown-red rock with stepped walls and pale edges, a very dark floor, a few mauve boulders, black firs on the rim and a little black mist.
    static func newmoonIslandLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 42
        let wall = { (x: Int, z: Int) -> Int in
            if x == 0 || z == 0 { return 5 }
            if (x == 1 && z <= 3) || (z == 1 && x <= 3) { return 3 }
            if (x == 7 && z <= 3) || (z == 7 && x <= 3) { return 3 }
            return 1
        }
        for x in 0..<8 { for z in 0..<8 {
            let hgt = wall(x, z)
            for y in 0..<hgt {
                let strata = rgb(0x8A4634).mixed(with: rgb(0x6A3428), (y.isMultiple(of: 2) ? 0.0 : 0.35) + h(x, z, 315) * 0.15)
                if y == hgt - 1 {
                    block(&s, x, y, z, top: hgt == 1 ? rgb(0x30242C).mixed(with: rgb(0x241A22), h(x, z, 317)) : rgb(0xC48A5C), side: strata)
                } else {
                    block(&s, x, y, z, top: strata, side: strata)
                }
            }
        } }
        let mauve = rgb(0x8A6A9C)
        for (x, z, hgt) in [(2, 4, 1), (5, 5, 2), (6, 2, 2), (1, 5, 2), (4, 6, 1)] {
            for y in 1...hgt { block(&s, x, y, z, top: mauve.mixed(with: .white, 0.15), side: mauve) }
        }
        let leaf = rgb(0x0C2218)
        for (x, z, base) in [(0, 3, 5), (3, 0, 5), (0, 6, 5), (6, 0, 5), (7, 2, 3), (2, 7, 3)] {
            sinnohFir(&s, x, z, base, leaf, tall: 1)
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x120A14))
        for (cx, cy, rx) in [(26.0, 50.0, 4.0), (41.0, 51.0, 3.5), (33.0, 54.0, 3.0)] { canvas.ellipse(cx, cy, rx, 1.6, rgb(0x26192E), flat: true) }
    }

    /// Iron Island: a red-orange layered cliff plateau in the sea, a log cabin with a pointed blue roof and a green door, a big boulder, a grey metal stairway up its side.
    static func ironIslandLore(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 42
        for x in 0..<8 { for z in 0..<8 {
            guard (1...6).contains(x) && (1...6).contains(z) else {
                block(&s, x, 0, z, top: water(x, z, phase, rgb(0x3E7AD0)), side: rgb(0x2A5AA8))
                continue
            }
            let hgt = (x == 1 || z == 1) ? 5 : 4
            for y in 0..<hgt {
                let strata = [rgb(0xC85E2A), rgb(0xE07C3C), rgb(0xA84A22)][y % 3].mixed(with: .black, h(x, z, 319) * 0.1)
                let floor = rgb(0x9A6A50).mixed(with: rgb(0x846048), h(x, z, 321))
                block(&s, x, y, z, top: y == hgt - 1 ? (hgt == 5 ? rgb(0xEAA060) : floor) : strata, side: strata)
            }
        } }
        let log = rgb(0xB89A44)
        for x in 2...4 { for z in 2...3 { for y in 4...5 {
            block(&s, x, y, z, top: log, side: log)
        } } }
        s.add(3, 4, 3, log, left: rgb(0x2EA040), right: log.mixed(with: .black, 0.38))
        s.add(3, 5, 3, log, left: rgb(0x2EA040), right: log.mixed(with: .black, 0.38))
        s.add(4, 4, 2, log, left: log.mixed(with: .black, 0.2), right: rgb(0xA8D8A0))
        let roof = rgb(0x3A5ACC)
        for x in 2...4 { for z in 2...3 { block(&s, x, 6, z, top: roof, side: roof) } }
        for z in 2...3 { block(&s, 3, 7, z, top: rgb(0x5A7AE0), side: roof) }
        for (x, y, z) in [(5, 4, 4), (5, 4, 5), (5, 5, 4)] { block(&s, x, y, z, top: rgb(0xA8826A), side: rgb(0x86624E)) }
        block(&s, 4, 4, 5, top: rgb(0xA8826A), side: rgb(0x86624E))
        for z in 3...5 { for y in 1...(6 - z) { block(&s, 7, y, z, top: rgb(0xC8D0DC), side: rgb(0xA0A8B8)) } }
        s.draw(&canvas)
        canvas.outline(rgb(0x2A1418))
    }
}
