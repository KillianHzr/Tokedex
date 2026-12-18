import Foundation

extension DungeonSprites {
    /// The shared Alola ruin hall in section: wooden floor, two stone walls with an ochre frieze, a stepped shrine in the corner with a stair on each side and a crown of leaves and red berries.
    private static func ruinsHall(wall: C, leaf: C, brick: Bool = false, seed: Int,
                                  pool: (Int, Int) -> Bool = { _, _ in false },
                                  tint: (Int, Int, Int) -> C? = { _, _, _ in nil }) -> Scene {
        var s = Scene()
        s.base = 34
        let stone = rgb(0x8A8C86)
        for x in 0..<8 { for z in 0..<8 {
            if pool(x, z) {
                s.add(x, 0, z, water(x, z, 0, rgb(0x4AA0C8)))
                continue
            }
            s.add(x, 0, z, rgb(0x7A5A38))
            s.add(x, 1, z, rgb(0xC09A66).mixed(with: rgb(0xA98350), (x + z).isMultiple(of: 2) ? 0.0 : 0.6).mixed(with: rgb(0x8A6A40), h(x, z, seed) * 0.25))
            if x == 0 || z == 0 {
                for y in 2...8 {
                    var c = tint(x, y, z) ?? wall.mixed(with: rgb(0x20262A), h(x + y, z + y, seed + 1) * 0.35)
                    if brick && y.isMultiple(of: 2) { c = c.mixed(with: .black, 0.18) }
                    if y == 8 { c = (x + z).isMultiple(of: 2) ? rgb(0x9A7A3A) : rgb(0x6E4E2A) }
                    s.add(x, y, z, c, left: c.mixed(with: .black, 0.1), right: c.mixed(with: .black, 0.2))
                }
            }
        } }
        for x in 1...3 { for z in 1...3 { for y in 2...3 { s.add(x, y, z, stone.mixed(with: rgb(0xA4A69E), h(x + y, z, seed + 2) * 0.5)) } } }
        for k in 1...2 { s.add(k, 2, 4, stone); s.add(4, 2, k, stone) }
        s.box(2...2, 4...5, 2...2, rgb(0x6E7068))
        for (x, y, z) in [(1, 4, 2), (3, 4, 2), (2, 4, 1), (2, 4, 3), (2, 5, 1), (1, 5, 2), (3, 5, 2), (2, 5, 3)] { s.add(x, y, z, leaf.mixed(with: .white, y == 5 ? 0.15 : 0)) }
        s.add(2, 6, 2, leaf.mixed(with: .white, 0.2))
        return s
    }

    private static func berries(_ canvas: inout EggCanvas, _ s: Scene) {
        for (x, z, y) in [(2.5, 3.6, 6.0), (3.6, 2.5, 6.0), (2.5, 2.5, 7.4)] {
            let (px, py) = s.point(x, z, y)
            canvas.ball(px, py, 0.9, rgb(0xE03A30), gloss: 0.4)
        }
    }

    private static func bolt(_ canvas: inout EggCanvas, _ x: Double, _ y: Double, _ k: Double) {
        let pts = [(2.0, 0.0), (-1.0, 4.5), (1.0, 4.5), (-2.0, 10.0), (3.0, 3.5), (0.5, 3.5), (2.5, 0.0)].map { (x + $0.0 * k, y + $0.1 * k) }
        canvas.polygon(pts, rgb(0xF4D03A), shade: false)
    }

