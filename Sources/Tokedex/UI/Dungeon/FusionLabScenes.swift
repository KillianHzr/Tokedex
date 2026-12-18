import Foundation

extension DungeonSprites {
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
}
