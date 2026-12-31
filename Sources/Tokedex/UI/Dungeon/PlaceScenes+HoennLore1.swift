import Foundation

extension DungeonSprites {
    /// Paints a pixel only where the scene already drew something.
    private static func over(_ canvas: inout EggCanvas, _ x: Int, _ y: Int, _ c: C) {
        if !canvas.isEmpty(x, y) { canvas.set(x, y, c) }
    }

    /// A small lit box at fractional grid coordinates, for stelae, tables and hatches.
    private static func slab(_ canvas: inout EggCanvas, _ s: Scene, _ xs: ClosedRange<Double>, _ zs: ClosedRange<Double>,
                             _ ys: ClosedRange<Double>, _ c: C) {
        let p = { (x: Double, z: Double, y: Double) in s.point(x, z, y) }
        canvas.polygon([p(xs.lowerBound, zs.upperBound, ys.upperBound), p(xs.upperBound, zs.upperBound, ys.upperBound),
                        p(xs.upperBound, zs.upperBound, ys.lowerBound), p(xs.lowerBound, zs.upperBound, ys.lowerBound)],
                       c.mixed(with: .black, 0.2), shade: false)
        canvas.polygon([p(xs.upperBound, zs.upperBound, ys.upperBound), p(xs.upperBound, zs.lowerBound, ys.upperBound),
                        p(xs.upperBound, zs.lowerBound, ys.lowerBound), p(xs.upperBound, zs.upperBound, ys.lowerBound)],
                       c.mixed(with: .black, 0.38), shade: false)
        canvas.polygon([p(xs.lowerBound, zs.lowerBound, ys.upperBound), p(xs.upperBound, zs.lowerBound, ys.upperBound),
                        p(xs.upperBound, zs.upperBound, ys.upperBound), p(xs.lowerBound, zs.upperBound, ys.upperBound)],
                       c.mixed(with: .white, 0.1), shade: false)
    }

    /// The three-step butte of the Regi ruins, each step set back from the front corner.
    private static func regiButte(_ s: inout Scene, y0: Int, rock: C, entrance: Bool) {
        let tiers: [(ClosedRange<Int>, ClosedRange<Int>, ClosedRange<Int>)] = [
            (2...5, 1...4, y0...(y0 + 1)), (2...4, 1...3, (y0 + 2)...(y0 + 2)), (2...3, 1...2, (y0 + 3)...(y0 + 3)),
        ]
        for (xs, zs, ys) in tiers { for x in xs { for z in zs { for y in ys {
            let c = rock.mixed(with: rgb(0x3A1A10), h(x + y, z, 450) * 0.25).mixed(with: .white, h(x, z + y, 451) * 0.12)
            let door = entrance && z == 4 && (3...4).contains(x) && y <= y0 + (x == 3 ? 1 : 0)
            s.add(x, y, z, c, left: door ? rgb(0x0C0A10) : nil)
        } } } }
    }

