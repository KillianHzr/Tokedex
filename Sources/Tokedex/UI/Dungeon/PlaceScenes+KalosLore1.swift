import Foundation

extension DungeonSprites {
    /// One hand-made pixel image (one square per character, a color per character in `palette`, a space paints nothing), stepped by `slope` pixels per column.
    private static func lorePixels(_ canvas: inout EggCanvas, _ rows: [String], _ palette: [Character: C], x: Int, y: Int, slope: Double) {
        for (r, row) in rows.enumerated() {
            for (c, ch) in row.enumerated() { if let color = palette[ch] { canvas.set(x + c, y + r + Int((slope * Double(c)).rounded()), color) } }
        }
    }

    /// A rail of two wooden lines on sleepers, along x at height 1 (`alongX`) or along z.
    private static func loreRails(_ canvas: inout EggCanvas, _ s: Scene, from a: Double, to b: Double, at line: Double, alongX: Bool, wood: C, sleeper: C) {
        func p(_ u: Double, _ v: Double) -> (Double, Double) { alongX ? s.point(u, v, 1) : s.point(v, u, 1) }
        for u in stride(from: a + 0.5, to: b, by: 1) {
            let (x0, y0) = p(u, line - 0.3), (x1, y1) = p(u, line + 1.3)
            canvas.line(x0, y0, x1, y1, width: 1, sleeper)
        }
        for v in [line, line + 1] {
            let (x0, y0) = p(a, v), (x1, y1) = p(b, v)
            canvas.line(x0, y0 - 0.5, x1, y1 - 0.5, width: 1.3, wood)
        }
    }

    /// A rail of two light wooden lines on dark sleepers, along x at height 1.
    private static func loreBrightRails(_ canvas: inout EggCanvas, _ s: Scene, from a: Double, to b: Double, at line: Double, wood: C, sleeper: C) {
        for u in stride(from: a + 0.4, to: b, by: 0.8) {
            let (x0, y0) = s.point(u, line - 0.2, 1), (x1, y1) = s.point(u, line + 1.2, 1)
            canvas.line(x0, y0, x1, y1, width: 1.4, sleeper)
        }
        for v in [line + 0.1, line + 0.9] {
            let (x0, y0) = s.point(a, v, 1), (x1, y1) = s.point(b, v, 1)
            canvas.line(x0, y0 - 0.5, x1, y1 - 0.5, width: 1.6, wood)
        }
    }

