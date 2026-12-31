import Foundation

extension DungeonSprites {
    private static func inGrid(_ x: Int, _ z: Int) -> Bool { (0..<8).contains(x) && (0..<8).contains(z) }

    private static func bellShroom(_ s: inout Scene, _ x: Int, _ z: Int, ground: Int, stem: Int, cap: C, stemColor: C) {
        for y in ground..<(ground + stem) { s.add(x, y, z, stemColor, glow: true) }
        let top = ground + stem
        for dx in -1...1 { for dz in -1...1 where inGrid(x + dx, z + dz) { s.add(x + dx, top, z + dz, cap.mixed(with: .black, 0.15), glow: true) } }
        for (dx, dz) in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)] where inGrid(x + dx, z + dz) { s.add(x + dx, top + 1, z + dz, cap, glow: true) }
        s.add(x, top + 2, z, cap.mixed(with: .white, 0.4), glow: true)
    }

    private static func tinyShroom(_ s: inout Scene, _ x: Int, _ y: Int, _ z: Int, _ cap: C) {
        s.add(x, y, z, rgb(0xE8E4D0))
        s.add(x, y + 1, z, cap, glow: true)
    }

    /// The Glimwood Tangle of the Stadium card and the anime: a blue-green night wood, two big mossy trunks under dark leaves,
    /// tall bell mushrooms glowing mint and turquoise, small red, pink and yellow ones in the moss.
    static func glimwoodTangleLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            h(x, z, 520) > 0.7 ? rgb(0x2E6A4A) : rgb(0x1C4048).mixed(with: rgb(0x16303C), h(x, z, 521))
        }, side: rgb(0x14262E))
        for (x0, z0, hgt) in [(0, 0, 8), (5, 0, 7)] {
            for x in x0...(x0 + 1) { for z in z0...(z0 + 1) { for y in 1...hgt {
                s.add(x, y, z, rgb(0x56603A).mixed(with: rgb(0x3E4A2E), h(x + y, z, 522)), left: rgb(0x424E30), right: rgb(0x2C3624))
            } } }
            for dx in -1...2 { for dz in -1...2 where inGrid(x0 + dx, z0 + dz) {
                s.add(x0 + dx, hgt + 1, z0 + dz, rgb(0x1E4A44).mixed(with: rgb(0x2C6A4C), h(x0 + dx, z0 + dz, 523)))
            } }
            s.add(x0, hgt + 2, z0, rgb(0x2C6A4C)); s.add(x0 + 1, hgt + 2, z0 + 1, rgb(0x1E4A44))
        }
        for (x, z) in [(2, 1), (1, 2), (4, 0), (7, 2)] { s.add(x, 1, z, rgb(0x56603A)) }
        for (x, z) in [(3, 4), (7, 6), (5, 4), (2, 7), (6, 7)] { s.add(x, 1, z, rgb(0x3E8A4A)) }
        bellShroom(&s, 1, 5, ground: 1, stem: 5, cap: rgb(0x8CFF96), stemColor: rgb(0xBFFFB0))
        tinyShroom(&s, 5, 1, 6, rgb(0x58E8D4))
        bellShroom(&s, 6, 3, ground: 1, stem: 5, cap: rgb(0x7CF0B0), stemColor: rgb(0xB8FFD4))
        bellShroom(&s, 3, 2, ground: 1, stem: 3, cap: rgb(0x50D8E8), stemColor: rgb(0x9CE8F0))
        tinyShroom(&s, 4, 1, 5, rgb(0xE83A3A))
        tinyShroom(&s, 3, 1, 6, rgb(0xFF5AC0))
        tinyShroom(&s, 7, 1, 5, rgb(0xFFD040))
        tinyShroom(&s, 3, 1, 1, rgb(0xE83A3A))
        s.draw(&canvas)
        canvas.outline(rgb(0x0A1A1E))
        for (x, y) in [(22.0, 10.0), (54.0, 8.0), (44.0, 24.0), (10.0, 28.0)] { canvas.ball(x, y, 0.9, rgb(0xD8FFE0), gloss: 0) }
    }

    /// The Slumbering Weald altar of the anime: a broken pale stone arch over a round plinth where a rusted sword
    /// and shield stand, two stone rings floating loose, pale trees and a blue-green mist.
    static func slumberingWealdLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let stone = rgb(0xA4CCC8), moss = rgb(0x6AA898), rust = rgb(0xA0623C)
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x6CB8A4).mixed(with: rgb(0x5AA494), h(x, z, 530)) }, side: rgb(0x3E7A74))
        for x in 1...6 { for z in 2...5 {
            s.add(x, 1, z, stone.mixed(with: moss, h(x, z, 531) * 0.5), left: stone.mixed(with: .black, 0.22), right: stone.mixed(with: .black, 0.42))
        } }
        for x in 3...4 { s.add(x, 1, 6, stone); s.add(x, 1, 7, stone.mixed(with: moss, 0.3)) }
        for x in 3...4 { for z in 3...4 { s.add(x, 2, z, stone.mixed(with: .white, 0.2)) } }
        for z in 2...3 {
            for y in 2...8 { s.add(1, y, z, stone) }
            for y in 2...6 { s.add(6, y, z, stone) }
            s.add(2, 9, z, stone); s.add(3, 10, z, stone); s.add(4, 10, z, stone.mixed(with: .white, 0.15))
        }
        s.add(6, 7, 2, stone.mixed(with: moss, 0.5))
        s.add(1, 2, 5, stone); s.add(6, 2, 5, stone); s.add(6, 3, 5, stone); s.add(1, 3, 5, stone.mixed(with: moss, 0.4))
        s.add(3, 3, 3, rust); s.add(3, 4, 3, rust.mixed(with: rgb(0xB4C0C8), 0.5))
        s.add(4, 3, 4, rust.mixed(with: rgb(0x6A7C98), 0.4))
        for (x, z, hgt) in [(0, 6, 5), (7, 1, 7)] {
            for y in 1...hgt { s.add(x, y, z, rgb(0x8AB4AC), left: rgb(0x78A29C), right: rgb(0x5E8A88)) }
            for dx in -1...1 { for dz in -1...1 where inGrid(x + dx, z + dz) {
                s.add(x + dx, hgt + 1, z + dz, rgb(0x8AE0CC).mixed(with: rgb(0x6AC8B8), h(x + dx, z + dz, 532)))
                if dx == 0 || dz == 0 { s.add(x + dx, hgt + 2, z + dz, rgb(0xA8F0DC)) }
            } }
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E4A4C))
        for (x, y, r) in [(5.6, 10.6, 5.0), (3.6, 12.6, 3.4)] {
            let (px, py) = s.point(x, 3, y)
            canvas.path((0...16).map { k in
                let a = Double(k) / 16 * 2 * Double.pi
                return (px + cos(a) * r, py + sin(a) * r)
            }, width: 1.8, rgb(0xD8F0EC))
        }
        for (x, y, r) in [(12.0, 52.0, 2.6), (50.0, 53.0, 2.8)] {
            canvas.ellipse(x, y, r * 1.7, r * 0.6, rgb(0xD4F4EC), flat: true)
        }
    }

    /// The reactor hall under the Galar stadium, cut open: a dark mauve floor, two rose-red walls, an arc of tall glass
    /// tubes glowing yellow-white at the back, and a low round stage carrying the cracked black shell with violet glints.
    static func energyPlantLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let wall = rgb(0xE0506E), floor = rgb(0x4E3446)
        for x in 0..<8 { for z in 0..<8 {
            if x == 0 || z == 0 {
                for y in 0...8 { s.add(x, y, z, wall.mixed(with: rgb(0xC03C5A), h(x + y, z, 540) * 0.4), left: rgb(0xC44862), right: rgb(0x9A3050)) }
            } else {
                s.add(x, 0, z, floor.mixed(with: rgb(0x3E2838), h(x, z, 541)))
                if x == 7 || z == 7 { s.add(x, 1, z, rgb(0xD890A4)) }
            }
        } }
        s.draw(&canvas)
        var tubes: [(Double, Double, Double)] = []
        for (k, hgt) in [7.0, 5.0, 8.0, 5.0, 7.0, 6.0].enumerated() { tubes.append((1.5 + Double(k), 1.5, hgt)) }
        for (k, hgt) in [5.0, 7.0, 5.0, 8.0, 6.0].enumerated() { tubes.append((1.5, 2.5 + Double(k), hgt)) }
        tubes.sort { $0.0 + $0.1 < $1.0 + $1.1 }
        for (x, z, hgt) in tubes {
            let (px, bottom) = s.point(x, z, 1)
            let top = s.point(x, z, 1 + hgt).1
            canvas.line(px, bottom, px, top, width: 4.2, rgb(0xFFB848))
            canvas.ball(px, top, 2.1, rgb(0xFFB848), gloss: 0)
            canvas.line(px, bottom, px, top, width: 2.8, rgb(0xFFF4C8))
            canvas.ball(px, top, 1.4, rgb(0xFFF4C8), gloss: 0)
            canvas.line(px + 0.3, bottom - 1, px + 0.3, top + 1, width: 1.0, rgb(0xFFD468))
            canvas.line(px - 0.8, bottom - 1, px - 0.8, top + 1, width: 0.6, rgb(0xFFFFFF))
            for k in [0.35, 0.7] {
                canvas.ellipse(px, bottom + (top - bottom) * k, 1.9, 0.8, rgb(0xC86A7C), flat: true)
            }
            canvas.ellipse(px, bottom, 2.8, 1.3, rgb(0x5A3A4C), flat: true)
        }
        s = Scene()
        s.base = 38
        for x in 3...6 { for z in 3...6 {
            let dx = Double(x) - 4.5, dz = Double(z) - 4.5
            guard dx * dx + dz * dz <= 5.5 else { continue }
            s.add(x, 1, z, rgb(0x9A3E58), left: rgb(0x7A2E46), right: rgb(0x5E2236))
            s.add(x, 2, z, x == 4 || x == 5 ? rgb(0xE86878) : rgb(0xB04A62), left: rgb(0x7A2E46), right: rgb(0x5E2236))
        } }
        let shell = rgb(0x2A2034), violet = rgb(0xA060E0)
        for x in 3...5 { for z in 3...5 {
            let ring = x != 4 || z != 4
            s.add(x, 3, z, ring ? shell : violet, left: rgb(0x3E2E52), right: rgb(0x1A1424), glow: !ring)
        } }
        for (x, z, y) in [(3, 3, 4), (4, 3, 4), (5, 3, 4), (3, 4, 4), (3, 5, 4), (3, 3, 5), (4, 3, 5), (3, 4, 5)] {
            s.add(x, y, z, shell, left: rgb(0x3E2E52), right: rgb(0x1A1424))
        }
        s.add(5, 3, 3, violet, glow: true); s.add(3, 5, 3, violet.mixed(with: .white, 0.2), glow: true)
        s.add(6, 3, 6, shell); s.add(2, 3, 5, shell)
        s.draw(&canvas)
        canvas.outline(rgb(0x2A0E1A))
    }

    /// The Okoya Forest of the film: a huge banyan with a wide flat bright-green crown on a massive grey-green trunk
    /// hung with vines, pale violet healing water running down it, blue cliffs and dense jungle behind.
    static func okoyaForestLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let pool: Set<[Int]> = [[3, 5], [4, 5], [3, 6], [4, 6], [5, 5]]
        s.ground({ x, z in x == 0 || z == 0 ? 5 + Int(h(x, z, 550) * 2) : (x == 1 || z == 1 ? 3 : 1) }, top: { x, z, y in
            if y >= 2 { return y >= 4 ? rgb(0x3EA040) : rgb(0x8AA4C0).mixed(with: rgb(0x6E8CAC), h(x, z, 551)) }
            return pool.contains([x, z]) ? rgb(0xC8A8F4) : rgb(0x3EA040).mixed(with: rgb(0x2E8A38), h(x, z, 552))
        }, side: rgb(0x6E8CAC))
        for (x, z) in [(6, 1), (1, 6), (7, 3), (3, 7), (6, 6), (7, 6), (5, 7)] { s.add(x, 1, z, rgb(0x2E8A38)); s.add(x, 2, z, rgb(0x3EA040)) }
        let bark = rgb(0x7E8E76)
        for y in 1...2 { for x in 2...5 { for z in 2...5 where !((x == 2 || x == 5) && (z == 2 || z == 5)) {
            s.add(x, y, z, bark.mixed(with: rgb(0x62725E), h(x + y, z, 553)), left: rgb(0x6E7E68), right: rgb(0x4E5C4A))
        } } }
        for y in 3...8 { for x in 3...4 { for z in 3...4 {
            let drip = y % 3 != 0
            s.add(x, y, z, bark.mixed(with: rgb(0x62725E), h(x + y, z, 553)),
                  left: drip && z == 4 ? rgb(0xCDA8F8) : rgb(0x6E7E68), right: drip && x == 4 ? rgb(0xB890E8) : rgb(0x4E5C4A))
        } } }
        for x in 0...7 { for z in 0...7 {
            let d = hypot(Double(x) - 3.5, Double(z) - 3.5)
            guard d < 4.3 else { continue }
            let c = rgb(0x4CCC3C).mixed(with: rgb(0x78D83C), h(x, z, 554))
            s.add(x, 9, z, c.mixed(with: .black, 0.12))
            if d < 3.6 { s.add(x, 10, z, c) }
            if d < 2.4 { s.add(x, 11, z, c.mixed(with: rgb(0xC8F060), 0.45)) }
        } }
        s.draw(&canvas)
        for (x, z) in [(7.5, 4.0), (6.0, 7.2), (4.5, 8.0), (2.0, 7.5), (8.0, 2.0)] {
            let (px, py) = s.point(x, z, 9)
            canvas.line(px, py, px - 0.5, py + 7 + h(Int(x * 2), Int(z), 555) * 7, width: 1.3, rgb(0x2E6A32))
        }
        canvas.outline(rgb(0x14381C))
    }
}
