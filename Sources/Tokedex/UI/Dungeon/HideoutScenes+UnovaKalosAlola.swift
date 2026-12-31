import Foundation

extension DungeonSprites {
    /// N's Castle: seven dark towers banded in tan rising in an arc round the League, black stairs driven into it like harpoons, the Plasma shield on the tallest tower.
    static func nsCastle(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xC8A868).mixed(with: rgb(0xB89858), h(x, z, 301)) }, side: rgb(0x7E6438))
        let slabs: [(ClosedRange<Int>, ClosedRange<Int>, Int)] = [
            (0...0, 7...7, 4), (0...0, 5...5, 6), (0...0, 3...3, 8), (3...3, 0...0, 8), (5...5, 0...0, 6), (7...7, 0...0, 4),
        ]
        func tower(_ xs: ClosedRange<Int>, _ zs: ClosedRange<Int>, _ top: Int) {
            for x in xs { for z in zs { for y in 1...top {
                s.add(x, y, z, y % 3 == 0 ? rgb(0x2E323E) : rgb(0xB0A078).mixed(with: rgb(0x8E7E58), h(x + z, y, 302)))
            } } }
        }
        for (xs, zs, top) in slabs { tower(xs, zs, top) }
        tower(0...1, 0...1, 12)
        s.draw(&canvas)
        let stair = rgb(0x16161E)
        for (xs, zs, top) in slabs {
            let from = s.point(Double(xs.lowerBound + xs.upperBound + 1) / 2, Double(zs.lowerBound + zs.upperBound + 1) / 2, Double(top) - 1.5)
            let to = s.point(5.2, 5.2, 2)
            canvas.line(from.0, from.1, to.0, to.1, width: 1.3, stair)
        }
        var league = Scene()
        league.base = s.base
        league.box(4...6, 1...2, 4...6, rgb(0xD8C48A))
        league.add(5, 3, 5, rgb(0x8AB030), left: rgb(0x6E9024), right: rgb(0x587420))
        league.draw(&canvas)
        canvas.outline(rgb(0x14141C))
    }

    private static func pixels(_ canvas: inout EggCanvas, _ x: Double, _ y: Double, _ rows: [String], _ palette: [Character: C]) {
        for (j, row) in rows.enumerated() { for (i, ch) in row.enumerated() {
            guard let c = palette[ch] else { continue }
            let px = x.rounded() + Double(i), py = y.rounded() + Double(j)
            canvas.polygon([(px, py), (px + 1, py), (px + 1, py + 1), (px, py + 1)], c, shade: false)
        } }
    }

    /// The Lysandre Labs in section: the Cafe Lysandre's red front and bookcase on top, the labs below it with a red elevator door, screens, orange floor lamps, the doomsday weapon's console with its red and blue buttons, the red Flare flame on the wall.
    static func lysandreLabs(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let wall = rgb(0x4A5668), floor = rgb(0x2E3744)
        s.ground({ _, _ in 1 }, top: { x, z, _ in floor.mixed(with: rgb(0x3A4452), h(x, z, 311)) }, side: rgb(0x20262F))
        for x in 0..<8 { for z in 0...2 { for y in 1...8 {
            var left: C?
            if z == 2 {
                switch y {
                case 1...5:
                    if (x == 3 || x == 4) && y <= 4 { left = x == 3 ? rgb(0xD02828) : rgb(0xB02020) }
                    else if (x == 1 || x == 6) && y == 3 { left = rgb(0x59D8E8) }
                    else if x == 7 && y == 3 { left = rgb(0xE08A2E) }
                case 6: left = rgb(0x1E242E)
                case 7...8:
                    if x == 0 && y <= 7 { left = rgb(0x8A5A32) }
                    else if x == 1 && y <= 7 { left = y == 7 ? rgb(0xD0B060) : rgb(0x8A5A32) }
                    else if (x == 3 || x == 4) && y <= 7 { left = rgb(0x3A2A24) }
                    else if (x == 6 || x == 7) && y <= 7 { left = rgb(0xF2C060) }
                    else if y == 8 { left = x.isMultiple(of: 2) ? rgb(0xF2F2F2) : rgb(0xC83A3A) }
                    else { left = rgb(0xB82A32) }
                default: break
                }
            }
            let c = y <= 5 ? wall.mixed(with: rgb(0x3E4858), h(x + y, z, 312)) : (y == 6 ? rgb(0x20262F) : rgb(0xC83A3A).mixed(with: rgb(0xB02A30), h(x, y, 314)))
            s.add(x, y, z, c, left: left)
        } } }
        for z in 3..<8 { for y in 1...5 { s.add(0, y, z, wall.mixed(with: rgb(0x3E4858), h(y, z, 313)), right: (z == 3 || z == 4) && y == 3 ? rgb(0x59D8E8) : nil) } }
        s.box(5...7, 1...1, 6...7, rgb(0x20262F))
        s.draw(&canvas)
        for (x, z) in [(2.5, 4.5), (4.5, 4.5), (6.5, 4.5), (2.5, 6.5), (3.8, 5.5)] {
            let (lx, ly) = s.point(x, z, 1)
            canvas.ball(lx, ly - 1, 2.1, rgb(0x1A1E26), gloss: 0)
            canvas.ball(lx, ly - 1.5, 1.6, rgb(0xE0502A), gloss: 0.5)
            canvas.ball(lx, ly - 1.9, 0.7, rgb(0xFFC060), gloss: 0)
        }
        let (rx, ry) = s.point(5.6, 6.5, 2)
        canvas.ball(rx, ry, 1.9, rgb(0xE02A2A), gloss: 0.6)
        let (bx, by) = s.point(6.8, 6.5, 2)
        canvas.ball(bx, by, 1.9, rgb(0x2A7AE8), gloss: 0.6)
        let (fx, fy) = s.point(1, 5.5, 4.5)
        pixels(&canvas, fx - 4.5, fy - 5, [
            "....k....",
            "...krk...",
            "..krrk.k.",
            "..krrkkrk",
            ".krrrrrrk",
            ".krrorrrk",
            "krrroorrk",
            "krrooorrk",
            "krrooorrk",
            ".krooork.",
            "..kkkkk..",
        ], ["k": rgb(0x2A0A10), "r": rgb(0xE8283C), "o": rgb(0xFFB23A)])
        canvas.outline(rgb(0x0E1218))
    }

    /// The Shady House: a wide grey-mauve mansion with a narrow red-brown tile band between its two rows of tall white windows and a flat dark top, a glass rotunda with a balcony over blue doors and steps, a black street lamp each side, a pale path stained with orange and blue paint, low hedges, a small white Skull on a dark panel, rain falling.
    static func shadyHouse(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let grass = rgb(0x3E6A3A), stone = rgb(0xC4C6CC)
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            if z >= 5 && (x == 3 || x == 4) {
                if (x, z) == (3, 6) { return rgb(0xE07A30) }
                if (x, z) == (4, 5) || (x, z) == (4, 7) { return rgb(0x3A7AD0) }
                return stone.mixed(with: rgb(0xB0B2BA), h(x, z, 321))
            }
            return grass.mixed(with: rgb(0x2E5A2E), h(x, z, 322))
        }, side: rgb(0x2E3A2E))
        let wall = rgb(0x8E889C), tile = rgb(0x9A4A3A), window = rgb(0xDCE6F2), glass = rgb(0x7C94AA)
        for x in 0...7 { for z in 0...2 { for y in 1...5 {
            let win = (x == 0 || x == 2 || x == 5 || x == 7) && y != 3
            s.add(x, y, z, wall.mixed(with: rgb(0x7A748A), h(x + y, z, 323)),
                  left: y == 3 ? tile : (win ? window : nil), right: x == 7 && z != 1 && y != 3 ? window : nil)
        } } }
        for x in 0...7 { for z in 0...2 { s.add(x, 6, z, rgb(0x34343E)) } }
        for x in 3...4 { for z in 3...4 { for y in 1...2 { s.add(x, y, z, wall, left: z == 4 ? rgb(0x2A4AA0) : nil, right: x == 4 ? rgb(0x1E2A5A) : nil) } } }
        for x in 2...5 { for z in 3...4 { s.add(x, 3, z, rgb(0xC8C4D0)) } }
        for x in 3...4 { for z in 3...4 { for y in 4...5 { s.add(x, y, z, glass, left: z == 4 ? rgb(0xA8C4D8) : nil, right: x == 4 ? rgb(0x8CA8BC) : nil) } } }
        for x in 3...4 { for z in 3...4 { s.add(x, 6, z, rgb(0x34343E)) } }
        for x in 3...4 { s.add(x, 1, 5, rgb(0xE0E0E6)) }
        let hedge = rgb(0x4C9A3C)
        for x in [0, 1, 6, 7] { s.add(x, 1, 7, hedge, left: rgb(0x3C7A30), right: rgb(0x2E5E26)) }
        for z in 4..<7 { s.add(0, 1, z, hedge, left: rgb(0x3C7A30), right: rgb(0x2E5E26)); s.add(7, 1, z, hedge, left: rgb(0x3C7A30), right: rgb(0x2E5E26)) }
        s.draw(&canvas)
        for (x, z) in [(2.3, 6.5), (5.7, 6.5)] {
            let (px, py) = s.point(x, z, 1)
            canvas.line(px, py, px, py - 13, width: 1, rgb(0x14141A))
            canvas.ball(px, py - 14, 1.5, rgb(0xFFE8A0), gloss: 0)
        }
        let skull = [
            ".wwwww.",
            "wwwwwww",
            "wkwwwkw",
            "wwwwwww",
            ".wwkww.",
            "..w.w..",
        ]
        let cell = 0.22
        for (j, row) in skull.enumerated() { for (i, ch) in row.enumerated() where ch != "." {
            let corners = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)].map { c in
                s.point(5.0 + Double(c.0 + c.1) * cell, 1.6 + Double(c.1 - c.0) * cell, 7)
            }
            canvas.polygon(corners, ch == "k" ? rgb(0x14101A) : rgb(0xF4F4F4), shade: false)
        } }
        canvas.outline(rgb(0x1E1C18))
        for k in 0..<16 {
            let x = Double(k) * 4.4 + 2, y = (Double(k) * 17).truncatingRemainder(dividingBy: 56) + 2
            canvas.line(x, y, x - 1.4, y + 5, width: 0.8, rgb(0xB4C8DC))
        }
    }

    /// The Aether Paradise seen from above: a white platform in the blue sea with a big white building in stepped tiers, blue and green accents, and Lusamine's mansion on a small round islet behind it.
    static func aetherParadiseIsland(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        func inPlatform(_ x: Int, _ z: Int) -> Bool { (pow(Double(x) - 5.3, 2) + pow(Double(z) - 5.3, 2)).squareRoot() <= 3.0 }
        func inIslet(_ x: Int, _ z: Int) -> Bool { (pow(Double(x) - 0.5, 2) + pow(Double(z) - 3.5, 2)).squareRoot() <= 0.8 }
        s.ground({ x, z in inPlatform(x, z) || inIslet(x, z) ? 2 : 1 }, top: { x, z, y in
            if y == 0 { return water(x, z, 0, rgb(0x2A62C8)) }
            if inIslet(x, z) { return rgb(0x4C9A48).mixed(with: rgb(0x3A8A3C), h(x, z, 331)) }
            let r = h(x, z, 332)
            return r > 0.85 ? rgb(0x4CB868) : (r > 0.74 ? rgb(0x4A90E0) : rgb(0xF4F6FA).mixed(with: rgb(0xDDE4EE), h(x, z, 333)))
        }, side: rgb(0xB8C4D4))
        let white = rgb(0xF4F6FA), glass = rgb(0x4A90E0)
        for x in 4...6 { for z in 4...6 { for y in 2...4 {
            s.add(x, y, z, white, left: y == 3 && z == 6 ? glass : nil, right: y == 3 && x == 6 ? glass.mixed(with: .black, 0.2) : nil)
        } } }
        for x in 4...5 { for z in 4...5 { s.add(x, 5, z, white, left: z == 5 ? glass : nil, right: x == 5 ? glass.mixed(with: .black, 0.2) : nil) } }
        s.add(4, 6, 4, rgb(0x4CB868)); s.add(5, 5, 5, rgb(0x4CB868), left: rgb(0x3C9A56), right: rgb(0x2E7A44))
        s.add(6, 5, 6, rgb(0x4CB868), left: rgb(0x3C9A56), right: rgb(0x2E7A44))
        for x in 0...1 { for z in 3...4 { for y in 2...3 { s.add(x, y, z, rgb(0xF4F4F4), left: y == 3 && z == 4 ? rgb(0x9AA8B4) : nil) } } }
        for x in 0...1 { for z in 3...4 { s.add(x, 4, z, rgb(0x6E8A7A)) } }
        s.draw(&canvas)
        var previous: (Double, Double)?
        for k in 0...40 {
            let a = Double(k) / 40 * 2 * Double.pi
            let (wx, wz) = (5.3 + 3.8 * cos(a), 5.3 + 3.8 * sin(a))
            let point = s.point(wx, wz, 1)
            if let last = previous, wx > 2.8 { canvas.line(last.0, last.1, point.0, point.1, width: 0.8, rgb(0xF4F6FA)) }
            previous = point
        }
        canvas.outline(rgb(0x14304E))
    }
}
