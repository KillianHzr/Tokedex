import Foundation

extension DungeonSprites {
    private static func unova2Conifer(_ s: inout Scene, _ x: Int, _ z: Int, _ y: Int, _ c: C) {
        s.add(x, y, z, rgb(0x5A3E24))
        for (dx, dz) in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)] where (0..<8).contains(x + dx) && (0..<8).contains(z + dz) { s.add(x + dx, y + 1, z + dz, c) }
        s.add(x, y + 2, z, c.mixed(with: .white, 0.12))
    }

    /// Chargestone Cave in section: a blue-grey floor between two midnight walls, ovoid rocks floating in a cyan halo, blue crystals standing on the ground and round pale dust clouds.
    static func chargestoneCaveLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let wall = rgb(0x2C4A7A)
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0..<(6 + Int(h(x, z, 600) * 2)) { s.add(x, y, z, wall.mixed(with: rgb(0x1C2E52), h(x + y, z, 601) * 0.8)) }
                if h(x, z, 602) > 0.55 { s.add(x, 7, z, rgb(0x1C2E52)) }
            } else {
                s.add(x, 0, z, rgb(0x3A5584))
                s.add(x, 1, z, rgb(0x5C7AA8).mixed(with: rgb(0x4E6C98), h(x, z, 603)))
            }
        } }
        for (x, z, y, hgt) in [(3, 6, 2, 2), (6, 3, 2, 3), (5, 5, 2, 2), (2, 4, 2, 1), (7, 6, 2, 2)] {
            for k in 0..<hgt { s.add(x, y + k, z, k == hgt - 1 ? rgb(0xA8E0FF) : rgb(0x3A9BFF), glow: true) }
        }
        s.draw(&canvas)
        var f = Scene()
        f.base = 38
        let rocks: [(Int, Int, Int)] = [(2, 2, 4), (5, 2, 5), (4, 5, 3)]
        for (x, z, y) in rocks {
            let p = f.point(Double(x) + 0.5, Double(z) + 0.5, Double(y) + 1)
            canvas.ellipse(p.0, p.1 + 1, 5.4, 4.4, rgb(0x58C8FF).mixed(with: rgb(0x1C2E52), 0.45), flat: true)
            canvas.ellipse(p.0, p.1 + 1, 4.2, 3.4, rgb(0x58C8FF).mixed(with: rgb(0x1C2E52), 0.15), flat: true)
        }
        for (x, z, y) in rocks {
            f.add(x, y, z, rgb(0x3A9BFF), glow: true)
            f.add(x, y + 1, z, rgb(0xA8E0FF), glow: true)
        }
        f.draw(&canvas)
        for (x, z) in [(5.0, 7.2), (2.6, 6.4), (7.2, 4.4)] {
            let p = s.point(x, z, 2)
            canvas.ball(p.0 - 2, p.1, 1.7, rgb(0xDCF2FF), gloss: 0.1)
            canvas.ball(p.0 + 1, p.1 - 1, 2.1, rgb(0xEAF8FF), gloss: 0.1)
            canvas.ball(p.0 + 3, p.1 + 0.5, 1.5, rgb(0xDCF2FF), gloss: 0.1)
        }
        canvas.outline(rgb(0x0A1226))
    }

    /// Giant Chasm in section: the crater with ochre stepped rims, a mint floor planted with blue-green firs, a ring of dead trunks round a patch of pale sand and a pink-red stair climbing the north rim to a black cave mouth.
    static func giantChasmLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let ochre = rgb(0xC8963C)
        func rim(_ x: Int, _ z: Int) -> Int {
            let k = min(x, z)
            if k == 0 { return 5 }
            if k == 1 { return 3 }
            if k == 2 { return 2 }
            return 1
        }
        for x in 0..<8 { for z in 0..<8 {
            var hgt = rim(x, z)
            let stairs = (x == 4 || x == 5) && z <= 2
            if stairs { hgt = z == 0 ? 5 : z == 1 ? 2 : 1 }
            for y in 0..<hgt {
                let top = y == hgt - 1
                var c = ochre.mixed(with: rgb(0xA07430), h(x + y, z, 610) * 0.6)
                if hgt > 1 && top { c = ochre.mixed(with: rgb(0xE0B058), h(x, z, 611) * 0.5) }
                if hgt == 1 { c = rgb(0x7FE0B0).mixed(with: rgb(0x6AD09C), h(x, z, 612)) }
                if hgt > 1 && !top && y < 1 { c = rgb(0x8A6A3A) }
                if stairs && z == 1 && top { c = rgb(0xE06A78) }
                
                if stairs && z == 0 && (y == 3 || y == 2) { c = rgb(0x14161A) }
                s.add(x, y, z, c)
            }
        } }
        for (x, z) in [(4, 4), (5, 4), (4, 5), (5, 5), (3, 5), (5, 3), (5, 6), (6, 5)] { s.add(x, 0, z, rgb(0xF0D890)) }
        for (x, z) in [(3, 4), (4, 3), (6, 3), (3, 6)] {
            s.add(x, 1, z, rgb(0x8A5A2A)); s.add(x, 2, z, rgb(0x8A5A2A), left: rgb(0x6E4620), right: rgb(0x58381A))
        }
        for (x, z) in [(6, 2), (2, 6), (7, 3), (3, 7)] { unova2Conifer(&s, x, z, 1, rgb(0x2C8A6E)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x4A3414))
    }

    /// Mistralton Cave in section: brown earth in three terraces between grey-green walls, pale boulders to push, black rectangular pits in the floor and a great black well with a stair in the middle.
    static func mistraltonCaveLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let wall = rgb(0x4E6A5A)
        func level(_ x: Int, _ z: Int) -> Int { x + z <= 6 ? 4 : x + z <= 8 ? 3 : 2 }
        let well: Set<[Int]> = [[3, 3], [4, 3], [3, 4], [4, 4]]
        let pits: Set<[Int]> = [[3, 6], [6, 3], [5, 6]]
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0..<(6 + Int(h(x, z, 620) * 2)) { s.add(x, y, z, wall.mixed(with: rgb(0x2E4438), h(x + y, z, 621) * 0.9)) }
                continue
            }
            var hgt = level(x, z)
            if well.contains([x, z]) { hgt = 1 }
            if pits.contains([x, z]) { hgt = max(1, hgt - 1) }
            for y in 0..<hgt {
                let top = y == hgt - 1
                var c = rgb(0x8A6A4A).mixed(with: rgb(0x6E5238), h(x + y, z, 622) * 0.7)
                if top { c = rgb(0x9A7A58).mixed(with: rgb(0x8A6A4A), h(x, z, 623)) }
                if top && (well.contains([x, z]) || pits.contains([x, z])) { c = rgb(0x14181A) }
                s.add(x, y, z, c)
            }
        } }
        for (x, z, y) in [(2, 3, 4), (4, 2, 4), (6, 4, 2), (2, 6, 3)] {
            s.add(x, y, z, rgb(0xE0C890)); s.add(x, y + 1, z, rgb(0xEAD8A8))
        }
        for (x, z, y) in [(6, 7, 2), (7, 3, 2)] { s.add(x, y, z, rgb(0x5C4228), left: rgb(0x4A3420), right: rgb(0x382816)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E2A22))
    }

    /// Unova's Victory Road from Black and White: a pink-orange cobbled mountain in four square terraces filling the 8 × 8 block, a big dark arched cave mouth on every riser, light blue railings along the sandy ledges, two bare trees and the white stone gate with its dark door at the foot.
    static func victoryRoadUnovaLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let rock = rgb(0xD8805A), ledge = rgb(0xE8C890)
        func tier(_ x: Int, _ z: Int) -> Int { min(x, z, 7 - x, 7 - z) }
        func top(_ k: Int) -> Int { 2 * (k + 1) }
        for x in 0..<8 { for z in 0..<8 {
            let k = tier(x, z)
            for y in 0..<top(k) {
                let isTop = y == top(k) - 1
                s.add(x, y, z, isTop ? ledge.mixed(with: rgb(0xD4B078), h(x, z, 630) * 0.6)
                      : rock.mixed(with: rgb(0xE8946E), h(x + y, z, 631) * 0.8), left: rgb(0xC8704E).mixed(with: rgb(0xB8603E), h(x, y, 633)), right: rgb(0xA55A3E).mixed(with: rgb(0x8E4A32), h(y, z, 634)))
            }
        } }
        let stone = rgb(0xE8E8E0), shade = rgb(0xCFCFC4), dark = rgb(0x1A1410)
        for x in 2...5 { for y in 0..<3 { s.add(x, y, 7, stone.mixed(with: shade, h(x, y, 632))) } }
        for x in 3...4 { for y in 0..<2 { s.add(x, y, 7, dark, left: dark, right: dark) } }
        s.add(2, 3, 7, rgb(0xF4F4EC)); s.add(5, 3, 7, rgb(0xF4F4EC))
        for (x, z) in [(6, 3), (2, 6)] { s.add(x, top(tier(x, z)), z, rgb(0x4A2E1A)); s.add(x, top(tier(x, z)) + 1, z, rgb(0x4A2E1A)) }
        s.draw(&canvas)
        func mouth(_ c: Double, _ k: Int, onX: Bool) {
            let y0 = Double(top(k - 1)) + 0.05, w = 0.62, edge = Double(8 - k)
            func p(_ a: Double, _ y: Double) -> (Double, Double) { onX ? s.point(edge, a, y) : s.point(a, edge, y) }
            canvas.polygon([p(c - w, y0), p(c + w, y0), p(c + w, y0 + 1.2), p(c + w * 0.6, y0 + 1.7), p(c, y0 + 1.95), p(c - w * 0.6, y0 + 1.7), p(c - w, y0 + 1.2)], dark, shade: false)
        }
        for onX in [false, true] {
            mouth(2.5, 1, onX: onX); mouth(5.5, 1, onX: onX)
            mouth(4, 2, onX: onX)
            mouth(4, 3, onX: onX)
        }
        let rail = rgb(0x88C0E8)
        for k in 1...2 {
            let y = Double(top(k)) + 0.5, lo = Double(k) + 0.25, hi = Double(8 - k) - 0.25
            canvas.path([s.point(lo, hi, y), s.point(hi, hi, y), s.point(hi, lo, y)], width: 1, rail)
        }
        for (x, z) in [(6.5, 3.5), (2.5, 6.5)] {
            let b = s.point(x, z, Double(top(tier(Int(x), Int(z)))) + 2)
            canvas.line(b.0, b.1, b.0 - 3, b.1 - 3, width: 1, rgb(0x4A2E1A))
            canvas.line(b.0, b.1, b.0 + 3, b.1 - 4, width: 1, rgb(0x4A2E1A))
        }
        canvas.outline(rgb(0x5A2A1A))
    }
}
