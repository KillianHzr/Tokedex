import Foundation

extension DungeonSprites {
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