    /// Glittering Cave cut open: rust-red floor and dark walls against black, a light-railed track crossing the floor with a big mine cart, tall green and blue crystal clusters glowing on the walls, beige boulders.
    static func glitteringCaveLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let floor = rgb(0xB4562E), wall = rgb(0x6B2F1E), green = rgb(0x59E05A), blue = rgb(0x2FB8E8)
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0..<3 {
                    let c = wall.mixed(with: rgb(0x4A2016), h(x + y, z, 501) * 0.9)
                    s.add(x, y, z, c)
                }
            } else {
                var c = floor.mixed(with: rgb(0x9A4624), h(x, z, 502))
                if z == 4 || z == 5 { c = rgb(0x8A4226).mixed(with: rgb(0x7A3820), h(x, z, 504)) }
                s.add(x, 0, z, c)
            }
        } }
        s.draw(&canvas)
        loreBrightRails(&canvas, s, from: 2, to: 6.6, at: 4, wood: rgb(0xF0D098), sleeper: rgb(0x3A1C0E))

        var o = Scene()
        o.base = s.base
        let cart = rgb(0x9A5A34), rim = rgb(0xE0D0A8)
        for x in 6...7 { for z in 4...5 { for y in 1...2 { o.add(x, y, z, y == 2 ? rim : cart, left: cart.mixed(with: .black, 0.25), right: cart.mixed(with: .black, 0.45)) } } }
        for x in 6...7 { for z in 4...5 { o.add(x, 3, z, rgb(0x4A2A1A).mixed(with: rgb(0x6A3E26), h(x, z, 505))) } }
        let pale = rgb(0x9AE8FF), pg = rgb(0xC8FFB0)
        for (x, y, z, c) in [(1, 1, 5, blue), (1, 2, 5, pale), (1, 3, 5, blue), (1, 1, 6, blue), (1, 2, 6, pale),
                             (2, 1, 5, blue), (2, 1, 6, rgb(0x1E90C0)), (1, 1, 3, rgb(0x1E90C0)), (1, 2, 3, blue),
                             (5, 1, 1, green), (5, 2, 1, pg), (5, 3, 1, green), (6, 1, 1, green), (6, 2, 1, pg), (6, 3, 1, green),
                             (7, 1, 1, rgb(0x3DB84A)), (7, 2, 1, green), (5, 1, 2, rgb(0x3DB84A)), (6, 1, 2, green)] {
            o.add(x, y, z, c, glow: true)
        }
        for (x, y, z) in [(7, 1, 7), (6, 1, 7), (3, 1, 7), (4, 1, 7), (2, 1, 2)] { o.add(x, y, z, rgb(0xC8B48A).mixed(with: rgb(0xA8946A), h(x, z, 503))) }
        o.draw(&canvas)
        canvas.outline(rgb(0x120808))
        for (x, z, y) in [(6.0, 1.5, 4.2), (1.5, 5.5, 4.2)] {
            let (gx, gy) = o.point(x, z, y)
            canvas.sparkle(gx, gy, 1.8, rgb(0xFFFFFF))
        }
    }

    /// Terminus Cave cut open: grey-brown mine rock, a small rail with a loaded mine cart, voxel stalagmites, and a crack in the back wall glowing acid green with that green on the floor.
    static func terminusCaveLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let floor = rgb(0x7A6650), wall = rgb(0x5A4636), glow = rgb(0x8FE83A)
        let crack: Set<[Int]> = [[3, 1], [3, 2], [3, 3], [4, 1], [4, 2], [4, 3], [5, 2], [5, 3], [2, 2], [2, 3]]
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                let top = h(x, z, 510) > 0.75 ? 5 : 4
                for y in 0..<top {
                    if z == 1, crack.contains([x, y]) { continue }
                    let c = wall.mixed(with: rgb(0x3A2C20), h(x + y, z, 511))
                    s.add(x, y, z, z == 0 && crack.contains([x, y]) ? glow : c, left: z == 0 && crack.contains([x, y]) ? glow : nil)
                }
            } else {
                let d = hypot(Double(x) + 0.5 - 4.5, Double(z) - 0.5 - 1)
                var c = floor.mixed(with: rgb(0x5E4C3A), h(x, z, 512))
                if d < 4 { c = c.mixed(with: glow, (4 - d) * 0.11) }
                let raised = (x == 7 && z == 3) || (x == 7 && z == 4)
                s.add(x, 0, z, c)
                if raised { s.add(x, 1, z, c) }
            }
        } }
        s.draw(&canvas)
        loreRails(&canvas, s, from: 2.5, to: 7, at: 3.3, alongX: false, wood: rgb(0xA89478), sleeper: rgb(0x3A2C20))

        var o = Scene()
        o.base = s.base
        o.box(3...3, 1...1, 4...5, rgb(0x9A8466))
        o.draw(&canvas)
        let cartRim = [(3.0, 4.0), (4.0, 4.0), (4.0, 6.0), (3.0, 6.0), (3.0, 4.0)].map { o.point($0.0, $0.1, 2) }
        canvas.polygon(cartRim, rgb(0x2E2018), shade: false)
        canvas.path(cartRim, width: 1, rgb(0xC8B898))
        for z in [4.5, 5.5] { let (px, py) = o.point(4, z, 1); canvas.ball(px, py - 0.5, 1.1, rgb(0x14100C), gloss: 0) }
        var o2 = Scene()
        o2.base = s.base
        for (cx, cz) in [(2, 6), (6, 6)] {
            o2.box(cx...(cx + 1), 1...1, cz...(cz + 1), rgb(0x66543F))
            o2.add(cx, 2, cz, rgb(0x66543F)); o2.add(cx, 3, cz, rgb(0x5A4838))
        }
        o2.draw(&canvas)
        canvas.outline(rgb(0x120C08))
        for (x, y) in [(3, 3), (4, 3), (5, 3)] {
            let (gx, gy) = s.point(Double(x) + 0.5, 1.2, Double(y) + 0.5)
            canvas.sparkle(gx, gy, 2, rgb(0xE8FFA8))
        }
    }

    /// Frost Cavern's entrance: a snowy mountain flank with a black cave mouth in dark grey rock, snow-capped firs, a low stone wall, and a bright hatched blue ice patch on the ground, a few flakes.
    static func frostCavernLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let snow = rgb(0xF2F6FA), shade = rgb(0xBFD0E0)
        let rock = 2...5, mouth = 3...4
        s.ground({ x, z in
            if z == 0 { return 7 }
            if rock.contains(x) && (1...2).contains(z) { return 1 }
            if z == 1 { return 5 }
            return z == 2 ? 3 : 1
        }, top: { x, z, y in
            if (3...5).contains(x), (3...5).contains(z) { return (x + z).isMultiple(of: 2) ? rgb(0x9AD0F0) : rgb(0x7FB0E0) }
            return snow.mixed(with: shade, h(x, z, 520) * 0.5)
        }, side: shade)
        for x in rock { for z in 1...2 { for y in 1...4 {
            if z == 2, mouth.contains(x), y <= 3 { continue }
            if z == 1, mouth.contains(x), y <= 3 { s.add(x, y, z, rgb(0x14181F), left: rgb(0x0A0C12), right: rgb(0x0A0C12)); continue }
            s.add(x, y, z, rgb(0x4A4A52).mixed(with: rgb(0x62626C), h(x + y, z, 521)))
        }
            s.add(x, 5, z, snow.mixed(with: shade, h(x, z, 522) * 0.4))
        } }
        func fir(_ x: Int, _ z: Int) {
            let green = rgb(0x2F6A4A)
            s.add(x, 1, z, rgb(0x5A3E28))
            for (dx, dz) in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)] where (0..<8).contains(x + dx) && (0..<8).contains(z + dz) {
                s.add(x + dx, 2, z + dz, snow, left: green.mixed(with: .black, 0.2), right: green.mixed(with: .black, 0.4))
            }
            s.add(x, 3, z, snow, left: green, right: green.mixed(with: .black, 0.3))
            s.add(x, 4, z, snow)
        }
        fir(0, 4); fir(7, 3); fir(6, 6); fir(1, 7)
        for x in 3...5 { s.add(x, 1, 7, rgb(0x9A9AA0).mixed(with: rgb(0x7E7E86), h(x, 7, 523))) }
        s.draw(&canvas)
        let hatch = rgb(0x4A84C8)
        for k in stride(from: 0.0, through: 3.0, by: 1.0) {
            let a = s.point(3 + k, 3, 1), b = s.point(3, 3 + k, 1)
            canvas.line(a.0, a.1, b.0, b.1, width: 0.8, hatch)
            let c = s.point(6, 3 + k, 1), d = s.point(3 + k, 6, 1)
            canvas.line(c.0, c.1, d.0, d.1, width: 0.8, hatch)
        }
        canvas.outline(rgb(0x1E2A3A))
        for (x, y) in [(8, 20), (14, 34), (52, 14), (58, 30), (46, 52), (12, 56), (30, 8)] { canvas.set(x, y, rgb(0xFFFFFF)); canvas.set(x + 1, y, rgb(0xDCEBFA)) }
    }

    /// Team Flare's Secret HQ cut open: a bright office with a light grey floor, a white central corridor edged with lit strips and a pale pink flame on it, two rows of white desks with screens, a small Flare flame painted on the end wall.
    static func teamFlareSecretHqLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let white = rgb(0xF2F4F6), wall = rgb(0xE4EAEC), floor = rgb(0xC8D0D4), screen = rgb(0x7CD0EC)
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0..<5 {
                    let band = y == 2 || y == 3
                    let pane = band && z == 1 && x >= 2 && !(x == 4 || x == 5)
                    s.add(x, y, z, y == 0 ? rgb(0xA8B4BC) : wall.mixed(with: rgb(0xD0D8DC), h(x + y, z, 530)),
                          left: pane ? rgb(0xC4DCEC) : nil, right: band && x == 1 && z >= 2 && !(z == 4 || z == 5) ? rgb(0xC4DCEC) : nil)
                }
            } else if (3...5).contains(z) {
                s.add(x, 0, z, z == 4 ? white : (x.isMultiple(of: 2) ? rgb(0xFFFFFF) : rgb(0xE6F0F2)), glow: z != 4)
            } else {
                s.add(x, 0, z, floor.mixed(with: rgb(0xA4B0B8), h(x, z, 531)))
            }
        } }
        for z in [2, 7] { for x in [3, 6] {
            s.box(x...(x + 1), 1...1, z...z, white)
            s.add(x, 2, z, rgb(0xB4BEC6), left: screen, right: rgb(0x8A96A0))
        } }
        s.draw(&canvas)
        let tip = [(2.6, 4.5), (4.2, 3.5), (5.4, 3.8), (6.2, 4.6), (5.4, 5.4), (4.2, 5.6), (3.8, 4.9), (3.4, 4.7)]
        canvas.polygon(tip.map { s.point($0.0, $0.1, 1) }, rgb(0xE8A090), shade: false)
        let (ex, ey) = s.point(2, 4.5, 3.3)
        lorePixels(&canvas, [
            "...o...",
            "..oro..",
            ".orrro.",
            ".orwro.",
            "orrwrro",
            "orwwwro",
            "orrwrro",
            ".orrro.",
            "..ooo..",
        ], ["o": rgb(0xF0A060), "r": rgb(0xE8502A), "w": rgb(0xFFD060)], x: Int(ex.rounded()) - 4, y: Int(ey.rounded()) - 4, slope: -0.5)
        canvas.outline(rgb(0x3A4650))
    }
}
