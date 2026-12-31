import Foundation

extension DungeonSprites {
    /// Cells within `r2` (squared, in cells) of a center cell: a stepped disc.
    private static func unovaDisc(_ cx: Int, _ cz: Int, _ r2: Int) -> [(Int, Int)] {
        var cells: [(Int, Int)] = []
        for dx in -3...3 { for dz in -3...3 where dx * dx + dz * dz <= r2 { cells.append((cx + dx, cz + dz)) } }
        return cells
    }

    /// A narrow conifer: a trunk voxel under a column of blue-green voxels, lighter toward the tip.
    private static func unovaFir(_ s: inout Scene, _ x: Int, _ z: Int, _ ground: Int, tall: Int = 3) {
        s.add(x, ground, z, rgb(0x6A4A2A))
        for k in 1...tall {
            let c = rgb(0x2C8A6E).mixed(with: rgb(0x58B894), Double(k - 1) / Double(max(1, tall - 1)) * 0.7)
            s.add(x, ground + k, z, c)
        }
    }

    /// A broad conifer: a plus of voxels at its foot, a column above.
    private static func unovaBigFir(_ s: inout Scene, _ x: Int, _ z: Int, _ ground: Int) {
        s.add(x, ground, z, rgb(0x6A4A2A))
        for (dx, dz) in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)] { s.add(x + dx, ground + 1, z + dz, rgb(0x2C8A6E)) }
        s.add(x, ground + 2, z, rgb(0x379A7A))
        s.add(x, ground + 3, z, rgb(0x4CB08C))
        s.add(x, ground + 4, z, rgb(0x66C4A0))
    }


    /// The Celestial Tower from Black and White: a round pale green-grey shaft stepping in as it climbs, narrow slit windows,
    /// a crenellated top with a green and gold bell, a door at its foot, among blue-green conifers on snow-dusted mint ground.
    static func celestialTowerLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let stone = rgb(0xB4D2B4), band = rgb(0x9CBFA6), pale = rgb(0xCCD8DA), snow = rgb(0xF0F4F8)
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            h(x, z, 601) > 0.72 ? snow : rgb(0x8EC8A8).mixed(with: rgb(0x7DB898), h(x, z, 602))
        }, side: rgb(0x5E8E78))
        for y in 1...9 {
            let r2 = y <= 2 ? 6 : y <= 5 ? 4 : 2
            for (x, z) in unovaDisc(3, 3, r2) {
                s.add(x, y, z, (y == 3 || y == 6 || y == 9 ? band : stone).mixed(with: rgb(0x9CBCA4), h(x + y, z, 603) * 0.3))
            }
        }
        let ring = unovaDisc(3, 3, 4)
        for (x, z) in ring { s.add(x, 10, z, pale) }
        for (x, z) in ring where (x - 3) * (x - 3) + (z - 3) * (z - 3) >= 3 && (x + z) % 2 == 0 { s.add(x, 11, z, pale.mixed(with: rgb(0xA8B4B8), 0.3)) }
        for (x, z, tall) in [(7, 1, 3), (7, 3, 4), (6, 0, 4), (0, 1, 3), (1, 7, 3), (3, 7, 4), (0, 5, 3), (7, 6, 3), (6, 7, 4)] { unovaFir(&s, x, z, 1, tall: tall) }
        s.draw(&canvas)
        let slit = rgb(0x32483E)
        for y in [6.2, 8.2] { for u in [2.8, 4.2] {
            let a = s.point(u, 5, y), b = s.point(5, u, y)
            canvas.line(a.0, a.1, a.0, a.1 - 2, width: 1, slit)
            canvas.line(b.0, b.1, b.0, b.1 - 2, width: 1, slit)
        } }
        let a = s.point(3.5, 6, 3.6), b = s.point(6, 3.5, 3.6)
        canvas.line(a.0, a.1, a.0, a.1 - 2, width: 1, slit)
        canvas.line(b.0, b.1, b.0, b.1 - 2, width: 1, slit)
        let door = [s.point(3.8, 6, 1), s.point(4.8, 6, 1), s.point(4.8, 6, 2.3), s.point(4.3, 6, 2.9), s.point(3.8, 6, 2.3)]
        canvas.polygon(door, rgb(0x2A3A34), shade: false)
        let (bx, by) = s.point(3.5, 3.5, 12)
        let gold = rgb(0xD8B84C)
        canvas.line(bx - 4.5, by + 1, bx - 4.5, by - 8, width: 1, gold)
        canvas.line(bx + 4.5, by + 1, bx + 4.5, by - 8, width: 1, gold)
        canvas.line(bx - 4.5, by - 8, bx + 4.5, by - 8, width: 1, gold)
        canvas.ellipse(bx, by - 4.2, 4.2, 4.6, rgb(0x5AA088), gloss: 0.3)
        canvas.ellipse(bx, by - 0.8, 4.2, 1.3, gold, gloss: 0.3)
        canvas.ball(bx, by - 9.5, 1.1, gold)
        for (x, z) in [(3.2, 6.6), (5.6, 5.4), (6.8, 3.4), (1.4, 6.0), (5.8, 7.2), (0.6, 3.2)] {
            let (px, py) = s.point(x, z, 1)
            canvas.set(Int(px), Int(py), snow)
        }
        canvas.outline(rgb(0x1E3A32))
    }

    /// The Dragonspiral Tower from Black and White: a tall round blue-green shaft with its top torn open at the front, the
    /// yellow tiled floor and broken grey columns showing in the breach, pale blue clouds around and a brown horseshoe arch in
    /// the sea at its foot.
    static func dragonspiralTowerLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 41
        let wall = rgb(0x8CB8AA), band = rgb(0x74A498), tile = rgb(0xF2D874), column = rgb(0xB0B0BA), sea = rgb(0x2A7FD0)
        s.ground({ x, z in x <= 6 && z <= 6 ? 2 : 1 }, top: { x, z, _ in
            x <= 6 && z <= 6 ? rgb(0x7A8A80).mixed(with: rgb(0x6A7A70), h(x, z, 611)) : water(x, z, 0, sea)
        }, side: rgb(0x4A5A54))
        let inner = Set(unovaDisc(3, 3, 2).map { $0.0 * 8 + $0.1 })
        for (x, z) in unovaDisc(3, 3, 6) {
            if inner.contains(x * 8 + z) {
                for y in 2...5 { s.add(x, y, z, wall) }
                s.add(x, 6, z, tile.mixed(with: rgb(0xD0B058), h(x, z, 612) * 0.8))
                continue
            }
            let d = (x - 3) + (z - 3)
            let top = [-3: 12, -2: 12, -1: 11, 0: 10, 1: 8, 2: 6, 3: 5][d, default: 8] - (h(x, z, 613) > 0.55 && d < 2 ? 2 : 0)
            for y in 2...top { s.add(x, y, z, (y % 3 == 0 ? band : wall).mixed(with: rgb(0x5E8E86), h(x + y, z, 614) * 0.3)) }
            s.add(x, top, z, rgb(0xB8D0C0))
        }
        for (x, z, hgt) in [(2, 3, 3), (4, 2, 2), (3, 4, 1), (2, 2, 2), (4, 4, 1)] { for y in 7..<(7 + hgt) { s.add(x, y, z, column.mixed(with: .white, y == 6 + hgt ? 0.2 : 0)) } }
        for z in [2, 5] { for y in 1...3 { s.add(7, y, z, rgb(0xC8A070).mixed(with: rgb(0xB08858), h(z, y, 615) * 0.5)) } }
        for z in 2...5 { s.add(7, 4, z, rgb(0xD0AA78)) }
        s.draw(&canvas)
        for (cx, cy, r) in [(8.0, 54.0, 3.0), (10.0, 14.0, 3.0), (56.0, 10.0, 2.6), (53.0, 57.0, 3.0)] {
            for (dx, dy, k) in [(-r * 0.9, 0.6, 0.75), (0.0, -0.5, 1.0), (r * 0.9, 0.8, 0.7)] {
                canvas.ball(cx + dx, cy + dy, r * k, rgb(0xB8D0F0), gloss: 0.3)
            }
        }
        canvas.outline(rgb(0x1E2E3A))
    }

    /// The Relic Castle's sand-filled hall from Black 2 and White 2, cut open: pink sandstone brick walls and floor, a pale
    /// carpet down the middle, three pairs of squat round pillars filled with sand like wells, a dark round pool of quicksand
    /// in front and torches on the walls.
    static func relicCastleLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let brick = rgb(0xE4B49C), mortar = rgb(0xCFA088), trim = rgb(0xD2A862), sand = rgb(0xEEC070)
        for x in 0..<8 { for z in 0..<8 {
            if x == 0 || z == 0 {
                for y in 0...5 {
                    let c = y == 5 ? trim : brick.mixed(with: mortar, h(x + y, z + y, 621) * 0.8)
                    s.add(x, y, z, c, left: c.mixed(with: .black, 0.1), right: c.mixed(with: .black, 0.22))
                }
            } else {
                s.add(x, 0, z, rgb(0x8A6A54))
                let carpet = z == 3 || z == 4
                s.add(x, 1, z, carpet ? rgb(0xF6EAD0).mixed(with: rgb(0xE0CFA8), x % 2 == 0 ? 0 : 0.7) : brick.mixed(with: rgb(0xC48A74), h(x, z, 622) * 0.7))
            }
        } }
        for (x, z) in [(1, 6), (1, 7), (2, 7), (7, 1), (7, 2), (6, 1)] { s.add(x, 2, z, sand.mixed(with: rgb(0xF6DC98), h(x, z, 623))) }
        for x in [2, 4, 6] { for z in [2, 5] {
            s.add(x, 2, z, rgb(0xC89A5A), left: rgb(0xB08850), right: rgb(0x8E6A3A))
            s.add(x, 3, z, sand, left: rgb(0xB08850), right: rgb(0x8E6A3A))
        } }
        s.draw(&canvas)
        for x in [2.0, 4.0, 6.0] { for z in [2.0, 5.0] {
            let (px, py) = s.point(x + 0.5, z + 0.5, 4)
            canvas.ellipse(px, py, 3.2, 1.6, sand.mixed(with: .white, 0.25), flat: true)
            canvas.ellipse(px, py + 0.2, 2.2, 1.0, rgb(0x5A3A1C), flat: true)
        } }
        let (qx, qy) = s.point(5.5, 6.2, 2)
        canvas.ellipse(qx, qy, 7.5, 3.8, sand.mixed(with: rgb(0xB88848), 0.4), flat: true)
        canvas.ellipse(qx, qy + 0.3, 5.5, 2.8, rgb(0x6A4A28), flat: true)
        canvas.ellipse(qx, qy + 0.6, 3.2, 1.6, rgb(0x2E1E10), flat: true)
        for (u, w, side) in [(1.0, 2.5, 0), (1.0, 5.5, 0), (4.0, 1.0, 1)] {
            let (tx, ty) = side == 0 ? s.point(u, w, 3.6) : s.point(w, u, 3.6)
            canvas.line(tx, ty, tx, ty + 2, width: 1, rgb(0x3A2418))
            canvas.ellipse(tx, ty - 1.6, 1.5, 2.2, rgb(0xFFB848), flat: true)
            canvas.ellipse(tx, ty - 1.3, 0.8, 1.3, rgb(0xFFE890), flat: true)
        }
        canvas.outline(rgb(0x3A2014))
    }

    /// The Desert Resort from Black 2 and White 2: a wind-rippled dune in two tones of sand, pale on its crests and flesh
    /// orange in its hollows, a broken fluted column half buried and a smaller one, a low stepped stone wall, a brown
    /// hatched cliff on one side and blue sea behind, a small sand mound with extra wind ripples in front.
    static func desertResortLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let pale = rgb(0xF6E48C), flesh = rgb(0xF0A468), cliff = rgb(0xA67C3A), stone = rgb(0xD8B890), sea = rgb(0x2A7FD0)
        let heights = [
            [1, 1, 1, 1, 1, 1, 1, 2],
            [1, 1, 1, 1, 1, 1, 2, 3],
            [1, 1, 1, 1, 1, 2, 3, 3],
            [1, 1, 1, 1, 2, 3, 3, 4],
            [1, 1, 1, 2, 3, 3, 4, 3],
            [1, 1, 2, 3, 3, 4, 3, 2],
            [1, 2, 3, 3, 4, 3, 3, 2],
            [2, 3, 3, 3, 3, 3, 2, 3],
        ]
        s.ground({ x, z in heights[x][z] }, top: { x, z, _ in
            x + z <= 4 ? water(x, z, 0, sea) : (heights[x][z] >= 3 ? pale : flesh).mixed(with: pale, (x + z) % 2 == 0 ? 0 : 0.3)
        }, side: rgb(0xD9A25C))
        for x in 5...7 { for z in 0...1 { for y in 1...(x == 7 ? 4 : 5) {
            s.add(x, y, z, y == 5 || (y == 4 && x == 7) ? cliff.mixed(with: rgb(0xC09A58), 0.4) : cliff.mixed(with: rgb(0x7A5A28), (x + y + z) % 2 == 0 ? 0.35 : 0))
        } } }
        for y in 3...8 { s.add(2, y, 6, stone.mixed(with: rgb(0xB89868), h(y, 4, 631) * 0.5)) }
        for (x, z, y) in [(1, 6, 7), (2, 5, 7), (2, 7, 6), (3, 6, 5), (1, 6, 6), (2, 5, 6)] { s.add(x, y, z, stone.mixed(with: rgb(0xB89868), 0.3)) }
        s.add(2, 9, 6, stone.mixed(with: rgb(0xA88858), 0.3))
        for y in 3...5 { s.add(5, y, 6, stone) }
        s.add(5, 6, 6, stone.mixed(with: rgb(0xB89868), 0.4))
        for (x, z, hgt) in [(6, 3, 1), (7, 3, 2), (7, 4, 1), (6, 2, 1)] { for y in heights[x][z]..<(heights[x][z] + hgt) { s.add(x, y, z, stone.mixed(with: rgb(0xC8A878), 0.3)) } }
        s.add(3, 2, 4, flesh)
        s.add(3, 2, 5, pale)
        s.draw(&canvas)
        for (x, z) in [(3, 6), (4, 6), (4, 7), (6, 5), (5, 7), (3, 4), (7, 5), (6, 4), (5, 4)] {
            let a = s.point(Double(x) + 0.1, Double(z) + 0.4, Double(heights[x][z])), b = s.point(Double(x) + 0.9, Double(z) + 0.6, Double(heights[x][z]))
            canvas.line(a.0, a.1, b.0, b.1, width: 1, rgb(0xD08A4C))
        }
        for (x, z) in [(4, 4), (4, 5), (5, 6)] {
            let a = s.point(Double(x) + 0.1, Double(z) + 0.4, Double(heights[x][z])), b = s.point(Double(x) + 0.9, Double(z) + 0.6, Double(heights[x][z]))
            canvas.line(a.0, a.1, b.0, b.1, width: 1, rgb(0xD08A4C))
        }
        canvas.outline(rgb(0x5A3A18))
    }

    /// Liberty Garden from Black 2 and White 2: a grass and flagstone island in the sea, a round grey-white lighthouse with a
    /// dark blue lantern roof beside a low brown-red brick building with a caved-in roof, an octagonal fountain, a row of
    /// pines, and a pier with a small yellow boat.
    static func libertyGardenLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 34
        let sea = rgb(0x2A7FD0), grey = rgb(0xC0C4CC), brick = rgb(0xBE7A58), flag = rgb(0xCDB594)
        s.ground({ x, z in (1...6).contains(x) && (1...6).contains(z) ? 2 : 1 }, top: { x, z, _ in
            guard (1...6).contains(x), (1...6).contains(z) else { return water(x, z, 0, sea) }
            return z == 6 || x == 6 && z >= 5 ? flag.mixed(with: rgb(0xB8A07E), h(x, z, 641) * 0.6) : rgb(0x7FD6A8).mixed(with: rgb(0x6EC698), h(x, z, 642))
        }, side: rgb(0xB88848))
        for y in 2...10 {
            let cells = y == 9 ? unovaDisc(3, 3, 4) : y == 10 ? unovaDisc(3, 3, 1) : unovaDisc(3, 3, 2)
            for (x, z) in cells {
                let c = y == 9 ? rgb(0x8A92A4) : y == 7 ? grey.mixed(with: rgb(0x9EA2AC), 0.5) : grey.mixed(with: rgb(0xA6AAB4), h(x + y, z, 643) * 0.5)
                s.add(x, y, z, y == 10 ? rgb(0xA8D8F0) : c, glow: y == 10)
            }
        }
        for x in 5...6 { for z in 2...4 { for y in 2...4 { s.add(x, y, z, brick.mixed(with: rgb(0x8A5438), h(x + y, z, 644) * 0.7)) } } }
        s.add(6, 4, 3, rgb(0x2A1E18)); s.add(6, 3, 3, rgb(0x2A1E18)); s.add(6, 4, 4, rgb(0x2A1E18))
        for (x, z) in [(5, 2), (6, 2)] { s.add(x, 5, z, rgb(0x6A4A3A)) }
        for x in 1...2 { for z in 4...5 { s.add(x, 2, z, rgb(0xC8B8A0)) } }
        for (x, z, tall) in [(4, 1, 4), (5, 1, 3), (6, 1, 4), (3, 1, 3), (1, 2, 3), (1, 3, 4)] { unovaFir(&s, x, z, 2, tall: tall) }
        for x in 3...4 { s.add(x, 1, 7, rgb(0x9A7A52)) }
        for x in 1...2 { s.add(x, 1, 7, rgb(0xE8B820), left: rgb(0xC89A18), right: rgb(0x9A7410)) }
        s.add(2, 2, 7, rgb(0xE8E8E0))
        s.draw(&canvas)
        let (lx, ly) = s.point(3.5, 3.5, 11)
        canvas.ball(lx, ly - 1.5, 4.4, rgb(0x3A4FA0), gloss: 0.3)
        canvas.ball(lx, ly - 5.8, 1.1, rgb(0xD0B048))
        let (fx, fy) = s.point(2, 5, 3)
        canvas.ellipse(fx, fy, 4.6, 2.3, rgb(0x5AA8EE), flat: true)
        canvas.ellipse(fx - 1, fy - 0.5, 1.8, 0.8, rgb(0xB8E0FA), flat: true)
        let slit = rgb(0x4A5064)
        for y in [4.2, 6.2] { let a = s.point(2.6, 5, y), b = s.point(3.9, 5, y); canvas.line(a.0, a.1, a.0, a.1 - 1.5, width: 1, slit); canvas.line(b.0, b.1, b.0, b.1 - 1.5, width: 1, slit) }
        let door = [s.point(2.9, 5, 2), s.point(3.7, 5, 2), s.point(3.7, 5, 3.2), s.point(3.3, 5, 3.7), s.point(2.9, 5, 3.2)]
        canvas.polygon(door, rgb(0x2A2E3A), shade: false)
        canvas.outline(rgb(0x1E2A3A))
    }
}
