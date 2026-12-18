import Foundation

extension DungeonSprites {
    private static func column(_ s: inout Scene, _ x: Int, _ z: Int, _ y0: Int, _ y1: Int, top: C, side: C) {
        guard (0..<8).contains(x), (0..<8).contains(z), y0 < y1 else { return }
        for y in y0..<y1 {
            s.add(x, y, z, y == y1 - 1 ? top : side, left: side.mixed(with: .black, 0.2), right: side.mixed(with: .black, 0.38))
        }
    }

    private static func conifer(_ s: inout Scene, _ x: Int, _ z: Int, _ y: Int, tall: Int = 1, _ c: C) {
        s.add(x, y, z, rgb(0x6A4424))
        for k in 0..<(tall + 2) { s.add(x, y + 1 + k, z, c.mixed(with: .white, 0.07 * Double(k))) }
    }

    private static func swirl(_ canvas: inout EggCanvas, _ x: Double, _ y: Double, _ r: Double, _ sea: C) {
        let light = rgb(0xFFFFFF), mid = rgb(0xB4DCFF)
        for arm in 0..<2 {
            var a = Double(arm) * Double.pi
            var rad = 0.8
            while rad < r {
                let px = Int((x + cos(a) * rad).rounded()), py = Int((y + sin(a) * rad * 0.5).rounded())
                canvas.set(px, py, rad < r * 0.7 ? light : mid)
                a += 0.45 / rad
                rad += 0.07
            }
        }
    }