    /// The Ruins of Conflict hall in section: mossy green-grey walls with ivy, yellow Togedemaru bolts on both, tufts of dry grass on the floor, the shrine with its leaf crown and red berries.
    static func ruinsOfConflictLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = ruinsHall(wall: rgb(0x5C6A5C), leaf: rgb(0x3E8A3A), seed: 601, tint: { x, y, z in
            let n = h(x + 3 * y, z + y, 602)
            return y <= 6 && n > 0.6 ? rgb(0x4E7A40).mixed(with: rgb(0x3E6A34), h(x, z, 603)) : nil
        })
        for (x, z) in [(6, 2), (2, 6), (6, 5), (4, 6), (5, 7), (7, 3), (3, 7)] {
            s.add(x, 2, z, rgb(0xC8B060), left: rgb(0xA89048), right: rgb(0x8A7438))
            if (x + z) % 2 == 1 { s.add(x, 3, z, rgb(0xE0CC78), left: rgb(0xB89E50), right: rgb(0x8A7438)) }
        }
        s.draw(&canvas)
        let (ax, ay) = s.point(1, 5.5, 6.5)
        bolt(&canvas, ax, ay, 0.8)
        let (bx, by) = s.point(1, 3.2, 6)
        bolt(&canvas, bx, by, 0.55)
        let (cx, cy) = s.point(5.5, 1, 6.5)
        bolt(&canvas, cx - 1, cy, 0.8)
        let (dx, dy) = s.point(3.2, 1, 6)
        bolt(&canvas, dx - 1, dy, 0.55)
        berries(&canvas, s)
        canvas.outline(rgb(0x1C2A20))
    }

    /// The Ruins of Life hall in section: grey-blue walls, flowering bushes with pink blossoms along both, the shrine with its leaf crown and a pink banner on top.
    static func ruinsOfLifeLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = ruinsHall(wall: rgb(0x6B7078), leaf: rgb(0x4E9A4A), seed: 611)
        let bush = rgb(0x4E9A4A), bloom = rgb(0xE8789C)
        for (x, z) in [(1, 5), (1, 6), (1, 7), (2, 7), (2, 6), (5, 1), (6, 1), (7, 1), (7, 2), (6, 2), (1, 4), (4, 1)] {
            s.add(x, 2, z, bush.mixed(with: rgb(0x3A8A3A), h(x, z, 612)))
            s.add(x, 3, z, h(x, z, 613) > 0.35 ? bloom : bush.mixed(with: .white, 0.1))
        }
        for (x, z) in [(1, 7), (7, 1), (1, 6), (6, 1), (1, 5), (5, 1)] { s.add(x, 4, z, bloom.mixed(with: .white, 0.2)) }
        s.add(2, 7, 2, rgb(0xC65C8E))
        s.draw(&canvas)
        for (x, z, y) in [(1.5, 6.5, 4.0), (6.5, 1.5, 4.0), (1.5, 5.5, 3.6), (5.5, 1.5, 3.6)] {
            let (px, py) = s.point(x, z, y)
            canvas.ball(px, py, 0.9, bloom.mixed(with: .white, 0.15), gloss: 0.3)
        }
        berries(&canvas, s)
        canvas.outline(rgb(0x1E2228))
    }

    /// The Ruins of Abundance hall in section, the barest of the four: dark grey-green brick walls with nothing on them, bare wooden floor, the shrine with a crown of deep green leaves.
    static func ruinsOfAbundanceLore(_ t: Double, _ canvas: inout EggCanvas) {
        let s = ruinsHall(wall: rgb(0x4A5448), leaf: rgb(0x2F6A34), brick: true, seed: 621)
        s.draw(&canvas)
        berries(&canvas, s)
        canvas.outline(rgb(0x161C16))
    }

    /// The Ruins of Hope hall in section: blue-green walls, a recessed pool of blue water on each side with round lily pads, the shrine with its leaf crown.
    static func ruinsOfHopeLore(_ t: Double, _ canvas: inout EggCanvas) {
        let s = ruinsHall(wall: rgb(0x4F6A6C), leaf: rgb(0x3E8A5A), seed: 631, pool: { x, z in
            (1...3).contains(x) && (5...7).contains(z) || (1...3).contains(z) && (5...7).contains(x)
        })
        s.draw(&canvas)
        for (x, z, r) in [(2.0, 6.0, 2.8), (3.0, 7.4, 1.9), (6.0, 2.0, 2.8), (7.4, 3.0, 1.9), (1.6, 7.4, 1.6), (7.4, 1.6, 1.6)] {
            let (px, py) = s.point(x, z, 1)
            canvas.ellipse(px, py, r, r * 0.5, rgb(0x3E9A8A), flat: true)
            canvas.ellipse(px, py - 0.3, r * 0.6, r * 0.3, rgb(0x5CBAA0), flat: true)
        }
        berries(&canvas, s)
        canvas.outline(rgb(0x14262A))
    }

    /// The abandoned Thrifty Megamart in section: brown-red tiled floor, two tall blue-green walls with a lit upper band, standing shelves of goods along them with one leaning and one fallen, two big grey cash registers with black belts in front, torn kraft cartons piled in the aisle.
    static func thriftyMegamartAbandonedSiteLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 34
        let teal = rgb(0x2F7A78), shelf = rgb(0x3E7C86), kraft = rgb(0xB58A55)
        let goods = [rgb(0xE86A8A), rgb(0x4A8AE0), rgb(0xF0F0E8), rgb(0xE8A030)]
        let gray = rgb(0x9AA0A6), belt = rgb(0x2A2A30)
        for x in 0..<8 { for z in 0..<8 {
            let tile = rgb(0x7A4438).mixed(with: rgb(0xA86A54), (x + z).isMultiple(of: 2) ? 0 : 1).mixed(with: .black, h(x, z, 701) * 0.12)
            s.add(x, 0, z, rgb(0x4A2A24))
            s.add(x, 1, z, tile)
            if x == 0 || z == 0 {
                for y in 2...7 {
                    let c = (y <= 3 ? teal.mixed(with: .black, 0.2) : teal).mixed(with: rgb(0x1E4A4A), h(x + y, z, 702) * 0.4)
                    s.add(x, y, z, y == 7 ? rgb(0x6AB0A8) : c)
                }
            }
        } }
        func rack(_ xs: ClosedRange<Int>, _ zs: ClosedRange<Int>, _ h3: Int) {
            for x in xs { for z in zs { for y in 2..<(2 + h3) {
                let g = goods[(x * 2 + z + y) % 4]
                s.add(x, y, z, y == 2 ? shelf.mixed(with: .black, 0.15) : (y == 1 + h3 ? shelf : g), left: y == 2 ? nil : g, right: y == 2 ? nil : g.mixed(with: .black, 0.25))
            } } }
        }
        rack(1...3, 1...1, 3)
        rack(5...6, 1...1, 2)
        rack(1...1, 4...5, 3)
        for x in 3...5 { s.add(x, 2, 3, shelf.mixed(with: .black, 0.1), left: goods[x % 4], right: goods[(x + 2) % 4]) }
        s.add(4, 3, 3, goods[1]); s.add(6, 2, 4, goods[2])
        func counter(_ xs: ClosedRange<Int>, _ zs: ClosedRange<Int>, alongX: Bool) {
            for x in xs { for z in zs {
                let onBelt = alongX ? z == zs.lowerBound : x == xs.lowerBound
                s.add(x, 2, z, onBelt ? belt : gray, left: gray, right: gray.mixed(with: .black, 0.3))
            } }
            let (rx, rz) = alongX ? (xs.upperBound, zs.upperBound) : (xs.upperBound, zs.upperBound)
            s.add(rx, 3, rz, gray.mixed(with: .white, 0.15), left: rgb(0xE8E4C8), right: rgb(0xB8B49C))
        }
        counter(2...4, 6...7, alongX: true)
        counter(6...7, 2...4, alongX: false)
        for (x, y, z) in [(2, 2, 3), (2, 2, 5), (3, 2, 4), (3, 3, 4), (5, 2, 5), (4, 2, 4), (1, 2, 7), (6, 2, 5), (4, 2, 2)] {
            s.add(x, y, z, rgb(0xD0A468).mixed(with: kraft, h(x, z + y, 704)), left: kraft.mixed(with: .black, 0.1), right: kraft.mixed(with: .black, 0.3))
        }
        s.draw(&canvas)
        for (x, z, y) in [(3.5, 4.5, 4.0), (2.5, 5.5, 3.0), (5.5, 5.5, 3.0), (6.5, 5.5, 3.0), (4.5, 4.5, 3.0)] {
            let (px, py) = s.point(x, z, y)
            canvas.line(px - 2, py + 0.5, px, py - 1.5, width: 0.9, rgb(0xD8B070))
            canvas.line(px, py - 1.5, px + 2, py + 0.5, width: 0.9, rgb(0x6A4A2A))
        }
        canvas.outline(rgb(0x14161A))
    }
}
