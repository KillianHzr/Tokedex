import Foundation

extension DungeonSprites {
    /// Dyna Tree Hill: a bright grassy peninsula in blue water, one huge pear-shaped raspberry-pink tree with red berries on a thick root-footed trunk, yellow flowers in the grass.
    static func dynaTreeHillLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 42
        func dist(_ x: Int, _ z: Int) -> Double { hypot(Double(x) + 0.5 - 4, Double(z) + 0.5 - 4) }
        func isLand(_ x: Int, _ z: Int) -> Bool { dist(x, z) < 3.2 || (x >= 6 && (3...4).contains(z)) }
        s.ground({ x, z in isLand(x, z) ? 2 : 1 }, top: { x, z, _ in
            isLand(x, z) ? rgb(0x7CCB40).mixed(with: rgb(0x5AB038), h(x, z, 501)) : water(x, z, 0, rgb(0x2A5AA0))
        }, side: rgb(0x9A8A78))
        let bark = rgb(0x7A4A38)
        for y in 2...5 { for x in 3...4 { for z in 3...4 { s.add(x, y, z, bark.mixed(with: .white, Double(y) * 0.02)) } } }
        for (x, z) in [(2, 3), (2, 4), (5, 3), (5, 4), (3, 2), (4, 2), (3, 5), (4, 5)] { s.add(x, 2, z, bark.mixed(with: .black, 0.1)) }
        for y in 6...11 {
            let c = y <= 7 ? rgb(0xC83C70) : y <= 9 ? rgb(0xE0507A) : y == 10 ? rgb(0xF08AAE) : rgb(0xFAD8E6)
            let k = Double(y) + 0.5 - 9
            for x in 0..<8 { for z in 0..<8 {
                let d = dist(x, z), r = 3.2 * (1 - k * k / 10.5).squareRoot()
                guard d < r else { continue }
                if d > r - 1.1 && h(x * 7 + y, z, 502) > 0.84 { s.add(x, y, z, rgb(0xE83040), glow: true) } else { s.add(x, y, z, c.mixed(with: .white, h(x, z + y, 503) * 0.1)) }
            } }
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E2A3A))
        for (x, z) in [(6.0, 5.2), (5.2, 6.3), (2.2, 6.0), (6.6, 3.0), (1.5, 5.2), (4.2, 6.6)] {
            let (fx, fy) = s.point(x, z, 2)
            canvas.set(Int(fx), Int(fy), rgb(0xF8D840))
        }
    }

    /// Master Dojo: a low two-storey hall under a big orange-gold tiled roof with upswept eaves and a small crest on its ridge, brown pillars, cream walls, two red lanterns by the door, a dirt path and a few bamboo.
    static func masterDojoLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 42
        let dirt: Set<Int> = [3 * 8 + 6, 4 * 8 + 6, 2 * 8 + 7, 3 * 8 + 7, 4 * 8 + 7, 1 * 8 + 7]
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            dirt.contains(x * 8 + z) ? rgb(0xD8A068).mixed(with: rgb(0xC48E58), h(x, z, 504)) : rgb(0x78B040).mixed(with: rgb(0x62A038), h(x, z, 504))
        }, side: rgb(0x8A5A30))
        let cream = rgb(0xF2E4C8), wood = rgb(0x8A5A3A), pane = rgb(0x6A584C)
        s.box(1...6, 1...3, 1...5, cream)
        for y in 1...3 { for (x, z) in [(1, 5), (6, 5), (6, 1), (6, 3), (1, 1), (2, 5), (5, 5)] { s.add(x, y, z, wood) } }
        for y in 1...3 { for x in 3...4 { s.add(x, y, 5, rgb(0x4A3A34)) } }
        s.add(6, 2, 4, pane); s.add(6, 2, 2, pane)
        func tile(_ x: Int, _ y: Int, _ z: Int) { s.add(x, y, z, rgb(0xE8903A).mixed(with: rgb(0xC06A28), h(x, z + y, 505) * 0.5)) }
        for x in 0...7 { for z in 0...6 { tile(x, 4, z) } }
        s.box(2...5, 5...7, 2...4, cream)
        for y in 5...7 { for (x, z) in [(2, 2), (5, 2), (2, 4), (5, 4)] { s.add(x, y, z, wood) } }
        s.add(3, 6, 4, pane); s.add(4, 6, 4, pane); s.add(5, 6, 3, pane)
        for x in 1...6 { for z in 1...5 { tile(x, 8, z) } }
        for x in 2...5 { for z in 2...4 { tile(x, 9, z) } }
        let gold = rgb(0xE8B450)
        for x in 2...5 { s.add(x, 10, 3, gold) }
        s.add(2, 11, 3, gold); s.add(5, 11, 3, gold)
        for (x, z) in [(0, 6), (7, 6), (7, 0), (0, 0)] { s.add(x, 5, z, gold) }
        for (x, z) in [(2, 6), (5, 6)] { s.add(x, 3, z, rgb(0xD83A30), glow: true) }
        for y in 1...4 { s.add(7, y, 7, y % 2 == 0 ? rgb(0x6A9A38) : rgb(0x9AC45A)) }
        for y in 1...2 { s.add(6, y, 7, y % 2 == 0 ? rgb(0x5E8A30) : rgb(0x8AB44A)) }
        s.draw(&canvas)
        let (ex, ey) = s.point(4, 5, 9.2)
        canvas.ball(ex, ey, 3.4, rgb(0xC8C4CC), gloss: 0.1)
        canvas.ball(ex, ey, 1.9, rgb(0xF4B848), gloss: 0)
        canvas.outline(rgb(0x2E1A12))
    }

    /// Crown Shrine: a gothic grey-blue stone chapel under snow, two tall pointed windows either side of a dark portal, a small gable, a stair and balustrade, bare dark trees and a giant white-blue ice tree rising behind the roof.
    static func crownShrineLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 42
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xB4C0E4).mixed(with: rgb(0x98A6D6), h(x, z, 506)) }, side: rgb(0x6A7AA8))
        let ice = rgb(0xB8D4F0), stone = rgb(0x8088A4), dark = rgb(0x5A607C), snow = rgb(0xEEF4FC), glass = rgb(0xA8A8D8)
        let iceDark = rgb(0x7A9CC8), iceLight = rgb(0xE4F0FC)
        var trunk: [(Int, Int, Int)] = []
        for y in 1...7 { for x in 2...3 { for z in 0...1 { trunk.append((x, y, z)) } } }
        for (x, y, z) in [(1, 8, 0), (2, 8, 0), (3, 8, 0), (1, 9, 0), (0, 10, 0), (0, 11, 0), (0, 10, 1), (1, 9, 1), (1, 10, 0), (2, 9, 0), (3, 9, 0), (3, 10, 0),
                          (4, 8, 0), (4, 9, 0), (5, 10, 0), (6, 10, 0), (6, 11, 0), (7, 11, 0)] { trunk.append((x, y, z)) }
        for (x, y, z) in trunk { s.add(x, y, z, ice.mixed(with: iceLight, h(x + z, y, 507) * 0.5), left: iceDark.mixed(with: ice, 0.35), right: iceDark) }
        for x in 0...7 { for z in 2...6 { s.add(x, 1, z, dark.mixed(with: .white, 0.08)) } }
        for x in 0...7 { for z in 2...5 { for y in 2...6 { s.add(x, y, z, stone.mixed(with: dark, h(x + y, z, 508) * 0.35)) } } }
        for x in [1, 2, 5, 6] { for y in 3...5 { s.add(x, y, 5, glass.mixed(with: .white, x == 2 || x == 5 ? 0.2 : 0), glow: true) } }
        for x in [1, 2, 5, 6] { s.add(x, 6, 5, stone.mixed(with: .white, 0.2)) }
        for y in 3...5 { for z in [2, 4] { s.add(7, y, z, glass, glow: true) } }
        for x in 3...4 { for y in 2...5 { s.add(x, y, 5, rgb(0x34305A)) } }
        for x in 3...4 { s.add(x, 6, 5, stone.mixed(with: .white, 0.2)) }
        for x in 0...7 { for z in 2...5 { s.add(x, 7, z, snow.mixed(with: stone, h(x, z, 509) * 0.25)) } }
        for x in 3...4 { for z in 4...5 { for y in 7...8 { s.add(x, y, z, stone) } } }
        for x in 3...4 { s.add(x, 9, 4, snow) }
        s.add(3, 9, 5, snow)
        for (x, z) in [(0, 2), (7, 2), (0, 5), (7, 5)] { s.add(x, 8, z, stone.mixed(with: .white, 0.12)) }
        for x in [0, 1, 2, 5, 6, 7] { s.add(x, 2, 6, stone.mixed(with: .white, 0.1)) }
        for x in [0, 7] { s.add(x, 3, 6, dark) }
        for x in 3...4 { s.add(x, 1, 7, dark.mixed(with: .white, 0.15)) }
        for y in 1...3 { s.add(0, y, 7, rgb(0x2A2A3A)) }
        for (x, y, z) in [(0, 4, 7), (0, 4, 6), (0, 3, 6)] { s.add(x, y, z, rgb(0x2A2A3A)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E2E4A))
        for (x, y, z, dx, dy) in [(0, 11, 0, -4.0, -4.0), (0, 11, 0, 3.0, -4.0), (0, 11, 0, -1.0, -5.0), (3, 10, 0, -2.0, -6.0), (3, 10, 0, 3.0, -5.0),
                                  (6, 11, 0, 2.0, -5.0), (6, 11, 0, -3.0, -4.0), (7, 11, 0, 4.0, -3.0), (1, 9, 0, -5.0, -3.0), (5, 10, 0, 0.0, -5.0)] {
            let p = s.point(Double(x) + 0.5, Double(z) + 0.5, Double(y) + 1)
            canvas.line(p.0, p.1, p.0 + dx, p.1 + dy, width: 1, iceLight)
        }
        for i in 0..<9 { canvas.ball(h(i, 0, 510) * 62, 4 + h(i, 1, 510) * 54, 0.9, rgb(0xFFFFFF), gloss: 0) }
    }

    /// Split-Decision Ruins: two stone porticos in the snow, one ochre-yellow and one crimson, each on two round columns under a square lintel of dotted rows, a two-colour stair between them up to a dotted door, snow on the steps.
    static func splitDecisionRuinsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 42
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xF0F6FC).mixed(with: rgb(0xD4E2EE), h(x, z, 511)) }, side: rgb(0x6A6458))
        let ochre = rgb(0xBCA23C), crimson = rgb(0xB8444E), snow = rgb(0xF4F8FF)
        func tone(_ x: Int) -> C { x < 4 ? ochre : crimson }
        let rock = rgb(0x4A5568)
        for (x0, hgt) in [(0, 4), (6, 5)] { for x in x0...(x0 + 1) { for z in 0...1 { for y in 1...hgt {
            s.add(x, y, z, rock.mixed(with: rgb(0x3A4458), h(x + y, z, 512)))
        } } } }
        for x in [0, 1, 6, 7] { s.add(x, x < 2 ? 5 : 6, 0, snow) }
        for x in 0...7 { for y in 4...8 { s.add(x, y, 2, tone(x).mixed(with: .black, 0.5)) } }
        for x in 3...4 { for y in 4...7 { s.add(x, y, 2, tone(x).mixed(with: .black, 0.72)) } }
        for x in [0, 1, 2, 5, 6, 7] { for z in 2...5 { for y in 1...3 { s.add(x, y, z, tone(x)) } } }
        for (z, hgt) in [(2, 3), (3, 3), (4, 3), (5, 3), (6, 2), (7, 1)] { for x in 3...4 { for y in 1...hgt { s.add(x, y, z, y == hgt && z > 2 ? tone(x).mixed(with: .white, 0.3) : tone(x)) } } }
        for x in [0, 2, 5, 7] { for y in 4...7 { s.add(x, y, 4, tone(x).mixed(with: .white, 0.2)) } }
        for x in [0, 1, 2, 5, 6, 7] { for z in 3...5 { for y in 8...9 { s.add(x, y, z, tone(x).mixed(with: .white, 0.05)) } } }
        for x in [0, 1, 2, 5, 6, 7] { for z in 3...5 where h(x, z, 513) > 0.5 { s.add(x, 10, z, snow) } }
        s.draw(&canvas)
        for x in [0, 1, 2, 5, 6, 7] {
            let (dx, dy) = s.point(Double(x) + 0.5, 6, 8.4)
            canvas.ball(dx, dy, 0.6, x < 4 ? rgb(0x5A4A18) : rgb(0x5E2228), gloss: 0)
        }
        canvas.outline(rgb(0x2A3040))
    }
}