    /// Desert Ruins (Stadium card, Hoenn games): a big dome of cut ochre stone in golden sand, a black doorway at its
    /// foot, braille dots on its flank, four satellite rocks and horizontal streaks of blown sand.
    static func desertRuinsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0xE0BC68).mixed(with: rgb(0xCCA458), h(x, z, 460)) }, side: rgb(0x9A7A44))
        let rock = rgb(0xC08840)
        for x in 1...6 { for z in 0...5 { for y in 1...5 {
            let corner = (x == 1 || x == 6) && (z == 0 || z == 5)
            let edge = x == 1 || x == 6 || z == 0 || z == 5
            if y == 2 && corner { continue }
            if y == 3 && corner { continue }
            if y == 4 && edge { continue }
            if y == 5 && !((3...4).contains(x) && (2...3).contains(z)) { continue }
            let door = z == 5 && (3...4).contains(x) && y <= 2 && !(x == 4 && y == 2)
            s.add(x, y, z, rock.mixed(with: rgb(0x8A5A28), h(x + y, z, 461) * 0.5), left: door ? rgb(0x1A0E0A) : nil)
        } } }
        for (x, z) in [(0, 6), (7, 6), (0, 0), (7, 0)] { s.add(x, 1, z, rgb(0xB07868)); s.add(x, 2, z, rgb(0x9A6454)) }
        s.draw(&canvas)
        for (z, y) in [(2.3, 3.5), (2.8, 3.5), (3.3, 3.5), (2.55, 3.0), (3.05, 3.0), (2.8, 2.5)] {
            let (dx, dy) = s.point(7, z, y)
            canvas.set(Int(dx), Int(dy), rgb(0x4A2E14))
        }
        canvas.outline(rgb(0x3A2410))
        for (row, y) in [18, 25, 33, 40, 47, 54].enumerated() {
            for k in 0..<5 {
                let x = (row * 13 + k * 11 + 3) % 64
                for d in 0..<4 where x + d < 64 && canvas.pixels[((y + row % 2) * 64 + x + d) * 4] > 200 { over(&canvas, x + d, y + (row % 2), rgb(0xFFF0C0)) }
            }
        }
    }

    /// Island Cave (Omega Ruby, Stadium card): an oval of yellow sand in the sea, a three-step red-brown butte with a wide
    /// black opening at its base, red-brown rocks in the water and two swirls of foam.
    static func islandCaveLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let sea = rgb(0x2A78E0)
        let isSand = { (x: Int, z: Int) in
            let dx = Double(x) - 3.5, dz = Double(z) - 3.5
            return dx * dx + dz * dz < 9.5
        }
        s.ground({ x, z in isSand(x, z) ? 2 : 1 }, top: { x, z, _ in
            isSand(x, z) ? rgb(0xEAC866).mixed(with: rgb(0xD8B050), h(x, z, 462)) : water(x, z, 0.8, sea)
        }, side: rgb(0xB8944A))
        for x in 0..<8 { for z in 0..<8 where !isSand(x, z) { s.add(x, 0, z, rgb(0x1850A0)) } }
        regiButte(&s, y0: 2, rock: rgb(0xB85A30), entrance: true)
        for (x, z) in [(0, 1), (7, 2), (0, 3), (7, 5), (4, 7)] {
            s.add(x, 1, z, rgb(0x9A4A2A)); s.add(x, 2, z, rgb(0xB85A30))
        }
        s.draw(&canvas)
        for (x, z) in [(0.6, 5.6), (6.0, 0.8)] {
            let (px, py) = s.point(x, z, 1.05)
            canvas.path((0...16).map { k -> (Double, Double) in
                let a = Double(k) * 0.55, r = 1.0 + Double(k) * 0.2
                return (px + cos(a) * r * 1.8, py + sin(a) * r * 0.8)
            }, width: 0.9, rgb(0xF2FAFF))
        }
        canvas.outline(rgb(0x1A1830))
    }

    /// Ancient Tomb (Stadium card): the Regi butte in yellow-brown on dark grass under heavy rain, a black entrance, a big
    /// ring of dots glowing pale green in front of it and blue puddles.
    static func ancientTombLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x2E5A30).mixed(with: rgb(0x244A28), h(x, z, 463)) }, side: rgb(0x5A4428))
        regiButte(&s, y0: 1, rock: rgb(0xA89040), entrance: true)
        s.draw(&canvas)
        for (x, z) in [(0.7, 6.2), (6.6, 6.4), (6.8, 1.4)] {
            let (px, py) = s.point(x, z, 1)
            canvas.ellipse(px, py, 3.2, 1.2, rgb(0x58A8F0), flat: true)
        }
        let (cx, cz) = (3.5, 6.4)
        for k in 0..<12 {
            let a = Double(k) / 12 * 2 * Double.pi
            let (px, py) = s.point(cx + cos(a) * 1.5, cz + sin(a) * 1.2, 1)
            canvas.ball(px, py, 0.9, rgb(0x78F0A8), gloss: 0)
        }
        let (gx, gy) = s.point(cx, cz, 1)
        canvas.ellipse(gx, gy, 3, 1.1, rgb(0x58F090), flat: true)
        canvas.outline(rgb(0x10201A))
        for i in 0..<22 {
            let x = Int(h(i, 1, 464) * 70) - 3, y = Int(h(i, 2, 464) * 60)
            over(&canvas, x, y, rgb(0xC8E4F8)); over(&canvas, x - 1, y + 2, rgb(0xC8E4F8))
        }
    }

    /// Sky Pillar (Stadium card): a square tower of sand brick rising from a sea of white clouds, a paved triangular
    /// terrace reached by a stair, grey-green parapets and corner pilasters, and a small hatch.
    static func skyPillarLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let brick = rgb(0x9A8862), tile = rgb(0xC8A890), wall = rgb(0x6A6E4A)
        for x in 0..<8 { for z in 0..<8 where !((1...6).contains(x) && (1...6).contains(z)) {
            for y in 0...(h(x, z, 465) > 0.5 ? 2 : 1) { s.add(x, y, z, rgb(0xF2F6FA).mixed(with: rgb(0xD0DEEE), h(x + y, z, 466) * 0.6), left: rgb(0xD8E4F2), right: rgb(0xB8CCE2)) }
        } }
        for x in 1...6 { for z in 1...6 { for y in 0...8 {
            let c = brick.mixed(with: rgb(0x6A5A3C), h(x + y, z, 467) * 0.5)
            s.add(x, y, z, y == 8 ? tile : c, left: y == 8 ? brick : nil, right: y == 5 ? brick.mixed(with: .black, 0.38) : nil)
        } } }
        for x in 1...6 { for z in 1...6 {
            let sum = x + z
            if sum <= 6 { for y in 9...10 { s.add(x, y, z, tile.mixed(with: rgb(0xA88868), h(x, z + y, 468) * 0.5), left: brick, right: brick.mixed(with: .black, 0.38)) } }
            else if sum == 7, (3...4).contains(x) { s.add(x, 9, z, tile.mixed(with: .white, 0.2), left: tile.mixed(with: rgb(0x8A6A50), 0.5), right: tile.mixed(with: rgb(0x8A6A50), 0.65)) }
        } }
        for z in 1...6 where !(3...4).contains(z) { s.add(6, 9, z, wall) }
        for x in 1...5 where !(3...4).contains(x) { s.add(x, 9, 6, wall) }
        for y in 9...11 { s.add(1, y, 6, wall); s.add(6, y, 1, wall) }
        for y in 9...10 { s.add(6, y, 6, wall) }
        s.draw(&canvas)
        slab(&canvas, s, 4.8...5.6, 4.6...5.4, 9...9.25, rgb(0x2A2018))
        for (px, py, r) in [(13.0, 54.0, 7.0), (24, 60, 6), (41, 59, 7), (52, 53, 7), (32, 63, 5), (6, 47, 5), (58, 46, 5)] {
            canvas.ball(px, py, r, rgb(0xF4F8FC), gloss: 0)
        }
        canvas.outline(rgb(0x3A4660))
    }

    /// Mt. Pyre summit (Omega Ruby): a brown mountain in wide green terraces, rows of small grey-blue gravestones on each,
    /// a path of pale sand down the middle and a stone table on top holding a red and a blue orb.
    static func mtPyreLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let grass = rgb(0x44BC3C), cliff = rgb(0x9A7048), sand = rgb(0xE8C880)
        var stelae: [(Double, Double, Double)] = []
        for x in 0..<8 { for z in 0..<8 {
            let ring = min(x, z, 7 - x, 7 - z)
            let top = (ring + 1) * 2
            let path = abs(x - z) <= 1 && x + z >= 7 && ring < 3
            for y in 0..<top {
                let c = y == top - 1 ? (path ? sand : grass.mixed(with: rgb(0x2E9A30), h(x, z, 469))) : cliff
                s.add(x, y, z, c, left: cliff.mixed(with: .black, 0.2 + h(x + y, z, 470) * 0.1), right: cliff.mixed(with: .black, 0.4))
            }
            if !path, ring < 3, x + z >= 7, (x + z) % 2 == 1 { stelae.append((Double(x), Double(z), Double(top))) }
        } }
        s.draw(&canvas)
        for (x, z, y) in stelae { slab(&canvas, s, x + 0.3...x + 0.7, z + 0.3...z + 0.7, y...(y + 1.1), rgb(0x9AA0B8)) }
        slab(&canvas, s, 3.1...4.9, 3.1...4.9, 8...9, rgb(0xB8B4A8))
        let (rx, ry) = s.point(3.75, 4, 9.5), (bx, by) = s.point(4.25, 4, 9.5)
        canvas.ball(rx - 1, ry - 1, 2, rgb(0xE03030), gloss: 0.3)
        canvas.ball(bx + 1, by - 1, 2, rgb(0x3050E0), gloss: 0.3)
        canvas.outline(rgb(0x2A2010))
    }

    /// Devon Corporation from Omega Ruby and Alpha Sapphire: a sand-coloured block of offices with blue windows, a raised
    /// centre with a glowing blue arched door and a gold fossil-bird statue above it, and two gold stelae on the pavement.
    static func devonCorporationLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            rgb(0xD8CCAA).mixed(with: rgb(0xC4B890), (x + z) % 2 == 0 ? 0.0 : 0.6)
        }, side: rgb(0x9A8E70))
        let sand = rgb(0xE0B878), trim = rgb(0xC09050), glass = rgb(0x8CC8E8), glow = rgb(0xB8F0FF)
        for x in 0...7 { for z in 0...3 { for y in 1...8 {
            let frame = z == 3 && (x == 2 || x == 5) && y >= 2 && y <= 4
            let centre = (3...4).contains(x)
            if y > 6 && !centre { continue }
            let band = y == 6 || y == 1
            let base = band ? trim : sand.mixed(with: rgb(0xB08850), h(x + y, z, 480) * 0.18)
            let winRow = y == 3 || y == 5 || y == 8 && centre
            let window = z == 3 && winRow && (centre ? y == 8 || y == 5 : x != 0 && x != 7 && x != 2 && x != 5)
            let side = x == 7 && (y == 3 || y == 5) && (z == 1 || z == 2)
            let door = z == 3 && centre && y >= 2 && y <= 4
            s.add(x, y, z, base,
                  left: frame ? trim.mixed(with: .black, 0.25) : door ? (y == 4 ? glow : glow.mixed(with: rgb(0x5898E8), 0.3)) : window ? glass : nil,
                  right: side ? glass.mixed(with: .black, 0.35) : nil)
        } } }
        s.draw(&canvas)
        let gold = rgb(0xE8B830)
        let (bx, by) = s.point(4, 2.7, 9.0)
        canvas.polygon([(bx - 5, by - 5), (bx - 1.5, by - 2), (bx - 1, by - 1), (bx + 1, by - 1), (bx + 1.5, by - 2), (bx + 5, by - 5),
                        (bx + 3.5, by + 0.5), (bx + 1, by + 1), (bx - 1, by + 1), (bx - 3.5, by + 0.5)], gold, shade: false)
        canvas.polygon([(bx - 1, by - 5), (bx + 1, by - 5), (bx + 1, by - 1), (bx - 1, by - 1)], gold.mixed(with: .white, 0.25), shade: false)
        for x in [1.0, 6.0] { slab(&canvas, s, x...(x + 0.7), 5.0...5.7, 1.0...4.4, gold.mixed(with: rgb(0xB88830), 0.4)) }
        canvas.outline(rgb(0x5A4020))
    }
}
