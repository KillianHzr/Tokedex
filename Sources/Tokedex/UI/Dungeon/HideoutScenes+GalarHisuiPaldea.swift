import Foundation

extension DungeonSprites {
    private static func starShape(_ cx: Double, _ cy: Double, _ r: Double) -> [(Double, Double)] {
        (0..<10).map { k in
            let a = -Double.pi / 2 + Double(k) * Double.pi / 5
            let rr = k.isMultiple(of: 2) ? r : r * 0.45
            return (cx + cos(a) * rr, cy + sin(a) * rr)
        }
    }

    /// Macro Cosmos's Shehroz Tower: a sea-green tower tapering like the Eiffel Tower, its tiers of fins jutting out in points,
    /// a big grey-blue glass disc lying flat on top.
    static func roseTower(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 50
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            (x >= 7 || z >= 7) && h(x, z, 401) > 0.3 ? rgb(0x3F8A4A) : rgb(0x8A93A0).mixed(with: rgb(0x78818E), h(x, z, 402))
        }, side: rgb(0x4E5660))
        let fin = rgb(0x5FD8BC), core = rgb(0x2E9C8E), glass = rgb(0x6E8CB0)
        let tiers: [(ClosedRange<Int>, ClosedRange<Int>)] = [(1...6, 3...4), (2...5, 3...4), (2...5, 3...4), (3...4, 3...4)]
        var y = 1
        var spikes: [(Double, Double, Double, Double)] = []
        for (k, (finRange, coreRange)) in tiers.enumerated() {
            for x in finRange { for z in finRange { s.add(x, y, z, fin, left: fin.mixed(with: .black, 0.18), right: fin.mixed(with: .black, 0.4)) } }
            spikes.append((Double(finRange.lowerBound), Double(finRange.upperBound + 1), Double(y), Double(finRange.count)))
            y += 1
            let height = k < 3 ? 3 : 2
            for _ in 0..<height {
                for x in coreRange { for z in coreRange {
                    s.add(x, y, z, core, left: (x + y) % 2 == 0 ? glass : core.mixed(with: .black, 0.2), right: core.mixed(with: .black, 0.42))
                } }
                y += 1
            }
        }
        s.draw(&canvas)
        for (lo, hi, level, width) in spikes {
            let reach = 4 + width / 2
            let (lx, ly) = s.point(lo, hi, level + 0.9), (rx, ry) = s.point(hi, lo, level + 0.9)
            canvas.polygon([(lx, ly - 1.4), (lx - reach, ly - 2.6), (lx + 1, ly + 1.8)], fin, shade: false)
            canvas.polygon([(rx, ry - 1.4), (rx + reach, ry - 2.6), (rx - 1, ry + 1.8)], fin.mixed(with: .black, 0.25), shade: false)
        }
        let (dx, dy) = s.point(3.5, 3.5, Double(y) + 0.4)
        canvas.ellipse(dx, dy + 1.2, 15, 6.4, glass.mixed(with: .black, 0.35), gloss: 0)
        canvas.ellipse(dx, dy, 15, 6.4, glass, gloss: 0.4)
        canvas.ellipse(dx, dy - 0.6, 10, 3.8, glass.mixed(with: .white, 0.3), gloss: 0.2)
        canvas.outline(rgb(0x16303A))
    }

    /// The Team Star camp of Paldea: a corrugated white-blue hangar with orange banners on poles
    /// at the barricaded gate, a tent, barrels, and the Starmobile parked outside on the track.
    static func starCamp(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            if z == 7 { return rgb(0x7A7468).mixed(with: rgb(0x6A645A), h(x, z, 412)) }
            return x + z < 4 || h(x, z, 414) > 0.8 ? rgb(0x58B848) : rgb(0xD8B070).mixed(with: rgb(0xC8A060), h(x, z, 413))
        }, side: rgb(0x6A7280))
        let wall = rgb(0xDCE6F2), pane = rgb(0x9CB4D8)
        for x in 2...5 { for z in 0...2 { for y in 1...3 {
            s.add(x, y, z, wall, left: z == 2 ? (x % 2 == 0 ? pane : wall.mixed(with: .black, 0.18)) : nil, right: x == 5 ? pane.mixed(with: .black, 0.3) : nil)
        } } }
        s.box(2...5, 4...4, 0...2, rgb(0xB4C4DC))
        for step in 0..<2 {
            for x in 0...1 { for z in (1 + step)...(3 - step) {
                s.add(x, 1 + step, z, step == 0 ? rgb(0xF0F0F4) : rgb(0xF08A24))
            } }
        }
        for x in [0, 1, 4, 5, 6, 7] { s.add(x, 1, 6, rgb(0x3A3A44)) }
        s.add(2, 1, 6, rgb(0xF08A24)); s.add(3, 1, 6, rgb(0xF0F0F4))
        s.add(2, 2, 6, rgb(0xF0F0F4)); s.add(3, 2, 6, rgb(0xF08A24))
        s.add(7, 1, 3, rgb(0x6A4A30)); s.add(7, 1, 4, rgb(0x6A4A30)); s.add(6, 1, 3, rgb(0x6A4A30))
        s.box(3...5, 1...1, 7...7, rgb(0xF08A24))
        s.box(4...5, 2...2, 7...7, rgb(0xFFF4E0))
        s.draw(&canvas)
        for (px, pz) in [(1.5, 6.5), (4.5, 6.5)] {
            let (bx, by) = s.point(px, pz, 1)
            canvas.line(bx, by, bx, by - 13, width: 1, rgb(0x2E2E38))
            canvas.polygon([(bx + 0.5, by - 13), (bx + 6, by - 12), (bx + 6, by - 6), (bx + 0.5, by - 5)], rgb(0xF4A828), shade: false)
            canvas.polygon(starShape(bx + 3.2, by - 9, 1.8), rgb(0xFFF4C0), shade: false)
        }
        let (wx, wy) = s.point(4.5, 7.5, 1)
        for dx in [-3.5, 3.5] { canvas.ball(wx + dx, wy + 0.8, 1.5, rgb(0x20202A), gloss: 0) }
        canvas.polygon(starShape(wx, wy - 2.5, 1.8), rgb(0xE6B81C), shade: false)
        canvas.outline(rgb(0x1A1E2C))
    }

    /// The Miss Fortunes' camp on the Golden Lowlands: golden grass under autumn leaves, a pine, a bamboo and a blossoming
    /// plum for the three sisters, the stolen Wall Fragment standing in the middle and a small campfire.
    static func missFortunesCamp(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            let r = h(x, z, 421)
            if r > 0.8 { return rgb(0xE08A3A) }
            if r > 0.66 { return rgb(0xE8A0B0) }
            return rgb(0xD8A038).mixed(with: rgb(0xC48E2C), r)
        }, side: rgb(0x8A6A2A))
        for (x, y, z, c) in [(0, 1, 2, 0xC8632E), (0, 1, 3, 0xE0A030), (2, 1, 7, 0xC8632E), (6, 1, 0, 0xE8A0B0), (7, 1, 4, 0xE0A030), (7, 1, 6, 0xC8632E)] { s.add(x, y, z, rgb(c)) }
        for y in 1...2 { s.add(1, y, 4, rgb(0x6A4A2A)) }
        for dx in -1...1 { for dz in -1...1 { s.add(1 + dx, 3, 4 + dz, rgb(0x2E6A3A)) } }
        for (dx, dz) in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)] { s.add(1 + dx, 4, 4 + dz, rgb(0x2E6A3A)) }
        s.add(1, 5, 4, rgb(0x3E8A48)); s.add(1, 6, 4, rgb(0x4E9A56))
        for (x, z) in [(1, 0), (3, 0), (2, 1)] {
            for y in 1...7 { s.add(x, y, z, y % 3 == 0 ? rgb(0x4E7A28) : rgb(0x9CCB5A), left: y % 3 == 0 ? nil : rgb(0x7FB048), right: y % 3 == 0 ? nil : rgb(0x5E8C34)) }
            s.add(x, 8, z, rgb(0xB8DC70))
        }
        for y in 1...3 { s.add(6, y, 2, rgb(0x6A4A2A)) }
        for dx in -1...1 { for dz in -1...1 { s.add(6 + dx, 4, 2 + dz, rgb(0xF2A0BC)) } }
        for (dx, dz) in [(0, 0), (1, 0), (0, 1), (-1, 0), (0, -1)] { s.add(6 + dx, 5, 2 + dz, rgb(0xFFD0DE)) }
        s.box(3...4, 1...3, 4...4, rgb(0xB4B4C0))
        for (x, z) in [(5, 6), (6, 6), (5, 7), (6, 7)] where !(x == 5 && z == 6) { s.add(x, 1, z, rgb(0x3A3A3A)) }
        s.draw(&canvas)
        let (gx, gy) = s.point(3.5, 5, 2)
        let carve = rgb(0x3A3A48)
        canvas.line(gx - 4, gy - 3.5, gx + 4, gy - 3.5, width: 1.1, carve)
        canvas.line(gx - 4, gy - 1, gx + 4, gy - 1, width: 1.1, carve)
        canvas.line(gx - 4, gy + 1.5, gx + 2, gy + 1.5, width: 1.1, carve)
        canvas.line(gx, gy - 4.5, gx, gy + 2.5, width: 1.1, carve)
        let (fx, fy) = s.point(5.5, 6.5, 1)
        canvas.polygon([(fx, fy - 6), (fx + 2.4, fy - 1.5), (fx + 1.2, fy + 0.8), (fx - 1.2, fy + 0.8), (fx - 2.4, fy - 1.5)], rgb(0xFF7A1E), shade: false)
        canvas.polygon([(fx, fy - 3), (fx + 1.1, fy - 0.6), (fx, fy + 0.6), (fx - 1.1, fy - 0.6)], rgb(0xFFE27A), shade: false)
        canvas.outline(rgb(0x3A2A12))
    }
}
