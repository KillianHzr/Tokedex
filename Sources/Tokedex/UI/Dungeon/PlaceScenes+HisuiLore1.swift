import Foundation

extension DungeonSprites {
    private static func hisuiSet(_ s: inout Scene, _ x: Int, _ y: Int, _ z: Int, _ c: C) {
        if (0..<8).contains(x), (0..<8).contains(z) { s.add(x, y, z, c) }
    }

    private static func hisuiPrism(_ s: Scene, _ canvas: inout EggCanvas, _ x0: Double, _ x1: Double, _ z0: Double, _ z1: Double,
                                   _ y0: Double, _ y1: Double, _ c: C) {
        let back = s.point(x0, z0, y1), right = s.point(x1, z0, y1), front = s.point(x1, z1, y1), left = s.point(x0, z1, y1)
        let frontLow = s.point(x1, z1, y0), leftLow = s.point(x0, z1, y0), rightLow = s.point(x1, z0, y0)
        poly(&canvas, [left, front, frontLow, leftLow], c.mixed(with: .black, 0.2))
        poly(&canvas, [front, right, rightLow, frontLow], c.mixed(with: .black, 0.38))
        poly(&canvas, [back, right, front, left], c.mixed(with: .white, 0.1))
    }

    /// A slender pine: a trunk, then tiers of plus-shaped crowns that narrow to a tip.
    private static func hisuiPine(_ s: inout Scene, _ x: Int, _ z: Int, from y0: Int, trunk: Int, tiers: Int,
                                  bark: C, crown: C, tipTop: C? = nil) {
        for y in y0..<(y0 + trunk) { hisuiSet(&s, x, y, z, bark) }
        var y = y0 + trunk
        for tier in 0..<tiers {
            let c = crown.mixed(with: .white, 0.06 * Double(tier))
            hisuiSet(&s, x, y, z, c)
            for (dx, dz) in [(1, 0), (-1, 0), (0, 1), (0, -1)] { hisuiSet(&s, x + dx, y, z + dz, c) }
            hisuiSet(&s, x, y + 1, z, c)
            y += 2
        }
        hisuiSet(&s, x, y - 1, z, tipTop ?? crown.mixed(with: .white, 0.2))
    }

