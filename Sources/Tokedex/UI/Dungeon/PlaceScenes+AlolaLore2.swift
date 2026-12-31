import CoreGraphics
import Foundation

extension DungeonSprites {
    private static func blob(_ s: inout Scene, _ cx: Double, _ cy: Double, _ cz: Double, _ r: Double, _ c: C, seed: Int) {
        for x in 0..<8 { for y in 0..<14 { for z in 0..<8 {
            let d = (pow(Double(x) + 0.5 - cx, 2) + pow(Double(y) + 0.5 - cy, 2) + pow(Double(z) + 0.5 - cz, 2)).squareRoot()
            if d <= r { s.add(x, y, z, c.mixed(with: .black, h(x + y * 5, z, seed) * 0.16)) }
        } } }
    }

    /// Vast Poni Canyon: a dirt path between two walls of pink, mauve and ochre strata, grass on the ledges, a bare dead tree in the way.
    static func vastPoniCanyonLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 45
        let strata = [rgb(0xC48A7C), rgb(0x9A7A9E), rgb(0xD8A862), rgb(0xB87C72), rgb(0x8C6C94)]
        for x in 0..<8 { for z in 0..<8 {
            let a = abs(x - z)
            let hgt = a <= 1 ? 1 : (a == 2 ? 2 : max(3, min(8, 1 + (16 - x - z) / 2)))
            for y in 0..<hgt {
                let top = y == hgt - 1
                var c = strata[(y + (x > z ? 0 : 2)) % 5]
                if top && a <= 1 { c = rgb(0xD8A862).mixed(with: rgb(0xC4905A), h(x, z, 601)) }
                if top && a == 2 { c = rgb(0x4CA03C).mixed(with: rgb(0x3A8A34), h(x, z, 602)) }
                if top && a == 3 { c = rgb(0x5AAE40) }
                s.add(x, y, z, c.mixed(with: .black, h(x, y + z * 7, 603) * 0.1))
            }
        } }
        let wood = rgb(0x5A4636)
        for y in 1...5 { s.add(4, y, 4, wood) }
        for (x, y, z) in [(3, 6, 4), (2, 7, 4), (2, 8, 4), (5, 6, 4), (6, 7, 4), (6, 8, 4), (4, 7, 3), (3, 9, 4), (5, 9, 4)] { s.add(x, y, z, wood) }
        s.draw(&canvas)
        canvas.outline(rgb(0x2E1A2A))
    }

    /// Ten Carat Hill: the Ten Carat caldera in daylight, a brown bowl ringed by blue-grey cliffs, grass on the rims, a round rock and a cave mouth.
    static func tenCaratHillLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 42
        let cliff = [rgb(0x7E8CA0), rgb(0x6A7A92)]
        for x in 0..<8 { for z in 0..<8 {
            let back = min(x, z) == 0
            let hgt = back ? (min(x, z) == 0 && x + z < 3 ? 6 : 5) : (x == 7 || z == 7 ? 2 : 1)
            for y in 0..<hgt {
                let top = y == hgt - 1
                if hgt == 1 { s.add(x, y, z, rgb(0xA87A4E).mixed(with: rgb(0x8E6440), h(x, z, 611))); continue }
                s.add(x, y, z, top && h(x, z, 614) > 0.35 ? rgb(0x4CAA40).mixed(with: rgb(0x3C9438), h(x, z, 612)) : cliff[(y + x + z) % 2].mixed(with: .black, h(x, y + z * 7, 613) * 0.1))
            }
        } }
        for x in 2...4 { for y in 1...3 { s.add(x, y, 0, rgb(0x20202C), left: rgb(0x10101A), right: rgb(0x10101A)) } }
        for (x, z) in [(1, 6), (5, 2), (6, 5)] { s.add(x, 1, z, rgb(0xE0C040)); s.add(x, 2, z, rgb(0xC8AA30)) }
        for (x, z) in [(2, 5), (6, 6), (5, 3)] { s.add(x, 1, z, rgb(0xE0C040)) }
        s.draw(&canvas)
        let (bx, by) = s.point(4, 4, 1.5)
        canvas.ball(bx, by - 2, 5, rgb(0xB8AAA0), gloss: 0.3)
        canvas.ball(bx - 1.5, by - 3.6, 1.6, rgb(0xD6CCC0), gloss: 0.1)
        canvas.outline(rgb(0x2A2C3C))
    }

    /// Aether Paradise: the conservation area, a white rotunda with a rail and a blue triangle on its floor, three gold pylons, a few round green trees and palms round it.
    static func aetherParadiseLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 44
        func dist(_ x: Int, _ z: Int) -> Double { (pow(Double(x) + 0.5 - 4, 2) + pow(Double(z) + 0.5 - 4, 2)).squareRoot() }
        let white = rgb(0xF4F6F8)
        s.ground({ x, z in dist(x, z) <= 3.0 ? 3 : 1 }, top: { x, z, y in
            if dist(x, z) <= 3.0 { return h(x, z, 621) > 0.5 ? white : rgb(0xDCE8EC) }
            return rgb(0x3E9A3C).mixed(with: rgb(0x2E8234), h(x, z, 622))
        }, side: rgb(0x8AA09A))
        for x in 0..<8 { for z in 0..<8 where dist(x, z) > 2.3 && dist(x, z) <= 3.0 && (x + z).isMultiple(of: 2) { s.add(x, 3, z, white) } }
        for (x, z) in [(4, 2), (5, 4), (2, 4)] { s.add(x, 3, z, rgb(0xE8B830)); s.add(x, 4, z, rgb(0xF4D060), glow: true) }
        let leaf = rgb(0x3C9E42)
        for (x, z, r) in [(0, 0, 1.3), (4, 0, 1.2), (0, 4, 1.2)] {
            for y in 1...2 { s.add(x, y, z, rgb(0x6A4A30)) }
            blob(&s, Double(x) + 0.5, 3.0, Double(z) + 0.5, r, leaf, seed: 623 + x)
        }
        for (x, z) in [(0, 7), (7, 0)] {
            for y in 1...3 { s.add(x, y, z, rgb(0x7A5A3A)) }
            for (dx, dz) in [(1, 0), (-1, 0), (0, 1), (0, -1), (0, 0)] where (0..<8).contains(x + dx) && (0..<8).contains(z + dz) {
                s.add(x + dx, 4, z + dz, rgb(0x2E9A6A))
            }
        }
        s.draw(&canvas)
        var pts: [(Double, Double)] = []
        for k in 0..<3 {
            let a = -Double.pi / 2 + Double(k) * 2 * Double.pi / 3
            pts.append(s.point(4 + 1.9 * cos(a), 4 + 1.9 * sin(a), 3))
        }
        canvas.polygon(pts, rgb(0xC4E0F8), shade: false)
        canvas.path(pts + [pts[0]], width: 1.2, rgb(0x4A9AE8))
        canvas.outline(rgb(0x14381E))
    }

    private static func altar(_ canvas: inout EggCanvas, night: Bool) {
        let stone = night ? rgb(0x5C6488) : rgb(0x8E9298)
        let rock = night ? rgb(0x6E403E) : rgb(0xA85A3C)
        let grass = night ? rgb(0x3A6C48) : rgb(0x4E9C3A)
        let soil = night ? rgb(0x80586E) : rgb(0xBC6C4C)
        var s = Scene()
        s.base = 46
        for x in 0..<8 { for z in 0..<8 {
            let hgt = max(x, z) <= 4 ? 3 : (max(x, z) <= 6 ? 2 : 1)
            for y in 0..<hgt {
                let top = y == hgt - 1
                let r = h(x, z, 631)
                let topColor = r > 0.88 ? grass : (r > 0.62 ? soil.mixed(with: .black, h(x, z, 632) * 0.12) : stone.mixed(with: .white, 0.08))
                s.add(x, y, z, top ? topColor : stone.mixed(with: .black, h(x, y + z * 7, 633) * 0.1),
                      left: top ? nil : stone.mixed(with: .black, 0.1), right: top ? nil : stone.mixed(with: .black, 0.3))
            }
        } }
        for y in 3...5 { for x in 0...5 { for z in 0...2 { s.add(x, y, z, rock.mixed(with: .black, h(x + z * 3, y, 634) * 0.12)) } } }
        for y in 6...10 { for x in 0...4 { for z in 0...2 { s.add(x, y, z, rock.mixed(with: .black, h(x + z * 3, y, 634) * 0.12)) } } }
        for x in [0, 5] { for y in 3...4 { s.add(x, y, 3, stone) } }
        s.draw(&canvas)
        let dark = stone.mixed(with: .black, 0.45)
        for k in 0..<3 {
            let o = 0.2 + Double(k) * 0.3
            let a = s.point(5 + o, 2, 2), b = s.point(5 + o, 4, 2)
            canvas.line(a.0, a.1, b.0, b.1, width: 0.7, dark)
            let c = s.point(2, 5 + o, 2), d = s.point(4, 5 + o, 2)
            canvas.line(c.0, c.1, d.0, d.1, width: 0.7, dark)
        }
        func plane(_ a: Double, _ b: Double) -> (Double, Double) { s.point(2.5 + a, 3, 8.2 + b) }
        let rim = rgb(0x7ACCE6)
        let disc = night ? rgb(0x6A7780) : rgb(0x8B8D8A)
        let carve = disc.mixed(with: .black, 0.4)
        func ring(_ r: Double, _ c: C) { canvas.polygon((0..<24).map { k in plane(r * cos(Double(k) * Double.pi / 12), r * sin(Double(k) * Double.pi / 12)) }, c, shade: false) }
        ring(2.2, rim)
        ring(2.0, disc.mixed(with: .black, 0.12))
        ring(1.8, disc)
        if night {
            ring(1.1, carve)
            canvas.polygon((0..<24).map { k in plane(0.6 + 1.05 * cos(Double(k) * Double.pi / 12), 0.25 + 1.05 * sin(Double(k) * Double.pi / 12)) }, disc, shade: false)
        } else {
            for k in 0..<8 {
                let a = Double(k) * Double.pi / 4
                let p = plane(0.5 * cos(a), 0.5 * sin(a)), q = plane(1.5 * cos(a), 1.5 * sin(a))
                canvas.line(p.0, p.1, q.0, q.1, width: 1, carve)
            }
            let c = plane(0, 0)
            canvas.ball(c.0, c.1, 1.5, carve, gloss: 0)
        }
        if night {
            canvas.line(10, 12, 18, 18, width: 1, rgb(0xE8ECFF))
            for (x, y) in [(12.0, 26.0), (54, 20), (48, 34)] { canvas.sparkle(x, y, 1.6, rgb(0xE8ECFF)) }
        } else {
            for (x, y) in [(14.0, 16.0), (52, 14)] {
                canvas.ball(x, y, 3.4, rgb(0xF4F8FF), gloss: 0.1); canvas.ball(x + 4, y + 1, 2.6, rgb(0xF4F8FF), gloss: 0.1); canvas.ball(x - 4, y + 1, 2.6, rgb(0xE6EEFA), gloss: 0.1)
            }
        }
        canvas.outline(night ? rgb(0x14142A) : rgb(0x3A1C12))
    }

    /// Altar of the Sunne: three grey stone tiers with stairs and tufts of grass against a tall red rock tower and its disc carved with a spiked sun.
    static func altarOfTheSunneLore(_ t: Double, _ canvas: inout EggCanvas) {
        altar(&canvas, night: false)
    }

    /// Altar of the Moone: the same tiers in blue-grey stone and the dark red tower, its disc carved with a crescent, with a few stars and a shooting star.
    static func altarOfTheMooneLore(_ t: Double, _ canvas: inout EggCanvas) {
        altar(&canvas, night: true)
    }
}
