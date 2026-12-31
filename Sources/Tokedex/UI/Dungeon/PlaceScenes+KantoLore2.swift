import Foundation

extension DungeonSprites {
    /// A rounded gravestone standing on a wall plane of the scene (`onX`: facing right, else facing left), with a little depth.
    private static func loreStele(_ canvas: inout EggCanvas, _ s: Scene, x: Double, z: Double, onX: Bool, _ c: C) {
        let m = { (u: Double, y: Double) in onX ? s.point(x, z + u, y) : s.point(x + u, z, y) }
        let arc = (0...8).map { k -> (Double, Double) in
            let u = 1.1 * (1 - Double(k) / 8)
            return m(u, 3.0 + 0.9 * max(0, 1 - pow((u - 0.55) / 0.55, 2)).squareRoot())
        }
        let outline = [m(0, 1), m(1.1, 1)] + arc
        let back = onX ? (-1.0, -0.5) : (1.0, -0.5)
        canvas.polygon(outline.map { ($0.0 + back.0, $0.1 + back.1) }, c.mixed(with: .black, 0.45), shade: false)
        canvas.polygon(outline, c, shade: false)
        let (cx, cy) = m(0.55, 2.6)
        canvas.ball(cx, cy, 0.9, c.mixed(with: .white, 0.6), gloss: 0)
    }

