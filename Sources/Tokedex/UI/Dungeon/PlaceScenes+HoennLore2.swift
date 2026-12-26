import CoreGraphics
import Foundation

extension DungeonSprites {
    /// Granite Cave's mural chamber, cut open: orange-brown floor and walls, a wide sandstone staircase climbing to the back
    /// wall where a dark roaring Pokémon is painted with pale relief swirls, a red crystal on a plinth either side of the stairs.
    static func graniteCaveLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let wall = rgb(0xA4542C), floor = rgb(0x7E3C24), sand = rgb(0xE6C97E)
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0...7 { s.add(x, y, z, wall.mixed(with: rgb(0x7A3A20), h(x + y, z, 600) * 0.6)) }
            } else {
                s.add(x, 0, z, floor.mixed(with: rgb(0x683220), h(x, z, 601)))
                if x == 2 || x >= 6 { s.add(x, 1, z, rgb(0x93472A).mixed(with: rgb(0x6E2E1E), h(x, z, 602)), left: rgb(0x4E1E14)) }
            }
        } }
        for x in 3...5 { for z in 2...7 {
            for y in 1...[1, 1, 1, 2, 2, 2][7 - z] { s.add(x, y, z, y % 2 == 0 ? sand : sand.mixed(with: rgb(0xC8A860), 0.5)) }
        } }
        for z in [3] { for x in [2, 6] { s.add(x, 2, z, rgb(0xD8BC82)) } }
        s.draw(&canvas)
        let wallPoint = { (u: Double, v: Double) in s.point(2.3 + u * 5.4, 2, 3.5 + v * 4.2) }
        let dark = rgb(0x3A160E), pale = rgb(0xD08850)
        let body: [(Double, Double)] = [(0.36, 0.0), (0.64, 0.0), (0.68, 0.38), (0.62, 0.62), (0.38, 0.62), (0.32, 0.38)]
        canvas.polygon(body.map(wallPoint), dark, shade: false)
        canvas.polygon([(0.38, 0.55), (0.62, 0.55), (0.76, 0.98), (0.56, 0.78), (0.44, 0.9), (0.3, 0.72)].map(wallPoint), dark, shade: false)
        canvas.polygon([(0.3, 0.42), (0.2, 0.7), (0.1, 0.64), (0.2, 0.34)].map(wallPoint), dark, shade: false)
        canvas.polygon([(0.7, 0.42), (0.82, 0.26), (0.92, 0.36), (0.78, 0.56)].map(wallPoint), dark, shade: false)
        canvas.polygon([(0.34, 0.0), (0.3, -0.04), (0.5, -0.04), (0.5, 0.0)].map(wallPoint), dark, shade: false)
        canvas.polygon([(0.5, 0.5), (0.66, 0.52), (0.7, 0.6)].map(wallPoint), pale, shade: false)
        for (u, v) in [(0.1, 0.95), (0.24, 0.9), (0.9, 0.9), (0.08, 0.3), (0.92, 0.1)] {
            let (px, py) = wallPoint(u, v)
            canvas.ball(px, py, 1.2, pale, gloss: 0)
        }
        canvas.path([wallPoint(0.8, 0.96), wallPoint(0.88, 0.78), wallPoint(0.97, 0.8)], width: 0.9, pale)
        canvas.path([wallPoint(0.12, 0.8), wallPoint(0.04, 0.55), wallPoint(0.1, 0.4)], width: 0.9, pale)
        for x in [2.5, 6.5] {
            let (cx, cy) = s.point(x, 3.5, 2)
            canvas.polygon([(cx, cy - 8), (cx + 2.8, cy - 4), (cx + 1.8, cy), (cx - 1.8, cy), (cx - 2.8, cy - 4)], rgb(0xD83C54))
            canvas.polygon([(cx, cy - 8), (cx + 0.6, cy - 4), (cx, cy), (cx - 1.8, cy), (cx - 2.8, cy - 4)], rgb(0xF58AA0), shade: false)
        }
        canvas.outline(rgb(0x2A1008))
    }

    /// Meteor Falls cut open: lilac-grey floor pitted with round impact craters, curtains of golden stalactites along the dark
    /// back walls, a white waterfall dropping into a blue pool at their foot, ochre rock slabs on the bank.
    static func meteorFallsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let wall = rgb(0x4C3E58), floor = rgb(0x948AA8), ochre = rgb(0xC89A4C)
        let slabs: Set<[Int]> = [[7, 2], [7, 3], [6, 5], [6, 6], [2, 6]]
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0...6 { s.add(x, y, z, wall.mixed(with: rgb(0x382C46), h(x + y, z, 610) * 0.7)) }
            } else if (3...6).contains(x), (2...4).contains(z) {
                s.add(x, 0, z, water(x, z, 0, rgb(0x3E86D8)))
            } else {
                s.add(x, 0, z, rgb(0x6E6282))
                s.add(x, 1, z, slabs.contains([x, z]) ? ochre.mixed(with: rgb(0xA87C38), h(x, z, 611)) : floor.mixed(with: rgb(0x7E7494), h(x, z, 612)))
            }
        } }
        s.draw(&canvas)
        let back = { (x: Double, y: Double) in s.point(x, 2, y) }
        let side = { (z: Double, y: Double) in s.point(2, z, y) }
        let gold = rgb(0xE8B82C), glint = rgb(0xFFE880)
        for (x, len) in [(2.4, 1.8), (3.2, 3.4), (6.2, 2.4), (7.0, 4.0), (7.7, 2.0)] {
            canvas.polygon([back(x, 7.9), back(x + 0.7, 7.9), back(x + 0.35, 7.9 - len)], gold, shade: false)
            canvas.line(back(x + 0.2, 9.8).0, back(x + 0.2, 9.8).1, back(x + 0.35, 7.9 - len + 0.6).0, back(x + 0.35, 7.9 - len + 0.6).1, width: 0.6, glint)
        }
        for (z, len) in [(2.6, 3.0), (4.0, 1.8), (5.2, 4.0), (6.6, 2.2), (7.4, 3.0)] {
            canvas.polygon([side(z, 7.9), side(z + 0.7, 7.9), side(z + 0.35, 7.9 - len)], gold.mixed(with: .black, 0.2), shade: false)
        }
        canvas.polygon([back(4.3, 7.0), back(5.5, 7.0), back(5.5, 1.0), back(4.3, 1.0)], rgb(0xF4FBFF), shade: false)
        for (x, y0, y1) in [(4.6, 6.8, 3.0), (5.1, 5.6, 1.4)] {
            canvas.line(back(x, y0).0, back(x, y0).1, back(x, y1).0, back(x, y1).1, width: 0.8, rgb(0x9CD0F0))
        }
        let (fx, fy) = s.point(4.9, 2.9, 1)
        canvas.ellipse(fx, fy, 5, 2, rgb(0xEAF8FF), flat: true)
        for (x, z) in [(3, 6), (6, 6), (2, 4), (7, 4)] {
            let (cx, cy) = s.point(Double(x) + 0.5, Double(z) + 0.5, 2)
            canvas.ellipse(cx, cy, 3.4, 1.7, rgb(0x5E5272), flat: true)
            canvas.ellipse(cx, cy + 0.3, 2.6, 1.2, rgb(0x6E6384), flat: true)
            canvas.line(cx - 3, cy + 1.7, cx + 3, cy + 1.7, width: 0.7, rgb(0xB8AECA))
        }
        canvas.outline(rgb(0x1E1628))
    }

    /// Shoal Cave's entrance at high tide, cut open: pale sand with half of it under blue water, stepped brown rock walls,
    /// a small heap of white salt and a cream spiral shell on the sand.
    static func shoalCaveLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let rock = rgb(0x93603C), sand = rgb(0xEEDDAE)
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                let hgt = x == 0 || z == 0 ? 5 : 3
                for y in 0..<hgt { s.add(x, y, z, rock.mixed(with: rgb(0x6C4228), h(x + y, z, 620) * 0.7)) }
            } else if x + z >= 12 {
                s.add(x, 0, z, rgb(0xB8A070))
                s.add(x, 1, z, water(x, z, 0, rgb(0x4A9CE4)))
            } else {
                s.add(x, 0, z, rgb(0xB8A070))
                s.add(x, 1, z, sand.mixed(with: rgb(0xD4C088), h(x, z, 621)))
            }
        } }
        for (x, z, y) in [(3, 3, 2), (4, 3, 2), (3, 4, 2), (3, 3, 3)] { s.add(x, y, z, rgb(0xF4F6FA)) }
        s.draw(&canvas)
        let (sx, sy) = s.point(5.3, 2.8, 2)
        canvas.ball(sx, sy - 1.5, 3.0, rgb(0xF4E6C0), gloss: 0.3)
        canvas.path([(sx - 1.4, sy - 1.8), (sx, sy - 3), (sx + 1.4, sy - 1.6), (sx, sy - 0.4), (sx - 0.6, sy - 1.6)], width: 0.6, rgb(0xB8935A))
        for (a, b) in [((5.6, 6.4), (6.6, 6.4)), ((4.4, 7.4), (5.6, 7.4)), ((6.4, 4.2), (7.4, 4.2))] {
            let p = s.point(a.0, a.1, 1), q = s.point(b.0, b.1, 1)
            canvas.line(p.0, p.1, q.0, q.1, width: 0.8, rgb(0xBFE4FF))
        }
        for k in 0..<4 {
            let p = s.point(Double(k) + 2.5, 6.5 - Double(k), 1)
            canvas.ellipse(p.0, p.1 + 0.5, 3.4, 1.0, rgb(0xE8F6FF), flat: true)
        }
        canvas.outline(rgb(0x2E1C10))
    }

    /// The last chamber of Cave of Origin in Omega Ruby, cut open: dark red-brown rock, a big lava pool with a cracked stone
    /// slab in it, pink crystals growing from the pool and the walls, a black rock arch in the back wall.
    static func caveOfOriginLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let wall = rgb(0x5C2A22), rim = rgb(0x6E3428)
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0...5 { s.add(x, y, z, wall.mixed(with: rgb(0x401C18), h(x + y, z, 630) * 0.7)) }
            } else if x >= 3, z >= 3 {
                s.add(x, 0, z, rgb(0xE8501C).mixed(with: rgb(0xFF9A30), h(x, z, 631)), glow: true)
                if (4...5).contains(x), (4...5).contains(z) { s.add(x, 1, z, rgb(0x7A3A2C).mixed(with: rgb(0x5A2A20), h(x, z, 632))) }
            } else {
                s.add(x, 0, z, rgb(0x3E1E18))
                if x == 2 || z == 2 { s.add(x, 1, z, rim.mixed(with: rgb(0x4E2A22), h(x, z, 633))) }
            }
        } }
        s.draw(&canvas)
        let arch = { (x: Double, y: Double) in s.point(x, 2, y) }
        canvas.polygon([arch(3.6, 1.0), arch(3.6, 4.4), arch(4.2, 5.4), arch(5.4, 5.4), arch(6.0, 4.4), arch(6.0, 1.0)], rgb(0x120808), shade: false)
        canvas.line(arch(3.6, 4.6).0, arch(3.6, 4.6).1, arch(4.4, 5.8).0, arch(4.4, 5.8).1, width: 0.8, rgb(0x2A1612))
        canvas.line(arch(5.2, 5.8).0, arch(5.2, 5.8).1, arch(6.0, 4.6).0, arch(6.0, 4.6).1, width: 0.8, rgb(0x2A1612))
        let (lx, ly) = s.point(5, 5, 2)
        for (dx, dy) in [(-1.0, 1.0), (1.5, 0.0), (0.0, -1.0)] { canvas.line(lx - 3 + dx, ly - 1 + dy, lx + 3 + dx, ly + 1 + dy, width: 0.6, rgb(0x2A1410)) }
        let pink = rgb(0xE85C9A), facet = rgb(0xFFA8D0)
        for (x, z, y, r) in [(2.6, 5.6, 2.0, 1.0), (7.2, 3.4, 0.7, 1.2), (7.0, 7.2, 0.7, 1.0), (3.5, 6.4, 0.7, 0.8), (2.5, 2.5, 4.0, 1.2), (7.5, 2.6, 2.6, 1.0)] {
            let (cx, cy) = s.point(x, z, y)
            canvas.polygon([(cx, cy - 7 * r), (cx + 2.6 * r, cy - 3 * r), (cx + 1.6 * r, cy), (cx - 1.6 * r, cy), (cx - 2.6 * r, cy - 3 * r)], pink)
            canvas.polygon([(cx, cy - 7 * r), (cx + 0.5, cy - 3 * r), (cx - 0.2, cy), (cx - 1.6 * r, cy), (cx - 2.6 * r, cy - 3 * r)], facet, shade: false)
        }
        canvas.outline(rgb(0x1C0A08))
    }

    /// The Weather Institute as in Omega Ruby and Alpha Sapphire: a tall glass tower with a blue-glass front framed by olive-gold
    /// pillars, a golden arch over the glass doors, a roof dish, red rock outcrops on the grass, and a small rain cloud above.
    static func weatherInstituteLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 44
        let glass = rgb(0x7EB6E8), glassSide = rgb(0x4E86C0), gold = rgb(0xB8A04A), olive = rgb(0x8C8A3C), rock = rgb(0xB4502E)
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x4CB040).mixed(with: rgb(0x389A34), h(x, z, 640)) }, side: rgb(0x7A5A34))
        for x in 1...6 { for z in 1...4 { for y in 1...6 {
            let pane = y % 2 == 0 ? glass : glass.mixed(with: rgb(0xB8DCF4), 0.4)
            s.add(x, y, z, pane, left: pane.mixed(with: .black, 0.2), right: glassSide.mixed(with: .black, y % 2 == 0 ? 0 : 0.1))
        } } }
        for x in [1, 3, 6] { for y in 1...6 {
            s.add(x, y, 5, y % 3 == 0 ? gold : olive, left: (y % 3 == 0 ? gold : olive).mixed(with: .black, 0.25))
        } }
        for x in [2, 4, 5] { for y in 1...6 {
            let door = x > 3 && y <= 2
            let pane = door ? rgb(0x2C4E6E) : (y % 2 == 0 ? glass : glass.mixed(with: rgb(0xB8DCF4), 0.4))
            s.add(x, y, 5, pane, left: pane.mixed(with: .black, 0.1))
        } }
        for x in 1...6 { for z in 1...5 { s.add(x, 7, z, rgb(0x3A72B8), left: rgb(0x2C5A98), right: rgb(0x244A80)) } }
        for z in [1, 2, 3] { s.add(7, 1, z, rock.mixed(with: rgb(0x8A3A22), h(7, z, 641)), left: rgb(0x6A2A1A)) }
        s.add(7, 2, 1, rock, left: rgb(0x6A2A1A)); s.add(0, 1, 6, rock, left: rgb(0x6A2A1A))
        s.draw(&canvas)
        let (ax, ay) = s.point(5.0, 6.0, 2.3)
        canvas.path([(ax - 6.5, ay + 1.5), (ax - 5.5, ay - 4), (ax, ay - 6.5), (ax + 5.5, ay - 4), (ax + 6.5, ay + 1.5)].map { ($0.0 + 4.0, $0.1) }, width: 1.2, rgb(0xE8C040))
        let (px, py) = s.point(5.0, 3.0, 7.9)
        canvas.ellipse(px, py - 2, 4.4, 4.4, angle: -0.5, rgb(0xE8C040), gloss: 0.3)
        canvas.ellipse(px + 0.8, py - 2.5, 2.0, 2.0, angle: -0.5, rgb(0xF8E4A0), gloss: 0.2)
        canvas.line(px - 1, py - 1, px + 2, py - 5, width: 0.7, rgb(0x8A6A3A))
        canvas.outline(rgb(0x1E2634))
        let (cx, cy) = (16.0, 9.0)
        for (ox, oy, r) in [(-5.0, 1.0, 3.2), (0.0, -0.5, 4.4), (5.0, 1.0, 3.4), (1.0, 2.0, 3.4)] { canvas.ball(cx + ox, cy + oy, r, rgb(0xC4CCD8), gloss: 0.2) }
        for i in 0..<4 {
            let x = cx - 6 + Double(i) * 4
            canvas.line(x, cy + 7 + Double(i % 2) * 2, x - 1, cy + 10 + Double(i % 2) * 2, width: 1, rgb(0x7AB8F0))
        }
    }
}
