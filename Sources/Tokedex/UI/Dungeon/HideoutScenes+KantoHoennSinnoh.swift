import Foundation

extension DungeonSprites {
    /// One hand-made pixel image (one square per character, a color per character in `palette`, a space paints nothing),
    /// stepped 2:1 along a wall by `slope`.
    private static func pixels(_ canvas: inout EggCanvas, _ rows: [String], _ palette: [Character: C], x: Int, y: Int, slope: Double) {
        for (r, row) in rows.enumerated() {
            for (c, ch) in row.enumerated() { if let color = palette[ch] { canvas.set(x + c + 1, y + r + 1 + Int(slope * Double(c + 1)), color) } }
        }
    }

    /// Team Rocket's Headquarters from the anime: a big grey-mauve building, its tall central block with the red R and a
    /// dish on the roof, stepped wings on each side, a green guard booth and a fence in front on bare ground.
    static func rocketHeadquarters(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let wing = rgb(0x8E82AE), body = rgb(0xCFC8E0), pane = rgb(0x9CC0EC)
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            (3...4).contains(x) && z >= 5 ? rgb(0xCDBE98) : rgb(0x78B462).mixed(with: rgb(0x62A050), h(x, z, 400))
        }, side: rgb(0x6E5A3E))
        for x in 2...5 { for z in 2...4 { for y in 1...7 {
            s.add(x, y, z, body.mixed(with: rgb(0xBDB5D2), h(x + y, z, 401) * 0.5), left: z == 4 && (2...3).contains(y) ? pane : nil)
        } } }
        for x in [0, 1, 6, 7] { for z in 1...4 {
            for y in 1...((x == 1 || x == 6 ? 10 : 7) - max(0, z - 2)) { s.add(x, y, z, wing.mixed(with: rgb(0x7A6E9C), h(x + y, z, 402) * 0.6)) }
        } }
        s.add(1, 1, 6, rgb(0x3E9A58)); s.add(1, 2, 6, rgb(0x2E7A44), left: pane)
        s.draw(&canvas)
        let fence = { (x: Double) in s.point(x, 7.5, 1) }
        canvas.line(fence(0).0, fence(0).1 - 1.5, fence(8).0, fence(8).1 - 1.5, width: 0.8, rgb(0x3E4250))
        for x in stride(from: 0.0, through: 8, by: 1) { canvas.line(fence(x).0, fence(x).1, fence(x).0, fence(x).1 - 2, width: 0.8, rgb(0x3E4250)) }
        let (mx, my) = s.point(4, 3, 8)
        canvas.line(mx, my, mx, my - 3, width: 1, rgb(0x6A6E7A))
        canvas.ellipse(mx, my - 5, 3.6, 2.4, angle: -0.5, rgb(0xE8ECF2), gloss: 0.3)
        let (rx, ry) = s.point(4, 5, 6.8)
        pixels(&canvas, ["XXXXXX.", "XX..XXX", "XX...XX", "XX..XXX", "XXXXXX.", "XX.XXX.", "XX..XXX", "XX...XX", "XX...XX"], ["X": rgb(0xD82830)],
               x: Int(rx) - 4, y: Int(ry) - 1, slope: 0.5)
        canvas.outline(rgb(0x1E1A2E))
    }

    /// Team Magma's Secret Base in Omega Ruby, cut open: a dark red corridor in volcanic rock, rows of glowing orange tubes
    /// along both walls and their light on the dark floor, the small Magma emblem painted on the end wall, lava on the rock.
    static func magmaSecretBase(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let wall = rgb(0x5A2420), rock = rgb(0x4A3028), lava = rgb(0xE8601C)
        let cracks: Set<[Int]> = [[0, 3], [3, 0], [1, 6], [6, 1], [0, 7], [7, 0]]
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0...5 { s.add(x, y, z, wall.mixed(with: rgb(0x40191A), h(x + y, z, 410) * 0.7)) }
                if cracks.contains([x, z]) { s.add(x, 6, z, lava, glow: true) } else { s.add(x, 6, z, rock.mixed(with: rgb(0x382420), h(x, z, 411))) }
                if h(x, z, 412) > 0.6 { s.add(x, 7, z, rock) }
            } else {
                s.add(x, 0, z, rgb(0x241614))
                let edge = min(x, z)
                s.add(x, 1, z, edge == 2 ? rgb(0x7A4220) : edge == 3 ? rgb(0x4E2C1C) : abs(x - z) <= 1 ? rgb(0x3A2622) : rgb(0x2A1A18))
            }
        } }
        s.draw(&canvas)
        let sideZ = { (x: Double, y: Double) in s.point(x, 2, y) }
        let sideX = { (z: Double, y: Double) in s.point(2, z, y) }
        for y in [2.8, 6.4] {
            for k in 0..<3 {
                let a = 2.2 + Double(k) * 2.0, b = a + 1.7
                for map in [sideZ, sideX] {
                    canvas.line(map(a, y).0, map(a, y).1, map(b, y).0, map(b, y).1, width: 2, rgb(0xF08A28))
                    canvas.line(map(a, y + 0.1).0, map(a, y + 0.1).1, map(b, y + 0.1).0, map(b, y + 0.1).1, width: 0.8, rgb(0xFFD878))
                }
            }
        }
        let emblem = [
            "  R   R  ",
            "  RR RR  ",
            " RRRRRRR ",
            "RRRRRRRRR",
            "RRDDDDDRR",
            "RRDDDDDRR",
            "RRR   RRR",
            "RR     RR",
        ]
        let (ex, ey) = sideX(7, 6.2)
        pixels(&canvas, emblem, ["R": rgb(0xFF3A28), "D": rgb(0x1A0808)], x: Int(ex) + 1, y: Int(ey) - 1, slope: -0.5)
        canvas.outline(rgb(0x120808))
    }

    /// Team Aqua's Secret Base: a dark sea cave, a big blue banner with the Aqua emblem hanging from chains over the back
    /// wall, cyan waterfalls running down the other, water at their foot.
    static func aquaSecretBase(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let rock = rgb(0x2E3846)
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0..<(9 + Int(h(x, z, 420) * 2)) { s.add(x, y, z, rock.mixed(with: rgb(0x1E2632), h(x + y, z, 421) * 0.8)) }
            } else if x <= 3, z >= 5 {
                s.add(x, 0, z, rock)
                s.add(x, 1, z, rgb(0x4A586C))
            } else {
                s.add(x, 0, z, water(x, z, 0, rgb(0x2A6EA0)))
            }
        } }
        for x in 2...7 { s.add(x, 8, 2, rock) }
        s.draw(&canvas)
        let fall = { (z: Double, y: Double) in s.point(2, z, y) }
        for (z0, z1) in [(3.0, 4.4), (6.0, 7.0)] {
            canvas.polygon([fall(z0, 8.4), fall(z1, 8.4), fall(z1, 1.1), fall(z0, 1.1)], rgb(0x5FB4D8), shade: false)
            canvas.line(fall(z0 + 0.4, 8).0, fall(z0 + 0.4, 8).1, fall(z0 + 0.4, 1.4).0, fall(z0 + 0.4, 1.4).1, width: 0.7, rgb(0xCFF4FF))
            canvas.ellipse(fall((z0 + z1) / 2, 1.0).0, fall((z0 + z1) / 2, 1.0).1, 3, 1.2, rgb(0xE6FAFF), flat: true)
        }
        let back = { (x: Double, y: Double) in s.point(x, 3, y) }
        let (ax, ay) = back(2.2, 6.8), (bx, by) = back(7.8, 6.8)
        let sag = { (u: Double) in (ax + (bx - ax) * u, ay + (by - ay) * u + 2.5 * 4 * u * (1 - u)) }
        let curve = (0...8).map { sag(Double($0) / 8) }
        canvas.polygon(curve + curve.reversed().map { ($0.0, $0.1 + 9) }, rgb(0x2458C0), shade: false)
        canvas.line(ax, back(2.2, 8).1, ax, ay, width: 1, rgb(0xA8B0BC))
        canvas.line(bx, back(7.8, 8).1, bx, by, width: 1, rgb(0xA8B0BC))
        let emblem = [
            "   K   ",
            "  KLK  ",
            " KLLLK ",
            "KLKLKLK",
            " KLLLK ",
            "KLK KLK",
            " K   K ",
        ]
        let (mx, my) = sag(0.5)
        pixels(&canvas, emblem, ["K": rgb(0x231F20), "L": rgb(0xF2FAFF)], x: Int(mx) - 4, y: Int(my), slope: 0)
        canvas.outline(rgb(0x0C121C))
    }

    /// Team Galactic's HQ in Veilstone (Platinum): a dark blue base with windows and three cyan doors, a pale green
    /// faceted dome under a wide olive arch with the yellow G, four grey-screened towers with spikes, two dishes.
    static func galacticVeilstone(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let navy = rgb(0x2A3A7A), tower = rgb(0x8A94A2)
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x9AA4B0).mixed(with: rgb(0x8A94A0), h(x, z, 430)) }, side: rgb(0x5E6670))
        for x in 0...6 { for z in 0...6 { for y in 1...3 {
            let window = y == 2 && (x + z).isMultiple(of: 2)
            s.add(x, y, z, navy, left: window ? rgb(0x6E8CE0) : nil, right: window ? rgb(0x5A74C0) : nil)
        } } }
        for x in [1, 3, 5] { s.add(x, 1, 6, navy, left: rgb(0x4ACBEB)) }
        for (x, z) in [(0, 0), (6, 0), (0, 6), (6, 6)] {
            s.box(x...x, 4...7, z...z, tower)
            s.add(x, 7, z, tower, left: rgb(0xD8DCE2), right: rgb(0xB8BDC6))
        }
        s.draw(&canvas)
        for (x, z) in [(0, 0), (6, 0), (0, 6), (6, 6)] {
            let (px, py) = s.point(Double(x) + 0.5, Double(z) + 0.5, 8)
            let grey = rgb(0x6E7884)
            canvas.polygon([(px - 1.5, py), (px, py - 5), (px + 1.5, py)], grey, shade: false)
            canvas.polygon([(px - 3.4, py + 0.6), (px - 2.4, py - 2.4), (px - 1.4, py + 0.6)], grey, shade: false)
            canvas.polygon([(px + 1.4, py + 0.6), (px + 2.4, py - 2.4), (px + 3.4, py + 0.6)], grey, shade: false)
        }
        let (dx, dy) = s.point(3.5, 3.5, 4)
        let olive = rgb(0xB4B020)
        canvas.path((0...18).map { k -> (Double, Double) in let a = Double.pi * (1 + Double(k) / 18); return (dx + cos(a) * 16, dy - 1 + sin(a) * 18) }, width: 4, olive)
        canvas.ball(dx, dy - 2, 12, rgb(0xC4DCC4), gloss: 0.4)
        let facet = rgb(0x8FB09A)
        for k in -1...1 { canvas.line(dx, dy - 14, dx + Double(k) * 5, dy + 8, width: 0.6, facet) }
        for (ry, rx) in [(-8.0, 7.0), (-2.0, 11.0), (4.0, 9.0)] { canvas.path((0...12).map { k -> (Double, Double) in let a = Double.pi * Double(k) / 12; return (dx + cos(a) * rx, dy + ry + sin(a) * 2.5) }, width: 0.6, facet) }
        let g = [
            "..KKKKK.",
            ".KYYYYYK",
            "KKYYYYYK",
            "KYYYKYYK",
            "KYYYKYYK",
            "KYYKKKKK",
            "KYYKYYYK",
            "KYKYYYYK",
            "KYYKYYYK",
            "KYYYYYKK",
            ".KYYYKK.",
            "..KKK...",
        ]
        pixels(&canvas, g, ["K": rgb(0x2A2A2A), "Y": rgb(0xF8E838)], x: Int(dx) - 5, y: Int(dy) - 9, slope: 0)
        for (x, z) in [(0.5, 7.5), (7.5, 0.5)] {
            let (px, py) = s.point(x, z, 1)
            canvas.line(px, py, px, py - 4, width: 1, rgb(0x5A6470))
            canvas.ellipse(px, py - 5, 3.6, 2.6, angle: 0.5, rgb(0xE2E8EE), gloss: 0.3)
            canvas.ball(px, py - 5, 0.9, rgb(0x3A4452), gloss: 0)
        }
        canvas.outline(rgb(0x14182A))
    }
}