    /// Pokémon Tower from Red and Blue: a narrow pale grey-green tower in flat-roofed tiers on a broad base, a door at its
    /// foot, a row of rounded gravestones in a violet mist and the original small Gastly in its ragged haze.
    static func pokemonTowerLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 39
        let stone = rgb(0xA8B8A0), window = rgb(0x4E6C72)
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x8A78B8).mixed(with: rgb(0xA690D8), h(x, z, 440)) }, side: rgb(0x4E4468))
        for (span, ys) in [(0...5, 1...2), (1...4, 3...6), (2...3, 7...11)] {
            for y in ys { for x in span { for z in span {
                let lip = y == ys.upperBound
                let c = (lip ? rgb(0xCBD6C2) : stone).mixed(with: rgb(0x98A892), h(x + y, z, 441) * 0.5)
                let win = !lip && y.isMultiple(of: 2) == false
                s.add(x, y, z, c,
                      left: z == span.upperBound ? (win && x.isMultiple(of: 2) ? window : c.mixed(with: .black, 0.2)) : nil,
                      right: x == span.upperBound ? (win && z.isMultiple(of: 2) ? window.mixed(with: .black, 0.2) : c.mixed(with: .black, 0.38)) : nil)
            } } }
        }
        s.box(2...3, 12...12, 2...3, rgb(0xB6C4AE))
        for x in 2...3 { s.add(x, 1, 5, rgb(0x2E464C), left: rgb(0x2E464C)) }
        s.draw(&canvas)
        for (cx, cy, rx) in [(32.0, 56.0, 26.0), (12.0, 48.0, 10.0), (54.0, 49.0, 10.0)] {
            canvas.fill(cx - rx, cy - 5, cx + rx, cy + 5) { x, y in
                let d = ((x - cx) / rx) * ((x - cx) / rx) + ((y - cy) / 4) * ((y - cy) / 4)
                return d < 1 && (Int(x) + Int(y)).isMultiple(of: 2) ? rgb(0xBCA2F4) : nil
            }
        }
        let stele = rgb(0x6A7590)
        for x in [0.2, 1.6, 4.0, 5.4] { loreStele(&canvas, s, x: x, z: 6.4, onX: false, stele.mixed(with: .white, h(Int(x * 4), 1, 442) * 0.3)) }
        for z in [5.0, 6.2] { loreStele(&canvas, s, x: 6.5, z: z, onX: true, stele) }
        canvas.outline(rgb(0x241A38))
        let gx = 11.0, gy = 20.0
        canvas.fill(gx - 6, gy - 6, gx + 6, gy + 6) { x, y in
            let d = ((x - gx) * (x - gx) + (y - gy) * (y - gy)).squareRoot()
            let ragged = 4.6 + 1.2 * sin(atan2(y - gy, x - gx) * 5)
            return d < ragged && d > 3.2 && (Int(x) + Int(y)).isMultiple(of: 2) ? rgb(0xB48CE6) : nil
        }
        canvas.ball(gx, gy, 3.2, rgb(0x3A2850), gloss: 0.4)
        EggDesigns.light(&canvas, gx - 1.5, gy - 0.5, .white, behind: false)
        EggDesigns.light(&canvas, gx + 1.2, gy - 0.5, .white, behind: false)
    }

    /// The Silph Co. tower of the Origins anime: an office block of pale blue glass bands between grey-white bands, one
    /// rounded corner, a low blue-green dome on the roof and a lobby with a glass door at its foot.
    static func silphCoLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 41
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xB0B8C6).mixed(with: rgb(0x9CA6B6), h(x, z, 450)) }, side: rgb(0x6E7888))
        let band = rgb(0xD2D6DE)
        func glass(_ x: Int, _ z: Int) -> (C, C) {
            (rgb(0xA6D0F0).mixed(with: .white, (x + z).isMultiple(of: 2) ? 0.0 : 0.25), rgb(0x6C9CD0).mixed(with: .white, (x + z).isMultiple(of: 2) ? 0.0 : 0.2))
        }
        for y in 1...9 { for x in 1...4 { for z in 1...4 where !(x == 4 && z == 4) {
            if y.isMultiple(of: 2) || y == 1 {
                s.add(x, y, z, band, left: band.mixed(with: .black, 0.12), right: band.mixed(with: .black, 0.3))
            } else {
                let (l, r) = glass(x, z)
                s.add(x, y, z, rgb(0xDDE2EA), left: l, right: r)
            }
        } } }
        for x in 1...3 {
            s.add(x, 1, 5, rgb(0xE6E9EE), left: x == 2 ? rgb(0x1E3E5E) : rgb(0x2E5478), right: rgb(0x20405E))
            s.add(x, 2, 5, rgb(0xF4F6FA), left: rgb(0xC0C6D0), right: rgb(0x8E96A6))
        }
        s.draw(&canvas)
        let arc = { (a: Double) in (4 + sin(a), 4 + cos(a)) }
        for y in 1...9 {
            let isBand = y.isMultiple(of: 2) || y == 1
            let l = isBand ? band.mixed(with: .black, 0.12) : rgb(0x93C2E8), r = isBand ? band.mixed(with: .black, 0.3) : rgb(0x6C9CD0)
            for k in 0..<6 {
                let a0 = Double.pi / 2 * Double(k) / 6, a1 = Double.pi / 2 * Double(k + 1) / 6
                let p0 = arc(a0), p1 = arc(a1), yy = Double(y)
                poly(&canvas, [s.point(p0.0, p0.1, yy + 1), s.point(p1.0, p1.1, yy + 1), s.point(p1.0, p1.1, yy), s.point(p0.0, p0.1, yy)],
                     l.mixed(with: r, Double(k) / 5))
            }
        }
        let roof = (0...6).map { k -> (Double, Double) in let p = arc(Double.pi / 2 * Double(k) / 6); return s.point(p.0, p.1, 10) }
        canvas.polygon([s.point(4, 4, 10)] + roof, band.mixed(with: .white, 0.25), shade: false)
        let (dx, dy) = s.point(2.9, 2.9, 10)
        canvas.ellipse(dx, dy + 1, 8.5, 3.4, rgb(0x4C8A98), flat: true)
        canvas.ellipse(dx, dy - 0.5, 7.5, 3.6, rgb(0x5E9CAA), gloss: 0.4)
        canvas.outline(rgb(0x1E2A3E))
    }

    /// The Celadon Game Corner of the games: a navy-violet hall under a big blue glass skylight, a round blue door under
    /// a yellow arch on its side, and its open front showing rows of orange and blue slot machines on a yellow floor.
    static func celadonGameCornerLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let navy = rgb(0x3A2A70), trim = rgb(0x6A4AA8)
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            (1...5).contains(x) && (2...5).contains(z)
                ? ((x + z).isMultiple(of: 2) ? rgb(0xE8C050) : rgb(0xD8AC3C))
                : rgb(0xB4B0C4).mixed(with: rgb(0x9E9AB2), h(x, z, 460))
        }, side: rgb(0x6E6A84))
        for y in 1...3 { for x in 0...6 { for z in 1...5 where x == 0 || x == 6 || z == 1 {
            s.add(x, y, z, navy.mixed(with: trim, h(x + y, z, 461) * 0.4))
        } } }
        let orange = rgb(0xE87830), blue = rgb(0x4888E0)
        for x in 1...5 {
            let c = x.isMultiple(of: 2) ? blue : orange
            s.add(x, 1, 3, c); s.add(x, 2, 3, c.mixed(with: .white, 0.25), left: rgb(0xFFE070))
            s.add(x, 1, 5, c.mixed(with: .black, 0.1), left: c.mixed(with: .white, 0.15))
        }
        for x in 0...6 { for z in 1...2 { s.add(x, 4, z, navy.mixed(with: trim, x == 0 || x == 6 || z == 1 ? 0.5 : 0.1)) } }
        for x in 1...5 { for z in 1...2 { s.add(x, 5, z, rgb(0x4AA0F0).mixed(with: .white, (x + z).isMultiple(of: 2) ? 0 : 0.2), glow: true) } }
        for x in 0...6 { s.add(x, 4, 3, navy.mixed(with: trim, 0.5)) }
        s.draw(&canvas)
        let door = { (z: Double, y: Double) in s.point(7, z, y) }
        let arch = { (z0: Double, z1: Double, y0: Double, y1: Double) -> [(Double, Double)] in
            [door(z0, y0), door(z1, y0)] + (0...8).map { k -> (Double, Double) in
                let a = Double.pi * Double(k) / 8, zc = (z0 + z1) / 2, r = (z1 - z0) / 2
                return door(zc + cos(a) * r, y1 + sin(a) * r * 0.9)
            }
        }
        canvas.polygon(arch(2.7, 5.0, 1, 2.4), rgb(0xE8C840), shade: false)
        canvas.polygon(arch(3.0, 4.7, 1, 2.2), rgb(0x2A5ED0), shade: false)
        canvas.line(door(3.85, 1).0, door(3.85, 1).1, door(3.85, 3.4).0, door(3.85, 3.4).1, width: 0.6, rgb(0x1E3E98))
        canvas.outline(rgb(0x1C1238))
    }

    /// The hall of the Pewter Museum of Science, cut open: tall cream walls over a brown dado, a brown and beige tiled
    /// floor, a big white Aerodactyl skeleton framed in gold on a navy panel on one wall, the ringed orange planet poster
    /// on the other, and a white shuttle model on its stand.
    static func pewterMuseumOfScienceLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 46
        let cream = rgb(0xEBDDB0), dado = rgb(0x8A5A3A)
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0...8 {
                    let c = y <= 1 ? dado : cream
                    s.add(x, y, z, c, left: y <= 1 ? dado.mixed(with: .black, 0.12) : cream.mixed(with: .black, 0.04),
                          right: y <= 1 ? dado.mixed(with: .black, 0.3) : cream.mixed(with: .black, 0.2))
                }
            } else {
                s.add(x, 0, z, (x + z).isMultiple(of: 2) ? rgb(0xB07A50) : rgb(0xCDB08A))
            }
        } }
        s.box(5...6, 1...1, 4...5, rgb(0x6A7A90))
        s.box(5...7, 2...2, 4...5, rgb(0xF2F2F6))
        s.add(7, 3, 4, rgb(0xF2F2F6))
        s.add(4, 2, 4, rgb(0x3A3E4A))
        s.box(3...4, 1...1, 6...7, rgb(0x7A4A2E))
        s.draw(&canvas)
        let side = { (z: Double, y: Double) in s.point(2, z, y) }
        canvas.polygon([side(2.2, 1.8), side(7.8, 1.8), side(7.8, 6.2), side(2.2, 6.2)], rgb(0xC8963A), shade: false)
        canvas.polygon([side(2.5, 2.1), side(7.5, 2.1), side(7.5, 5.9), side(2.5, 5.9)], rgb(0x1E2A5A), shade: false)
        let bone = rgb(0xF4F0E4)
        let b = { (z: Double, y: Double) in side(z, y) }
        var parts: [([(Double, Double)], Double)] = [
            ([b(3.0, 3.9), b(4.0, 4.1), b(5.0, 3.8), b(6.2, 3.3), b(7.3, 2.6)], 1.3),
            ([b(4.2, 4.0), b(4.4, 5.6), b(5.4, 5.8)], 1.0),
            ([b(4.4, 5.6), b(3.3, 5.4)], 0.8), ([b(4.4, 5.6), b(6.6, 5.7)], 0.8),
            ([b(5.4, 5.8), b(7.2, 5.0)], 0.8), ([b(5.4, 5.8), b(7.3, 4.2)], 0.8),
            ([b(4.4, 3.9), b(4.2, 2.6)], 0.8), ([b(5.2, 3.7), b(5.2, 2.5)], 0.8),
        ]
        parts.append(([b(3.0, 3.9), b(2.7, 4.5)], 1.0))
        for (path, w) in parts { canvas.path(path, width: w + 0.6, bone) }
        let wall = { (x: Double, y: Double) in s.point(x, 2, y) }
        canvas.polygon([wall(2.2, 1.8), wall(6.6, 1.8), wall(6.6, 6.2), wall(2.2, 6.2)], rgb(0x6A7A90), shade: false)
        canvas.polygon([wall(2.5, 2.1), wall(6.3, 2.1), wall(6.3, 5.9), wall(2.5, 5.9)], rgb(0x1E2A5A), shade: false)
        let (px, py) = wall(4.4, 4.0)
        let ring = (0...16).map { k -> (Double, Double) in
            let a = 2 * Double.pi * Double(k) / 16
            return (px + cos(a) * 7.4 * cos(0.46) + sin(a) * 1.9 * sin(0.46), py + cos(a) * 7.4 * sin(0.46) - sin(a) * 1.9 * cos(0.46))
        }
        canvas.path(ring, width: 1, rgb(0xF0C060))
        canvas.ball(px, py, 4.2, rgb(0xE87830), gloss: 0.3)
        canvas.path(Array(ring[0...8]), width: 1, rgb(0xFFD880))
        for (sx, sy) in [(2.8, 5.5), (3.0, 2.6), (6.0, 2.5), (6.0, 5.6)] { canvas.set(Int(wall(sx, sy).0), Int(wall(sx, sy).1), rgb(0xE8ECFF)) }
        canvas.outline(rgb(0x2A1E12))
    }

    /// The Saffron Fighting Dojo of Let's Go, cut open: tall wood walls under white paper panels, a green tatami with a
    /// red border on a boarded floor, the master's wooden platform with two big white scrolls above it and a large stone
    /// Hitmonlee and Hitmonchan at its ends.
    static func fightingDojoLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 46
        let wood = rgb(0xB07A3E), paper = rgb(0xF0E8D0), beam = rgb(0x6A4222)
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0...8 {
                    let isPaper = y >= 6
                    let c = isPaper ? paper : wood.mixed(with: rgb(0x9C6A34), h(x + z, y, 470) * 0.6)
                    s.add(x, y, z, c, left: isPaper ? paper.mixed(with: .black, 0.04) : c.mixed(with: .black, 0.08),
                          right: isPaper ? paper.mixed(with: .black, 0.18) : c.mixed(with: .black, 0.3))
                }
            } else {
                let frame = (3...6).contains(x) && (5...7).contains(z) && (x == 3 || x == 6 || z == 5 || z == 7)
                let mat = (2...7).contains(x) && (4...7).contains(z)
                s.add(x, 0, z, frame ? rgb(0xE8704A) : mat ? rgb(0x98C860).mixed(with: rgb(0x8AB850), h(x, z, 471)) : (z.isMultiple(of: 2) ? rgb(0xC89A58) : rgb(0xB88848)))
            }
        } }
        for x in 2...7 { for z in 2...3 { s.add(x, 1, z, rgb(0xD2A864), left: rgb(0x8A5A2C), right: rgb(0x6A4220)) } }
        s.draw(&canvas)
        let wall = { (x: Double, y: Double) in s.point(x, 2, y) }
        for sx in [4.6, 6.1] {
            canvas.polygon([wall(sx, 2.4), wall(sx + 1.3, 2.4), wall(sx + 1.3, 5.6), wall(sx, 5.6)], rgb(0xF6F2E4), shade: false)
            canvas.line(wall(sx - 0.1, 5.6).0, wall(sx - 0.1, 5.6).1 - 0.5, wall(sx + 1.4, 5.6).0, wall(sx + 1.4, 5.6).1 - 0.5, width: 1.2, beam)
            let (mx, my) = wall(sx + 0.65, 4.0)
            canvas.line(mx, my - 4, mx, my + 4, width: 1.2, rgb(0x1E1A18))
            canvas.line(mx - 1.5, my - 1.5, mx + 1.5, my - 0.5, width: 1.1, rgb(0x1E1A18))
            canvas.line(mx - 1.4, my + 1.5, mx + 1.4, my + 2.5, width: 1.1, rgb(0x1E1A18))
        }
        let stone = rgb(0xA4A4AC)
        let (kx, ky) = s.point(2.6, 2.8, 2)
        canvas.ellipse(kx, ky - 4, 2.6, 4.2, stone, gloss: 0.2)
        canvas.ball(kx, ky - 10, 2.4, stone, gloss: 0.2)
        canvas.line(kx + 1.5, ky - 4, kx + 5, ky - 5.5, width: 2.2, stone.mixed(with: .white, 0.15))
        canvas.line(kx - 1.2, ky, kx - 2.2, ky + 3, width: 2.2, stone.mixed(with: .black, 0.1))
        let (cx, cy) = s.point(7.6, 2.8, 2)
        canvas.ellipse(cx, cy - 4, 2.6, 4.2, stone, gloss: 0.2)
        canvas.ball(cx, cy - 10, 2.4, stone, gloss: 0.2)
        canvas.ball(cx - 3.8, cy - 6.5, 1.7, rgb(0xB85040), gloss: 0.1)
        canvas.ball(cx + 3.8, cy - 6.5, 1.7, rgb(0xB85040), gloss: 0.1)
        canvas.outline(rgb(0x2E1A0E))
    }
}
