import Foundation

extension DungeonSprites {
    /// Professor Elm's Laboratory: a small cream lab with a green roof on a New Bark Town lawn, an elm beside it
    /// and a Poké Ball glowing on its porch, leaves drifting.
    static func elmLab(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            x == 5 && z <= 3 ? rgb(0xD8C08A) : rgb(0x84CC5C).mixed(with: rgb(0x62B048), h(x, z, 340))
        }, side: rgb(0x8A5A30))
        let wall = rgb(0xF2E8CC), roof = rgb(0x3E9A5A), pane = rgb(0x8CC8EC)
        for x in 0...3 { for z in 0...3 { for y in 1...3 {
            let window = y == 2 && (x == 1 || x == 2 || z == 1 || z == 2)
            s.add(x, y, z, wall, left: window && z == 3 ? pane : nil, right: window && x == 3 ? pane : nil)
        } } }
        for x in 0...3 { for z in 0...3 { s.add(x, 4, z, roof) } }
        s.box(1...2, 5...5, 1...2, roof.mixed(with: .white, 0.12))
        s.add(3, 1, 1, rgb(0x7A4A24), right: rgb(0x7A4A24))
        for y in 1...3 { s.add(6, y, 0, rgb(0x7A4A24)) }
        for dx in -1...1 { for dz in 0...1 { s.add(6 + dx, 4, dz, rgb(0x2F8A3A)) } }
        for (dx, dz) in [(0, 0), (1, 0), (-1, 0), (0, 1)] { s.add(6 + dx, 5, dz, rgb(0x46A64C)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x2A3A1A))
        let (bx, by) = s.point(4.5, 1.5, 1.4)
        canvas.ball(bx, by, 2, rgb(0xE8E8F0), gloss: 0)
        canvas.polygon([(bx - 2, by - 0.2), (bx + 2, by - 0.2), (bx + 1.7, by - 1.5), (bx - 1.7, by - 1.5)], rgb(0xD84A3A), shade: false)
        canvas.sparkle(bx, by - 3, 0.8 + 1.4 * max(0, sin(phase * 2)), rgb(0xFFF6B0))
        for i in 0..<4 {
            let age = (t + Double(i) / 4).truncatingRemainder(dividingBy: 1)
            canvas.ball(40 + 12 * age + 2 * sin(phase + Double(i)), 12 + age * 22 + 6 * h(i, 0, 341), 1.1, rgb(0x8CD85A), gloss: 0)
        }
    }

    /// Devon Corporation: a tall blue-glass office tower in Rustboro, its sign lit, a gear turning on a lower
    /// workshop and a Poké Ball prototype on its roof.
    static func devonCorporation(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 44
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xB4B8BE).mixed(with: rgb(0x9CA2AA), h(x, z, 342)) }, side: rgb(0x70767E))
        let glass = rgb(0x4A7EC0), lit = rgb(0xCFE6FF)
        for x in 0...3 { for z in 0...3 { for y in 1...7 {
            let row = y % 2 == 0
            s.add(x, y, z, rgb(0xDCE2EA), left: row && z == 3 ? (h(x, y, 343) > 0.5 ? lit : glass) : glass,
                  right: row && x == 3 ? (h(z, y, 344) > 0.5 ? lit : glass) : glass.mixed(with: .black, 0.2))
        } } }
        for x in 0...3 { for z in 0...3 { s.add(x, 8, z, rgb(0x5A6270)) } }
        s.add(1, 9, 1, rgb(0x8A92A0)); s.add(1, 10, 1, rgb(0x8A92A0))
        s.box(5...7, 1...2, 1...4, rgb(0xE8D8B0))
        s.box(5...7, 3...3, 1...4, rgb(0xC85A3A))
        s.box(5...6, 1...1, 6...7, rgb(0x6A7078))
        s.draw(&canvas)
        canvas.outline(rgb(0x1E2838))
        let (sx, sy) = s.point(4, 1.5, 7)
        canvas.ball(sx, sy, 2.4, rgb(0xF2F6FA), gloss: 0)
        canvas.line(sx - 1, sy - 1.2, sx - 1, sy + 1.2, width: 1, rgb(0x2A5AA8))
        canvas.line(sx - 1, sy - 1.2, sx + 1, sy - 0.4, width: 1, rgb(0x2A5AA8))
        canvas.line(sx + 1, sy - 0.4, sx - 1, sy + 0.2, width: 1, rgb(0x2A5AA8))
        let (gx, gy) = s.point(6, 6.5, 2.2)
        for k in 0..<4 {
            let a = phase + Double(k) * .pi / 2
            canvas.line(gx, gy, gx + 3.2 * cos(a), gy + 1.8 * sin(a), width: 1.2, rgb(0xE0A030))
        }
        canvas.ball(gx, gy, 1.2, rgb(0xB88020), gloss: 0)
        let (px, py) = s.point(1.5, 1.5, 10.4)
        canvas.ball(px, py, 1.6, rgb(0xD84A3A), gloss: 0)
        canvas.sparkle(px, py - 2, 0.8 + 1.2 * max(0, sin(phase * 2)), rgb(0xFFFFFF))
    }

    /// Professor Rowan's lab at Sandgem Town: a white lab with a copper dome on the beach, the sea breaking
    /// beside it and a pennant in the sea wind.
    static func rowanLab(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 38
        s.ground({ x, z in x + z >= 11 ? 0 : 1 }, top: { x, z, _ in
            x + z >= 9 ? water(x, z, phase, rgb(0x3E9ADA)) : rgb(0xF0DEA6).mixed(with: rgb(0xDCC88A), h(x, z, 345))
        }, side: rgb(0xB89A5C))
        let wall = rgb(0xF6F8FA), pane = rgb(0x7FB8E6)
        for x in 0...4 { for z in 0...3 { for y in 1...3 {
            let window = y == 2 && (x == 1 || x == 3 || z == 1 || z == 2)
            s.add(x, y, z, wall, left: window && z == 3 ? pane : nil, right: window && x == 4 ? pane : nil)
        } } }
        for x in 0...4 { for z in 0...3 { s.add(x, 4, z, rgb(0xC8D0D8)) } }
        s.box(1...3, 5...5, 1...2, rgb(0xD87A4A))
        s.add(2, 6, 1, rgb(0xD87A4A)); s.add(2, 6, 2, rgb(0xD87A4A))
        s.add(4, 1, 1, rgb(0x5A4A3A), right: rgb(0x5A4A3A))
        s.draw(&canvas)
        canvas.outline(rgb(0x1E3A52))
        let (fx, fy) = s.point(2.5, 1.5, 7)
        flag(&canvas, fx, fy, phase, rgb(0xE8503A))
    }

    /// The P2 Laboratory: a dark Team Plasma bunker on a rocky islet off Route 17, four Drives (Shock, Burn, Douse,
    /// Chill) lit in a row on its roof, a beam of light from the central one, the sea round it.
    static func p2Laboratory(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 40
        s.ground({ x, z in (x - 3) * (x - 3) + (z - 3) * (z - 3) > 20 ? 0 : 1 }, top: { x, z, _ in
            (x - 3) * (x - 3) + (z - 3) * (z - 3) > 14 ? rgb(0x7A7A82).mixed(with: rgb(0x5E5E68), h(x, z, 346)) : rgb(0x4A5260)
        }, side: rgb(0x3A3E48))
        for x in 0...7 { for z in 0...7 where (x - 3) * (x - 3) + (z - 3) * (z - 3) > 20 {
            s.add(x, 0, z, water(x, z, phase, rgb(0x2E6AA8)))
        } }
        let steel = rgb(0x6A7488)
        for x in 1...5 { for z in 1...5 { for y in 1...3 {
            let slit = y == 2 && ((x + z) % 2 == 0)
            s.add(x, y, z, steel.mixed(with: rgb(0x4A5468), h(x + y, z, 347) * 0.5),
                  left: slit && z == 5 ? rgb(0xB9D8FF) : nil, right: slit && x == 5 ? rgb(0xB9D8FF) : nil)
        } } }
        for x in 1...5 { for z in 1...5 { s.add(x, 4, z, rgb(0x3E4658)) } }
        s.add(3, 1, 5, rgb(0x20242E), left: rgb(0x20242E)); s.add(3, 2, 5, rgb(0x20242E), left: rgb(0x20242E))
        s.draw(&canvas)
        canvas.outline(rgb(0x14161E))
        let drives = [rgb(0xF2D030), rgb(0xE8503A), rgb(0x4A9AF0), rgb(0x9AE0F0)]
        for (i, c) in drives.enumerated() {
            let (dx, dy) = s.point(1.6 + Double(i) * 1.1, 3, 5.1)
            canvas.ball(dx, dy, 1.5 + 0.4 * max(0, sin(phase * 2 + Double(i))), c, gloss: 0)
        }
        let (bx, by) = s.point(3.4, 3, 5.2)
        canvas.line(bx, by, bx, by - 14 - 4 * sin(phase), width: 1.2, rgb(0xE8D8FF))
        canvas.sparkle(bx, by - 15, 1 + 1.6 * max(0, sin(phase * 2)), rgb(0xFFFFFF))
    }
}