    /// Obsidian Fieldlands: soft green rolling meadow, two tall layered pines, a mossy rock outcrop and an earth cliff
    /// with a thick rock arch over a turquoise pool.
    static func obsidianFieldlandsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let grass = rgb(0x9CB846), earth = rgb(0x6A5A46)
        func cliff(_ x: Int, _ z: Int) -> Bool { z <= 1 && x <= 5 }
        func pool(_ x: Int, _ z: Int) -> Bool { (1...4).contains(x) && (2...4).contains(z) }
        func ground(_ x: Int, _ z: Int) -> Int {
            if cliff(x, z) { return 5 }
            if pool(x, z) { return 1 }
            return 2 + (sin(Double(x) * 0.9 + Double(z) * 0.7) > 0.7 ? 1 : 0)
        }
        for x in 0..<8 {
            for z in 0..<8 {
                let top = ground(x, z)
                for y in 0..<top {
                    let tunnel = cliff(x, z) && (2...3).contains(x)
                    if tunnel, (1...2).contains(y) { continue }
                    let isTop = y == top - 1
                    if (pool(x, z) && isTop) || (tunnel && y == 0) {
                        s.add(x, y, z, water(x, z, 0, rgb(0x6EC8B8)))
                    } else if isTop {
                        let c = grass.mixed(with: rgb(0xC0D060), h(x, z, 401) * 0.6).mixed(with: rgb(0x5E8A38), h(x, z, 402) * 0.35)
                        s.add(x, y, z, c, left: earth.mixed(with: grass, 0.25), right: earth.mixed(with: .black, 0.25))
                    } else {
                        s.add(x, y, z, earth.mixed(with: .black, h(x, z + y, 403) * 0.12))
                    }
                }
            }
        }
        for (x, z) in [(3, 6), (4, 6), (4, 7)] {
            let top = ground(x, z)
            s.add(x, top, z, rgb(0x7A7A68))
            if (x, z) != (4, 7) { s.add(x, top + 1, z, rgb(0x6E8A58)) }
        }
        hisuiPine(&s, 7, 2, from: ground(7, 2), trunk: 2, tiers: 3, bark: rgb(0x8A5A3C), crown: rgb(0x4E8A6A))
        hisuiPine(&s, 0, 5, from: ground(0, 5), trunk: 2, tiers: 3, bark: rgb(0x8A5A3C), crown: rgb(0x4E8A6A))
        s.draw(&canvas)
        canvas.outline(rgb(0x24382A))
    }

    /// Crimson Mirelands: the Bogbound Marsh Stadium card, mauve-grey mud with wide lilac pools, bare black trunks and a
    /// fallen log across a pool.
    static func crimsonMirelandsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let mud = rgb(0x6E5E5E), pool = rgb(0xA690B4)
        func isPool(_ x: Int, _ z: Int) -> Bool { (x >= 2 && z >= 3) || (x >= 3 && x <= 6 && z <= 1) }
        for x in 0..<8 {
            for z in 0..<8 {
                if isPool(x, z) {
                    let rim = !isPool(x - 1, z) || !isPool(x, z - 1)
                    s.add(x, 0, z, rim ? rgb(0xD8E0D0) : water(x, z, 0, pool).mixed(with: rgb(0xD0C0DC), h(x, z, 411) * 0.5),
                          left: pool.mixed(with: .black, 0.2), right: pool.mixed(with: .black, 0.35))
                } else {
                    let c = mud.mixed(with: rgb(0x8A7A70), h(x, z, 412) * 0.8)
                    s.add(x, 0, z, c)
                    s.add(x, 1, z, c.mixed(with: rgb(0x8A7A80), 0.3))
                }
            }
        }
        let black = rgb(0x2A2428)
        for (x, z, hgt, branch) in [(0, 2, 6, 1), (6, 2, 5, -1), (1, 6, 5, 1)] {
            for y in 2..<(2 + hgt) { s.add(x, y, z, black) }
            hisuiSet(&s, x + branch, 2 + hgt - 2, z, black)
            hisuiSet(&s, x - branch, 2 + hgt - 3, z, black)
        }
        for x in 3...6 { s.add(x, 1, 5, black) }
        s.add(7, 2, 5, black)
        for (x, z) in [(1, 1), (7, 1)] {
            s.add(x, 2, z, rgb(0x9A98A4))
            hisuiSet(&s, x + 1, 2, z, rgb(0x8A8894))
        }
        for (x, z) in [(2, 1), (0, 4), (1, 3), (7, 3), (0, 7), (7, 7)] where !isPool(x, z) { s.add(x, 2, z, rgb(0xC0705A)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E1620))
    }

    /// Cobalt Coastlands: a crescent of pale sand edged with beach grass, a bleached dead tree, a deep blue sea,
    /// a banded brown cliff and a rock arch out in the waves.
    static func cobaltCoastlandsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        func sea(_ x: Int, _ z: Int) -> Bool { x >= 2 && (z <= 3 || (z <= 4 && x >= 4) || (z <= 5 && x >= 5)) }
        func cliff(_ x: Int, _ z: Int) -> Bool { x <= 1 && (1...5).contains(z) }
        for x in 0..<8 {
            for z in 0..<8 {
                if cliff(x, z) {
                    let hgt = 7 - z + (x == 0 ? 1 : 0) - (z > 3 ? 0 : 0)
                    for y in 0..<hgt {
                        let band: C = y == 2 || y == hgt - 1 ? rgb(0x5E8A44) : rgb(0x6A5A4A)
                        s.add(x, y, z, band.mixed(with: .black, h(x, z + y, 421) * 0.1))
                    }
                } else if sea(x, z) {
                    s.add(x, 0, z, water(x, z, 0.6, rgb(0x2E78C8)).mixed(with: rgb(0x80B8F0), h(x, z, 422) * 0.3))
                } else {
                    let grassStrip = z >= 6 || (x >= 6 && z >= 5)
                    let sand = rgb(0xF0DC98).mixed(with: rgb(0xD8C070), h(x, z, 423) * 0.5)
                    s.add(x, 0, z, sand)
                    s.add(x, 1, z, grassStrip ? rgb(0x90C050).mixed(with: rgb(0x70A040), h(x, z, 424)) : sand,
                          left: grassStrip ? nil : rgb(0xD8C070), right: grassStrip ? nil : rgb(0xB8A058))
                }
            }
        }
        let bone = rgb(0xF0ECE4)
        for y in 2...7 { s.add(5, y, 6, bone) }
        for (dx, dz, y) in [(1, 0, 4), (2, 0, 5), (-1, 0, 6), (-2, 0, 7), (0, -1, 5), (0, -2, 6)] { hisuiSet(&s, 5 + dx, y, 6 + dz, bone) }
        let rock = rgb(0x7A8090)
        for y in 1...3 { s.add(4, y, 1, rock); s.add(7, y, 1, rock) }
        for x in 4...7 { s.add(x, 4, 1, rock); s.add(x, 5, 1, rock.mixed(with: .white, 0.1)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x14304A))
    }

    /// Coronet Highlands: four fluted stone columns carrying a slotted lintel, scattered slabs and a fallen column drum
    /// on olive turf, conifers behind, everything in warm dusk stone.
    static func coronetHighlandsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let stone = rgb(0xB08A5E), light = rgb(0xD8B488), turf = rgb(0x6E7A3A)
        let slabs: Set<[Int]> = [[2, 5], [3, 5], [3, 6], [5, 6], [6, 6], [6, 5], [1, 4]]
        for x in 0..<8 {
            for z in 0..<8 {
                let c = slabs.contains([x, z]) ? rgb(0xC8A070).mixed(with: rgb(0xD8B488), h(x, z, 431)) : turf.mixed(with: rgb(0x5E6A30), h(x, z, 432))
                s.add(x, 0, z, c, left: rgb(0x5A5A2C), right: rgb(0x40421E))
            }
        }
        for (x, z, trunk) in [(1, 0, 5), (4, 0, 6), (7, 0, 5)] {
            hisuiPine(&s, x, z, from: 1, trunk: trunk, tiers: 1, bark: rgb(0x5A4A32), crown: rgb(0x3E5A38))
        }
        s.draw(&canvas)
        let xs = [0.4, 2.6, 4.8, 7.0], z0 = 3.0
        for x in xs {
            hisuiPrism(s, &canvas, x - 0.1, x + 0.8, z0 - 0.1, z0 + 0.8, 0.9, 1.5, light.mixed(with: stone, 0.4))
            hisuiPrism(s, &canvas, x, x + 0.7, z0, z0 + 0.7, 1.5, 5.4, stone)
            hisuiPrism(s, &canvas, x - 0.1, x + 0.8, z0 - 0.1, z0 + 0.8, 5.4, 6.0, light.mixed(with: stone, 0.4))
        }
        hisuiPrism(s, &canvas, 0.0, 7.9, z0 - 0.2, z0 + 0.9, 6.0, 7.3, light.mixed(with: stone, 0.55))
        for x in [1.4, 3.8, 6.2] {
            for dx in [-0.3, 0, 0.3] {
                let (px, py) = s.point(x + dx, z0 + 0.9, 6.7)
                canvas.line(px, py - 0.8, px, py + 0.8, width: 0.7, rgb(0x3A2616))
            }
        }
        for dz in [0.15, 0.5, 0.85] {
            for x in xs {
                let (px, py) = s.point(x + 0.35, z0 + dz * 0.9, 3.0)
                canvas.line(px - 0.5 * (dz - 0.5), py - 6, px - 0.5 * (dz - 0.5), py + 6, width: 0.5, stone.mixed(with: .black, 0.25))
            }
        }
        var front = Scene()
        front.base = s.base
        for x in 3...5 { front.add(x, 1, 5, stone.mixed(with: light, 0.2)) }
        for (x, z) in [(0, 6), (7, 4)] { front.add(x, 1, z, rgb(0x9A7A50)) }
        front.draw(&canvas)
        canvas.outline(rgb(0x3A2418))
    }

    /// Alabaster Icelands: a white snow valley with blue-grey shadows and frosted beige grass, snow-laden dark firs,
    /// a striped brown rock, a path running up to the peaks and a few falling flakes.
    static func alabasterIcelandsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let snow = rgb(0xEEF0F4), shade = rgb(0xB8C4D8), frost = rgb(0xC8BCA0)
        func ground(_ x: Int, _ z: Int) -> Int {
            if x + z <= 2 { return 6 - (x + z) }
            if abs(x - z) >= 3 { return 3 + max(0, (9 - (x + z)) / 3) }
            return 1 + (x + z <= 4 ? 1 : 0)
        }
        for x in 0..<8 {
            for z in 0..<8 {
                let top = ground(x, z)
                let path = abs(x - z) <= 1 && x + z >= 3
                let high = x + z <= 2 || abs(x - z) >= 3
                for y in 0..<top {
                    if y == top - 1 {
                        let c: C
                        if path { c = rgb(0xCDBFA4) } else if high { c = y >= 4 || h(x, z, 441) > 0.4 ? snow : rgb(0x8A7A70) } else { c = h(x, z, 442) > 0.6 ? frost : snow.mixed(with: shade, 0.35 + h(x, z, 443) * 0.4) }
                        s.add(x, y, z, c, left: shade.mixed(with: .black, 0.1), right: shade.mixed(with: rgb(0x607090), 0.5))
                    } else if high {
                        s.add(x, y, z, y % 2 == 0 ? rgb(0x7A6A60) : rgb(0x6A5C58))
                    } else {
                        s.add(x, y, z, shade)
                    }
                }
            }
        }
        let fir = rgb(0x2E4A5A), snowCap = rgb(0xF4F8FF)
        for (x, z) in [(1, 4), (5, 2)] {
            let g = ground(x, z)
            s.add(x, g, z, rgb(0x5A4A3A))
            for (tier, y) in [g + 1, g + 3].enumerated() {
                s.add(x, y, z, tier == 0 ? fir : fir.mixed(with: snowCap, 0.15))
                for (dx, dz) in [(1, 0), (-1, 0), (0, 1), (0, -1)] { hisuiSet(&s, x + dx, y, z + dz, dx + dz > 0 ? fir : snowCap.mixed(with: shade, 0.3)) }
                s.add(x, y + 1, z, snowCap.mixed(with: shade, 0.2))
            }
            s.add(x, g + 5, z, snowCap)
        }
        for (x, z) in [(4, 6), (3, 6)] {
            let g = ground(x, z)
            s.add(x, g, z, rgb(0x7A6A60))
            s.add(x, g + 1, z, rgb(0x6A5C58))
            s.add(x, g + 2, z, snowCap)
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x2A3A52))
        for i in 0..<9 { canvas.ball(4 + h(i, 0, 444) * 56, 4 + h(i, 1, 444) * 40, 0.9, rgb(0xFFFFFF), gloss: 0) }
    }
}
