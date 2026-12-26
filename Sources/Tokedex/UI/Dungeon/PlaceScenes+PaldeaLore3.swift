import CoreGraphics
import Foundation

extension DungeonSprites {
    /// Asado Desert: cream dunes, a tall sandstone mesa, a grey observation tower half buried and tilted, dark ruined walls and a broken fluted column.
    static func asadoDesertLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        func dune(_ x: Int, _ z: Int) -> Int { (sin(Double(x) * 0.9 + 1) + sin(Double(z) * 0.8 + 0.5)) > 1.1 ? 2 : 1 }
        s.ground(dune, top: { x, z, _ in rgb(0xF6DC9E).mixed(with: rgb(0xEBC57E), h(x, z, 601)) }, side: rgb(0xD2AC68))
        for x in 0...1 {
            for z in 0...3 {
                let top = 5 - (z == 3 ? 1 : 0)
                for y in 1...top { s.add(x, y, z, rgb(0xB48E5C).mixed(with: rgb(0x9C784C), h(z, y / 3, 602 + x) * 0.8)) }
                s.add(x, top + 1, z, rgb(0xD8BC8A).mixed(with: rgb(0xC8AA78), h(x, z, 603)))
            }
        }
        for x in 4...6 { for y in 1...4 { s.add(x, y, 0, rgb(0xBC9662).mixed(with: rgb(0xA27E50), h(x, y / 2, 604) * 0.8)) } }
        for x in 4...6 { s.add(x, 5, 0, rgb(0xD8BC8A)) }
        s.add(5, 4, 1, rgb(0xBC9662)); s.add(5, 5, 1, rgb(0xD8BC8A))
        for (z, y) in [(7, 2), (7, 3), (6, 4), (6, 5), (5, 6)] { s.add(6, y, z, rgb(0x98A0B0)) }
        for z in 3...5 { s.add(6, 7, z, rgb(0xA8B0C0)) }
        for z in [3, 5] { s.add(6, 8, z, rgb(0xC0C8D6)) }
        for (x, z, y) in [(3, 7, 2), (4, 7, 2), (4, 7, 3), (2, 7, 2)] { s.add(x, y, z, rgb(0x6A6678)) }
        for y in 2...3 { s.add(1, y, 6, rgb(0xC0BAAA)) }
        s.add(1, 4, 6, rgb(0x6A665E))
        s.add(2, 2, 7, rgb(0xC0BAAA))
        s.draw(&canvas)
        for k in 0..<6 {
            let (x, y) = s.point(2.4 + Double(k % 3) * 0.1, 0.8 + Double(k) * 0.7, 1.6 + Double(k % 2) * 0.5)
            canvas.ellipse(x, y, 3.4, 1.2, rgb(0xFFF3D2), flat: true)
        }
        canvas.outline(rgb(0x5A3C1C))
    }

    /// Area Zero: a cutaway of grey-blue cliffs mossed with green, four grass ledges, a white waterfall, a huge dark-trunked tree and an iridescent crystal at its foot in full light.
    static func areaZeroLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let rock = rgb(0x6E8094)
        for x in 0..<8 {
            for z in 0..<8 {
                let hgt = min(x, z) == 0 ? 8 : [6, 5, 4, 3][min(3, min(x, z) - 1)]
                for y in 0..<hgt {
                    if y == hgt - 1 { s.add(x, y, z, rgb(0x82D44E).mixed(with: rgb(0x62BC46), h(x, z, 611))) }
                    else if y >= hgt - 2 && h(x + y, z, 612) > 0.5 { s.add(x, y, z, rgb(0x4E9A48)) }
                    else { s.add(x, y, z, rock.mixed(with: rgb(0x586A80), h(x + y, z, 613) * 0.6)) }
                }
            }
        }
        for y in 5...9 { for (x, z) in [(1, 4), (1, 5), (2, 4), (2, 5)] { s.add(x, y, z, rgb(0x4A5470).mixed(with: rgb(0x2E3650), h(x + y, z, 616) * 0.7)) } }
        for (y, r) in [(10, 2.7), (11, 2.1), (12, 1.2)] {
            for x in 0..<8 { for z in 0..<8 where hypot(Double(x) - 1.5, Double(z) - 4.5) <= r && h(x, z + y, 614) > 0.1 {
                s.add(x, y, z, rgb(0x2C8A48).mixed(with: rgb(0x46A850), h(x, z, 615)))
            } }
        }
        s.draw(&canvas)
        let fall = [s.point(4.5, 1, 8), s.point(4.5, 1, 6), s.point(4.5, 2, 6), s.point(4.5, 2, 5), s.point(4.5, 3, 5), s.point(4.5, 3, 4), s.point(4.5, 4, 4), s.point(4.5, 4, 3), s.point(4.5, 5, 3)]
        canvas.path(fall, width: 2.2, rgb(0xF2FAFF))
        canvas.path(fall.dropLast(), width: 0.8, rgb(0xB8DCF4))
        let (cx, cy) = s.point(3.6, 7.3, 4)
        func k(_ points: [(Double, Double)]) -> [(Double, Double)] { points.map { (cx + $0.0 * 1.4, cy + $0.1 * 1.4) } }
        canvas.polygon(k([(-8, 0), (-6, -6), (-4, -5), (-3, 0)]), rgb(0xA8DCF4))
        canvas.polygon(k([(-4, 0), (-3, -11), (1, -17), (4, -9), (3, 0)]), rgb(0xAEE0F8))
        canvas.polygon(k([(1, -17), (4, -9), (3, 0), (0.5, -3)]), rgb(0x6AB0E6))
        canvas.polygon(k([(3, 0), (5, -7), (9, -4), (10, 0)]), rgb(0xB8E4FA))
        canvas.polygon(k([(-3, -9), (-0.5, -12), (0, -7), (-2, -5)]), rgb(0xF6A8D6))
        canvas.polygon(k([(-1, -4), (2, -7), (2.5, -3), (0, -1)]), rgb(0xFBF09A))
        canvas.polygon(k([(4, -2), (6.5, -5), (8, -2)]), rgb(0xF6A8D6))
        canvas.outline(rgb(0x1C2A34))
    }

    /// Area Zero Underdepths: a dark grey-blue cave floor between two walls, a leaning bouquet of tall turquoise prism crystals with pale edges, shards floating, an orange glow in the rock.
    static func areaZeroUnderdepthsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        for x in 0..<8 {
            for z in 0..<8 {
                if x <= 1 || z <= 1 {
                    for y in 0..<7 { s.add(x, y, z, rgb(0x2C3550).mixed(with: rgb(0x1C2238), h(x + y, z, 621) * 0.8)) }
                } else {
                    s.add(x, 0, z, rgb(0x303A52).mixed(with: rgb(0x242C42), h(x, z, 622)))
                }
            }
        }
        for (x, z, y) in [(1, 2, 4), (1, 3, 3), (1, 3, 4), (6, 1, 4), (6, 1, 5), (7, 1, 3)] { s.add(x, y, z, rgb(0xFF9A38), glow: true) }
        s.draw(&canvas)
        let (bx, by) = s.point(4.2, 4.2, 1)
        func crystal(_ dx: Double, _ dy: Double, _ w: Double, _ hgt: Double, _ lean: Double, _ main: C) {
            let x = bx + dx, y = by + dy
            let tip = (x + lean, y - hgt)
            canvas.polygon([(x - w, y), (x - w + lean * 0.6, y - hgt * 0.82), tip, (x, y)], main.mixed(with: .white, 0.3), shade: false)
            canvas.polygon([tip, (x + w + lean * 0.6, y - hgt * 0.82), (x + w, y), (x, y)], main.mixed(with: .black, 0.22), shade: false)
            canvas.line(x, y, tip.0, tip.1, width: 1, rgb(0xC8FFF8))
            canvas.line(x - w, y, x - w + lean * 0.6, y - hgt * 0.82, width: 1, rgb(0xA8F4EC))
        }
        crystal(-6, 2, 1.8, 8, -2, rgb(0x28C8C8))
        crystal(6, 3, 1.8, 7, 2, rgb(0x20B4C4))
        crystal(-2, 4, 2.2, 11, -1, rgb(0x30D4CC))
        crystal(3, 5, 2, 9, 1, rgb(0x2CC4D0))
        crystal(0, 5, 2.8, 17, 1, rgb(0x3CE0D4))
        for (x, y, r) in [(-12.0, -12.0, 1.8), (11.0, -14.0, 2.0), (-7.0, -19.0, 1.4), (14.0, -5.0, 1.4)] {
            canvas.polygon([(bx + x, by + y - r * 1.4), (bx + x + r, by + y), (bx + x, by + y + r * 1.4), (bx + x - r, by + y)], rgb(0x78F0E4), shade: false)
        }
        canvas.outline(rgb(0x0A1020))
    }

    /// Paradise Barrens: a bare grey-brown basin between two limestone walls, near-white pillars and slabs of every size, pale chips on the ground, grass along the edges and two lone green shrubs.
    static func paradiseBarrensLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        for x in 0..<8 {
            for z in 0..<8 {
                if x == 0 || z == 0 {
                    for y in 0..<4 { s.add(x, y, z, rgb(0xB4B6B2).mixed(with: rgb(0x94969A), h(x + y, z, 631) * 0.8)) }
                    if h(x, z, 632) > 0.55 { s.add(x, 4, z, rgb(0x6AA84A)) }
                } else {
                    let green = min(x, z) == 1 && h(x, z, 633) > 0.35
                    s.add(x, 0, z, green ? rgb(0x68A448) : rgb(0x8C7A6C).mixed(with: rgb(0x6E5E54), h(x, z, 634)))
                }
            }
        }
        let stone = rgb(0xF4F4EC), dim = stone.mixed(with: rgb(0xD0D0C8), 0.5)
        s.box(4...4, 1...6, 3...3, stone)
        s.box(6...6, 1...5, 2...3, dim)
        s.box(3...3, 1...3, 5...5, stone)
        s.box(2...2, 1...2, 3...3, dim)
        s.box(6...7, 1...1, 6...6, stone)
        s.add(7, 1, 4, rgb(0x4E9A42)); s.add(7, 2, 4, rgb(0x62B850))
        s.add(2, 1, 5, rgb(0x4E9A42)); s.add(2, 2, 5, rgb(0x62B850))
        s.draw(&canvas)
        for (x, z) in [(3.3, 4.4), (5.0, 4.2), (4.6, 6.4), (6.6, 4.6), (4.2, 7.4), (5.4, 5.6), (2.6, 6.2), (6.2, 1.8)] {
            let (px, py) = s.point(x, z, 1)
            canvas.set(Int(px), Int(py), rgb(0xF4F4EC)); canvas.set(Int(px) + 1, Int(py), rgb(0xD0D0C8))
        }
        canvas.outline(rgb(0x3A3430))
    }

    /// Mount Strueux: a stubby cone of pale grey-beige rock on a deep green forest, a stone-toothed overhang with a white waterfall, two pale horns at the top.
    static func oniMountainLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        func top(_ x: Int, _ z: Int) -> Int { 1 + max(0, 9 - Int(1.8 * hypot(Double(x) - 3.5, Double(z) - 3.5))) }
        for x in 0..<8 {
            for z in 0..<8 {
                let hgt = top(x, z)
                for y in 0..<hgt {
                    if hgt <= 4 {
                        s.add(x, y, z, y == hgt - 1 ? rgb(0x2E7E3A).mixed(with: rgb(0x226A30), h(x, z, 641)) : rgb(0x3A5A38))
                    } else {
                        s.add(x, y, z, y < 3 ? rgb(0x3A5A38) : rgb(0xCBC2AC).mixed(with: rgb(0xB4AA92), h(x + y, z, 642)))
                    }
                }
                if hgt <= 4, h(x, z, 643) > 0.5 { s.add(x, hgt, z, rgb(0x2A7034)); if h(x, z, 644) > 0.6 { s.add(x, hgt + 1, z, rgb(0x34883E)) } }
            }
        }
        s.draw(&canvas)
        let pale = rgb(0xEEE6D2)
        for (x, y, w, hgt) in [(28.0, 27.0, 3.6, 17.0), (37.0, 27.0, 3.2, 14.0)] {
            canvas.polygon([(x - w, y), (x - w * 0.3, y - hgt), (x + w, y)], pale)
            canvas.polygon([(x - w * 0.3, y - hgt), (x + w, y), (x + w * 0.2, y)], pale.mixed(with: .black, 0.2), shade: false)
        }
        let rock = rgb(0xD6CEB8)
        canvas.ellipse(32, 31, 12, 4, rock, flat: true)
        canvas.ellipse(32, 29.5, 10, 2.4, rgb(0xE8E0CC), flat: true)
        canvas.polygon([(21, 31.5), (43, 31.5), (40, 36), (24, 36)], rgb(0x262830), shade: false)
        for k in 0..<6 {
            let x = 23.5 + Double(k) * 3.4
            canvas.polygon([(x - 1.6, 31.5), (x + 1.6, 31.5), (x, 35.5 + Double(k % 2))], rgb(0xE2DAC4), shade: false)
        }
        let fall = [(32.5, 34.0), (32.5, 41.0), (33.5, 47.0)]
        canvas.path(fall, width: 2.4, rgb(0xF2FAFF))
        canvas.path(fall.dropLast(), width: 0.8, rgb(0xB8DCF4))
        canvas.outline(rgb(0x1C2A1E))
    }
}