    /// Mirage Island: a rose-brown plateau ringed by sand, two conifer groves, a berry field, plank stairs and red flowers, three whirlpools around it.
    static func mirageIslandLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 34
        let sea = rgb(0x3A8AD8)
        for x in 0..<8 {
            for z in 0..<8 {
                let dx = abs(Double(x) - 3.5), dz = abs(Double(z) - 3.5)
                if (2...5).contains(x) && (2...5).contains(z) {
                    let stairs = z == 5 && (3...4).contains(x)
                    column(&s, x, z, 0, stairs ? 3 : 4, top: stairs ? rgb(0xB8864E) : rgb(0x76C49C).mixed(with: rgb(0x5FB088), h(x, z, 301)), side: rgb(0xA8705E))
                } else if (1...6).contains(x) && (1...6).contains(z) && dx + dz <= 5 {
                    column(&s, x, z, 0, 2, top: z == 6 && (3...4).contains(x) ? rgb(0xB8864E) : rgb(0xF0DCA0).mixed(with: rgb(0xDCC680), h(x, z, 303)), side: rgb(0xC8AE78))
                } else {
                    column(&s, x, z, 0, 1, top: water(x, z, 0, sea), side: rgb(0x2A5AA0))
                }
            }
        }
        for (x, z) in [(2, 2), (2, 3), (5, 4), (5, 5)] { conifer(&s, x, z, 4, tall: 0, rgb(0x1F6A3A)) }
        for x in 4...5 { for z in 2...3 { s.add(x, 4, z, (x + z).isMultiple(of: 2) ? rgb(0x2F8A3E) : rgb(0x3F9E4A)) } }
        s.draw(&canvas)
        canvas.outline(rgb(0x14304A))
        for (x, z) in [(2.4, 4.4), (3.3, 4.7), (2.7, 5.2)] {
            let (fx, fy) = s.point(x, z, 4)
            canvas.set(Int(fx), Int(fy), rgb(0xE23C4C))
            canvas.set(Int(fx), Int(fy) + 1, rgb(0x2F8A3E))
        }
        for x in 4...5 { for z in 2...3 where (x + z).isMultiple(of: 2) {
            let (bx, by) = s.point(Double(x) + 0.5, Double(z) + 0.5, 5)
            canvas.set(Int(bx), Int(by), rgb(0xE8708A))
        } }
        for (x, y) in [(14.0, 46.0), (50.0, 46.0), (32.0, 58.0)] { swirl(&canvas, x, y, 5.5, sea) }
    }

    /// Southern Island: a tender-grass clearing in a canyon of brown cliff terraces, a waterfall pouring into a river on each side, conifers, red rocks and a square of bare earth.
    static func southernIslandLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let river: Set<[Int]> = [[5, 1], [5, 2], [5, 3], [6, 3], [7, 3], [1, 5], [2, 5], [3, 5], [3, 6], [3, 7]]
        for x in 0..<8 {
            for z in 0..<8 {
                let m = min(x, z)
                if river.contains([x, z]) {
                    column(&s, x, z, 0, 1, top: water(x, z, 0, rgb(0x2E78D0)), side: rgb(0x1E4E96))
                } else if m == 0 {
                    let fall = (x == 5 && z == 0) || (x == 0 && z == 5)
                    for y in 0..<6 {
                        s.add(x, y, z, y == 5 ? rgb(0xB08558) : rgb(0x9A6A44),
                              left: fall && z == 0 ? rgb(0xEAF8FF) : nil, right: fall && x == 0 ? rgb(0xDCEEFA) : nil)
                    }
                } else if m == 1 {
                    column(&s, x, z, 0, 4, top: rgb(0x8ED65A).mixed(with: rgb(0x78C24A), h(x, z, 305)), side: rgb(0x8E6240))
                } else if (4...5).contains(x) && (4...5).contains(z) {
                    column(&s, x, z, 0, 2, top: rgb(0xD8B67C), side: rgb(0x8E6240))
                } else {
                    column(&s, x, z, 0, 2, top: rgb(0x9CE066).mixed(with: rgb(0x84CC52), h(x, z, 307)), side: rgb(0x8E6240))
                }
            }
        }
        for (x, z, y) in [(4, 1, 4), (1, 4, 4), (6, 4, 2), (4, 6, 2), (2, 1, 4)] { conifer(&s, x, z, y, tall: 2, rgb(0x1F5A36)) }
        for (x, z) in [(6, 2), (2, 6), (7, 2)] { column(&s, x, z, 2, 3, top: rgb(0xA05A48), side: rgb(0x8A4A3C)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x14301E))
    }

    /// Birth Island: a three-terrace pyramid of rose-brown rock under grass, a grey stepped stone area with a small black triangle at its heart, dark pines either side, and a wooden jetty to a red-roofed landing.
    static func birthIslandLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let sea = rgb(0x3A8AD8)
        for x in 0..<8 {
            for z in 0..<8 {
                let grass = rgb(0x78C458).mixed(with: rgb(0x62B048), h(x, z, 311))
                let rock = rgb(0xA8705E)
                if (2...3).contains(x) && (2...3).contains(z) {
                    column(&s, x, z, 0, 4, top: rgb(0xA6A6B0).mixed(with: rgb(0x8E8E9A), h(x, z, 313)), side: rock)
                } else if (1...4).contains(x) && (1...4).contains(z) {
                    column(&s, x, z, 0, 3, top: x == 4 && (2...3).contains(z) ? rgb(0xA6A6B0) : grass, side: rock)
                } else if x <= 5 && z <= 5 {
                    column(&s, x, z, 0, 2, top: grass, side: rock)
                } else if x >= 6 && z == 2 {
                    column(&s, x, z, 0, x == 7 ? 3 : 2, top: x == 7 ? rgb(0xC8402C) : rgb(0xE0C288), side: x == 7 ? rgb(0xE8E0D0) : rgb(0xB89A5E))
                } else if x == 7 && (z == 1 || z == 3) {
                    column(&s, x, z, 0, 3, top: rgb(0xC8402C), side: rgb(0xE8E0D0))
                } else {
                    column(&s, x, z, 0, 1, top: water(x, z, 0, sea), side: rgb(0x2A5AA0))
                }
            }
        }
        for (x, z) in [(1, 4), (2, 5), (4, 1), (5, 2)] { conifer(&s, x, z, 2, tall: 0, rgb(0x1E5A34)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x14304A))
        let (tx, ty) = s.point(3, 3, 4)
        canvas.polygon([(tx, ty - 5), (tx + 3.5, ty - 0.5), (tx - 3.5, ty - 0.5)], rgb(0x14141C), shade: false)
    }

    /// Faraway Island: a clearing of tall dark grass ringed by dense round trees hung with yellow vines, two blue pools in the tree line, brown rocks, orange flowers and a rose-brown cliff.
    static func farawayIslandLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let pools: Set<[Int]> = [[6, 7], [7, 7], [0, 7], [1, 7]]
        for x in 0..<8 {
            for z in 0..<8 {
                if pools.contains([x, z]) {
                    column(&s, x, z, 0, 2, top: water(x, z, 0, rgb(0x3C8EDC)), side: rgb(0x6A5A3A))
                } else if x >= 5 && z <= 2 {
                    column(&s, x, z, 0, 3 + (x == 7 ? 1 : 0) + (z == 0 ? 1 : 0), top: rgb(0xB87A62), side: rgb(0xA06A52))
                } else {
                    column(&s, x, z, 0, 2, top: rgb(0x4CA044).mixed(with: rgb(0x3A8A3A), h(x, z, 315)), side: rgb(0x6A4A2C))
                }
            }
        }
        for x in 2...5 { for z in 2...5 where (x * 3 + z * 5) % 4 != 0 {
            s.add(x, 2, z, rgb(0x2A7A34)); if h(x, z, 317) > 0.45 { s.add(x, 3, z, rgb(0x1E6A2C)) }
        } }
        for (x, z) in [(0, 0), (2, 0), (4, 0), (0, 2), (0, 3), (7, 3), (7, 5), (0, 6)] where !(x >= 5 && z <= 2) && !pools.contains([x, z]) {
            column(&s, x, z, 2, 4, top: rgb(0x5A4A30), side: rgb(0x5A4A30))
            for (dx, dz) in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)] where (0..<8).contains(x + dx) && (0..<8).contains(z + dz) { s.add(x + dx, 4, z + dz, rgb(0x1A5A32)) }
            s.add(x, 5, z, rgb(0x2A7A44))
            s.add(x, 2, min(7, z + 1), rgb(0xD8C030), left: rgb(0xB8A020), right: rgb(0x9A8418))
            s.add(x, 3, min(7, z + 1), rgb(0xD8C030), left: rgb(0xB8A020), right: rgb(0x9A8418))
        }
        for (x, z) in [(3, 6), (6, 5), (4, 5)] { column(&s, x, z, 2, 3, top: rgb(0x9A7A58), side: rgb(0x7A5A3C)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x10301A))
        for (x, z) in [(3.3, 4.2), (4.5, 3.4), (5.1, 4.8), (2.6, 3.0)] {
            let (fx, fy) = s.point(x, z, 3)
            canvas.set(Int(fx), Int(fy), rgb(0xF08A2A))
        }
    }

    /// Forina: a forest of fat striated brown rock pillars of uneven heights, each capped by a small bright tuft of trees, rising from a dense green forest floor, with a beige rock ledge in the front corner.
    static func forinaLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let ledge: Set<[Int]> = [[6, 6], [7, 6], [6, 7], [7, 7], [5, 7], [7, 5]]
        for x in 0..<8 {
            for z in 0..<8 {
                if ledge.contains([x, z]) {
                    column(&s, x, z, 0, 2, top: rgb(0xD2B88A).mixed(with: rgb(0xBFA478), h(x, z, 319)), side: rgb(0xA88E64))
                } else {
                    column(&s, x, z, 0, 1 + (h(x, z, 320) > 0.55 ? 1 : 0), top: rgb(0x2F9A52).mixed(with: rgb(0x4CB84A), h(x, z, 321)), side: rgb(0x1E5A34))
                }
            }
        }
        let pillars: [(Int, Int, Int, Int)] = [(0, 0, 2, 5), (3, 1, 2, 10), (6, 0, 2, 7), (1, 4, 2, 9), (4, 4, 2, 5), (7, 3, 1, 6), (3, 6, 1, 4)]
        for (px, pz, w, hgt) in pillars {
            for x in px..<min(8, px + w) {
                for z in pz..<min(8, pz + w) {
                    for y in 1...hgt {
                        let dark = (y + x * 2 + z) % 4 == 0
                        let c = dark ? rgb(0x6A5A4A) : rgb(0x9A8670).mixed(with: rgb(0x84705C), h(x + y, z, 323))
                        s.add(x, y, z, c, left: c.mixed(with: .black, 0.3), right: c.mixed(with: .black, 0.48))
                    }
                    s.add(x, hgt + 1, z, rgb(0x46B83C))
                }
            }
            s.add(px + w - 1, hgt + 2, pz + w - 1, rgb(0x78DC54))
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x1C2A1A))
    }

    /// Route 119: a dark-blue river cut by a long plank bridge over a waterfall and its basin, a stepped orange cliff, tall dark grass in front, round blue-green trees, rain lines.
    static func route119Lore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 34
        let deep = rgb(0x244E9C)
        for x in 0..<8 {
            for z in 0..<8 {
                let inRiver = (3...4).contains(z)
                if inRiver {
                    let up = x <= 3
                    column(&s, x, z, 0, up ? 2 : 1, top: water(x, z, 0, deep), side: x == 3 ? rgb(0xEAF8FF) : rgb(0x1A3A78))
                } else if x <= 2 && z <= 1 {
                    let hgt = 3 + (x == 0 ? 2 : x == 1 ? 1 : 0) + (z == 0 ? 1 : 0)
                    column(&s, x, z, 0, hgt, top: rgb(0xD0925E), side: rgb(0xB87A4C))
                } else {
                    column(&s, x, z, 0, z < 3 ? 3 : 2, top: rgb(0x4CA24A).mixed(with: rgb(0x3A8A3E), h(x, z, 321)), side: rgb(0x7A5A38))
                }
            }
        }
        for z in 1...6 { s.add(3, z < 5 ? 3 : 2, z, z.isMultiple(of: 2) ? rgb(0xB88A55) : rgb(0xA27440)) }
        for x in 4...7 { for z in 6...7 { for y in 2...(2 + Int(h(x, z, 323) * 2)) { s.add(x, y, z, rgb(0x1E6A30).mixed(with: rgb(0x2E8A3A), h(x, z, 325))) } } }
        for (x, z) in [(7, 1), (0, 6)] {
            let y0 = z < 3 ? 3 : 2
            column(&s, x, z, y0, y0 + 2, top: rgb(0x5A3A20), side: rgb(0x5A3A20))
            for dx in -1...1 { for dz in -1...1 where (0..<8).contains(x + dx) && (0..<8).contains(z + dz) { s.add(x + dx, y0 + 2, z + dz, rgb(0x2A8A6A)) } }
            s.add(x, y0 + 3, z, rgb(0x3EA886))
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x10301A))
        for i in 0..<14 {
            let age = h(i, 2, 327)
            canvas.line(6 + h(i, 0, 329) * 52, age * 56, 5 + h(i, 0, 329) * 52, age * 56 + 4, width: 1, rgb(0xB8D8F8))
        }
    }
}
