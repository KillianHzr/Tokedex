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
}
