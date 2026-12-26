import Foundation

extension DungeonSprites {
    /// A fir of voxels: a short trunk, two plus-shaped layers of leaves, a point, a white cap when snowy.
    private static func sinnohFir(_ s: inout Scene, _ x: Int, _ z: Int, ground: Int, snow: Bool) {
        let leaf = snow ? rgb(0x3E6A58) : rgb(0x2A6A3A)
        s.add(x, ground, z, rgb(0x5A3E26))
        for (layer, reach) in [(1, 1), (2, 1)] {
            for (dx, dz) in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)] where abs(dx) + abs(dz) <= reach && (0..<8).contains(x + dx) && (0..<8).contains(z + dz) {
                s.add(x + dx, ground + layer, z + dz, leaf.mixed(with: snow ? .white : rgb(0x5BBE52), layer == 2 ? 0.3 : 0.1))
            }
        }
        s.add(x, ground + 3, z, snow ? rgb(0xF4F8FF) : leaf.mixed(with: rgb(0x5BBE52), 0.3))
    }

    /// A column of beige stone with a broken, pointed top, lit on its left face.
    private static func sinnohSpear(_ s: inout Scene, _ x: Int, _ z: Int, from: Int, to: Int, tip: Bool) {
        let stone = rgb(0xD2C49E)
        for y in from...to {
            s.add(x, y, z, stone.mixed(with: rgb(0xBFB088), h(y, x + z, 603) * 0.7), left: rgb(0xBFB088), right: rgb(0x80704E))
        }
        if tip { s.add(x, to + 1, z, rgb(0xEADFBE), left: rgb(0xD6C9A4), right: rgb(0x9C8C68)) }
    }

    /// The Wayward Cave from inside, cut open: a cross of brown dirt corridors between stepped walls of rock with pale
    /// edges, purple boulders on the floor, a grey cycling-road pillar piercing the ceiling.
    static func waywardCaveLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let dirt = rgb(0xB08C5C), rock = rgb(0x6C5642), edge = rgb(0xC2A878)
        for x in 0..<8 { for z in 0..<8 {
            let ax = (3...4).contains(x), az = (3...4).contains(z)
            if ax || az {
                s.add(x, 0, z, dirt.mixed(with: rgb(0x7E603E), h(x, z, 601) * 0.8))
                continue
            }
            let back = x < 3 && z < 3, right = x > 4 && z < 3, left = x < 3 && z > 4
            let top = back ? 6 + (x + z) % 2 : right ? 5 : left ? 3 : 1
            for y in 0..<top {
                let lit = y == top - 1
                s.add(x, y, z, lit ? edge.mixed(with: rock, h(x, z, 602) * 0.5) : rock.mixed(with: rgb(0x4C3A2C), h(x + y, z, 603) * 0.8))
            }
        } }
        for y in 7...11 { s.add(1, y, 1, rgb(0xB4B6BE), left: rgb(0x8E909A), right: rgb(0x6A6C78)) }
        s.add(1, 12, 1, rgb(0xD0D2D8))
        for (x, z) in [(4, 3), (3, 5), (4, 5), (4, 6), (6, 4), (7, 3)] { s.add(x, 1, z, rgb(0xB890AA), left: rgb(0x8A6682), right: rgb(0x624A5C)) }
        s.add(3, 0, 7, rgb(0x7E603E))
        s.draw(&canvas)
        canvas.outline(rgb(0x120C08))
    }

    /// The back chamber of Turnback Cave, cut open: a very dark green-grey floor, a square brown dais with a small stair,
    /// two grey stone ramps beside it, ochre glyphs on the back wall.
    static func turnbackCaveLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let wall = rgb(0x4E3E2C), floor = rgb(0x354438), dais = rgb(0x8A6A48), grey = rgb(0x8A9096)
        for x in 0..<8 { for z in 0..<8 {
            if x == 0 || z == 0 {
                for y in 0...6 { s.add(x, y, z, wall.mixed(with: rgb(0x3A2C20), h(x + y, z, 611) * 0.6)) }
                continue
            }
            s.add(x, 0, z, floor.mixed(with: rgb(0x2A372E), h(x, z, 612) * 0.9))
        } }
        for z in 2...7 { let top = 1 + (z < 5 ? 2 : z < 7 ? 1 : 0)
            for y in 1...top { s.add(1, y, z, y == top && z.isMultiple(of: 2) ? grey.mixed(with: .white, 0.15) : grey) } }
        for x in 3...7 { let top = 1 + (x < 5 ? 2 : x < 7 ? 1 : 0)
            for y in 1...top { s.add(x, y, 1, y == top && x.isMultiple(of: 2) ? grey.mixed(with: .white, 0.15) : grey) } }
        for x in 3...6 { for z in 3...5 {
            s.add(x, 1, z, dais)
            s.add(x, 2, z, x == 3 || x == 6 || z == 3 || z == 5 ? dais.mixed(with: rgb(0xC8A878), 0.5) : floor.mixed(with: rgb(0x4A5A48), 0.3))
        } }
        for x in 4...5 { s.add(x, 1, 6, rgb(0x6E727C)); s.add(x, 1, 7, rgb(0x5A5E68)) }
        s.draw(&canvas)
        let back = { (x: Double, y: Double) in s.point(x, 1, y) }
        for (i, x) in [3.3, 4.2, 5.1, 6.0].enumerated() {
            let y = 5.4
            let marks: [[(Double, Double)]] = [
                [(0, 0), (0.5, 0.9), (0.3, 1.6)], [(0, 1.2), (0.6, 1.2), (0.3, 0.3)], [(0, 0), (0.6, 0), (0, 1.5), (0.6, 1.5)], [(0.2, 0), (0.2, 1.5), (0.7, 0.8)],
            ]
            canvas.path(marks[i].map { back(x + $0.0, y + $0.1) }, width: 0.8, rgb(0xD29A3E))
        }
        canvas.outline(rgb(0x0A100C))
    }

    /// Mount Stark from the Stadium card: a lone jagged brown-ochre peak with pale edges under an ash-grey cap, a cave
    /// arch at its foot glowing red with a little grey smoke, a forest of firs round the bottom.
    static func starkMountainLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let ash = rgb(0xA6A29E)
        var heights = [[Int]](repeating: [Int](repeating: 1, count: 8), count: 8)
        for x in 0..<8 { for z in 0..<8 {
            let d = abs(Double(x) - 3) + abs(Double(z) - 3)
            let tall = max(1, Int((14 - d * 1.55 + h(x, z, 621) * 1.8).rounded()))
            heights[x][z] = z == 7 || x >= 6 || z == 0 && x == 0 ? 1 : min(tall, 13)
        } }
        heights[3][2] = 12; heights[4][3] = 9; heights[2][3] = 10; heights[3][4] = 8
        for x in 0..<8 { for z in 0..<8 {
            let top = heights[x][z]
            guard top > 1 else { s.add(x, 0, z, rgb(0x5E8A4A).mixed(with: rgb(0x4A7A40), h(x, z, 622))); continue }
            for y in 0..<top {
                let n = (x + 1 < 8 ? heights[x + 1][z] : 0) < top || (z + 1 < 8 ? heights[x][z + 1] : 0) < top
                let c: C = y >= 10 ? ash.mixed(with: rgb(0x827E7C), h(x + y, z, 623) * 0.5)
                    : y == top - 1 && n ? rgb(0xC9A468) : rgb(0x94703F).mixed(with: rgb(0x6A4E2A), h(x + y, z, 624))
                s.add(x, y, z, c)
            }
        } }
        s.add(1, 1, 6, rgb(0x1A1210), left: rgb(0xC83A1A)); s.add(2, 1, 6, rgb(0x1A1210), left: rgb(0xFF8A2C)); s.add(3, 1, 6, rgb(0x1A1210), left: rgb(0xE8461C))
        for x in 1...3 { s.add(x, 2, 6, rgb(0x1A1210), left: rgb(0x2A1A14)) }
        for (x, z) in [(5, 7), (7, 5), (7, 1), (0, 1), (6, 6)] { sinnohFir(&s, x, z, ground: 1, snow: false) }
        s.draw(&canvas)
        canvas.outline(rgb(0x1C140C))
        let (cx, cy) = s.point(5, 7, 3)
        for (i, r) in [1.8, 2.4, 2.8].enumerated() {
            canvas.ball(cx + 1 + Double(i) * 2.2, cy - 3 - Double(i) * 3.2, r * 0.8, rgb(0x9A98A0).mixed(with: rgb(0xCCCAD0), Double(i) / 3), gloss: 0.1)
        }
    }

    /// The Snowpoint Temple: a low wide block under a thick flat snow roof, four round pillars of blue-grey stone studded
    /// with pale dots, a small stair up to a dark door, snow-laden firs all round.
    static func snowpointTempleLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let stone = rgb(0x3E4C6C), snow = rgb(0xF4F8FF)
        for x in 0..<8 { for z in 0..<8 { s.add(x, 0, z, rgb(0xEAF1FA).mixed(with: rgb(0xD0DEEE), h(x, z, 631) * 0.8), left: rgb(0xA8BAD2), right: rgb(0x8498B6)) } }
        for x in 1...6 { for z in 1...3 { s.add(x, 1, z, rgb(0x7C879C)) } }
        for x in 1...6 { for z in 1...2 { for y in 2...5 {
            s.add(x, y, z, stone.mixed(with: rgb(0x4E5A72), h(x + y, z, 632) * 0.6),
                  left: z == 2 && (3...4).contains(x) && y <= 4 ? rgb(0x0E1018) : nil)
        } } }
        for x in [1, 2, 5, 6] { for y in 1...5 { s.add(x, y, 4, rgb(0x9AAAC8), left: rgb(0x7C8CAC), right: rgb(0x586890)) } }
        for x in 1...6 { for z in 1...4 {
            s.add(x, 6, z, rgb(0x56627A))
            s.add(x, 7, z, snow, left: rgb(0xB4C6DE), right: rgb(0x94A8C6))
        } }
        for x in 3...4 { s.add(x, 1, 4, rgb(0x848FA4)); s.add(x, 1, 5, rgb(0x6E7A90)) }
        for (x, z) in [(0, 1), (0, 4), (7, 1), (7, 4), (0, 7), (7, 7)] { sinnohFir(&s, x, z, ground: 1, snow: true) }
        s.draw(&canvas)
        for x in [1, 2, 5, 6] { for y in 1...5 {
            let (px, py) = s.point(Double(x) + 0.5, 5, Double(y) + 0.5)
            if (x + y) % 2 == 0 { canvas.set(Int(px), Int(py), rgb(0xD4E4F8)) }
        } }
        canvas.outline(rgb(0x1E2840))
    }

    /// The Spear Pillar: a ruined temple on a striated red-brown cliff, a stair of dark steps up to a cracked beige
    /// pavement, two rows of fat fluted columns with gold bands and jagged broken tops, fallen drums, mist at the edges.
    static func spearPillarLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let slab = rgb(0xD0C29C)
        for x in 0..<8 { for z in 0..<8 {
            for y in 0...1 { s.add(x, y, z, y.isMultiple(of: 2) ? rgb(0x6A3A2E) : rgb(0x96523E).mixed(with: rgb(0x6A3A2E), h(x, z, 641) * 0.7), left: rgb(0x7A3E30), right: rgb(0x522C26)) }
            if z >= 6, (3...4).contains(x) { continue }
            s.add(x, 2, z, slab.mixed(with: rgb(0xB8A880), h(x, z, 642) * 0.7), left: rgb(0x8C7E64), right: rgb(0x6A5E48))
        } }
        for z in 6...7 { for x in 3...4 { s.add(x, z == 6 ? 1 : 0, z, rgb(0x4C505C).mixed(with: rgb(0x6A6E7C), h(x, z, 644))) } }
        for x in 2...5 { for z in 3...4 { s.add(x, 2, z, rgb(0xBFB088).mixed(with: rgb(0xE4D8B4), (x + z).isMultiple(of: 2) ? 0.5 : 0.1)) } }
        let tops: [(Int, Int, Int, Int)] = [(1, 0, 8, 2), (6, 0, 5, 1), (1, 3, 6, 3), (6, 3, 9, 0), (1, 6, 4, 1), (6, 6, 7, 2)]
        for (x, z, top, jag) in tops {
            for y in 3...top {
                let band = y == 4
                s.add(x, y, z, band ? rgb(0xE0B85C) : slab.mixed(with: rgb(0xB8A880), h(y, x + z, 603) * 0.7),
                      left: band ? rgb(0xB8923E) : rgb(0xBFB088), right: band ? rgb(0x8A6C2C) : rgb(0x80704E))
            }
            if jag > 0 { s.add(x, top + 1, z, rgb(0xEADFBE), left: rgb(0xD6C9A4), right: rgb(0x9C8C68)) }
            if jag > 1 { s.add(x + (x < 4 ? 1 : -1), top, z, rgb(0xD6C9A4)) }
        }
        s.add(3, 3, 2, rgb(0xC8BA94)); s.add(4, 3, 5, rgb(0xC8BA94))
        s.add(5, 3, 1, rgb(0xB8AA84)); s.add(2, 3, 7, rgb(0xB8AA84))
        s.draw(&canvas)
        canvas.outline(rgb(0x2A1810))
    }

    /// The Hall of Origin, the Spear Pillar lifted into the clouds: the same red-brown cliff and beige pavement under a
    /// golden cloud band, two rows of gold-banded broken columns, a glass stair leading to a glass platform on glass legs
    /// with a gold ring in its middle, cyan light sparkling above it.
    static func hallOfOriginLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let slab = rgb(0xD0C29C)
        let glassTop = [rgb(0xE6FBFF), rgb(0xA6E4F6)], glassL = rgb(0x62B4DC), glassR = rgb(0x3E86B8)
        for x in 0..<8 { for z in 0..<8 {
            s.add(x, 0, z, rgb(0x96523E).mixed(with: rgb(0x6A3A2E), h(x, z, 661) * 0.7), left: rgb(0x7A3E30), right: rgb(0x522C26))
            let cloud = rgb(0xFFE08A).mixed(with: rgb(0xFFF6D8), h(x, z, 662) * 0.6)
            s.add(x, 1, z, cloud, left: rgb(0xF2C468), right: rgb(0xD09C4C), glow: true)
            if z >= 6, (3...4).contains(x) { continue }
            let under = (2...5).contains(x) && z <= 4
            s.add(x, 2, z, under ? rgb(0x9CB8BE) : slab.mixed(with: rgb(0xB8A880), h(x, z, 663) * 0.7).mixed(with: rgb(0xFFE08A), Double(x + z) < 3 || x + z > 11 ? 0.3 : 0),
                  left: rgb(0x8C7E64), right: rgb(0x6A5E48))
        } }
        for x in 2...5 { for z in 0...4 {
            let corner = (x == 2 || x == 5) && (z == 0 || z == 4)
            if corner { for y in 3...4 { s.add(x, y, z, rgb(0xBFEFFF), left: glassL, right: glassR, glow: true) } }
            let ring = (3...4).contains(x) && (1...3).contains(z)
            s.add(x, 5, z, ring ? rgb(0xFFD860) : glassTop[(x + z) % 2], left: glassL, right: glassR, glow: true)
        } }
        for (z, ys) in [(5, 3...5), (6, 3...4), (7, 3...3)] where z < 8 { for x in 3...4 { for y in ys {
            s.add(x, y, z, y == ys.upperBound ? glassTop[(x + z) % 2] : rgb(0xBFEFFF), left: glassL, right: glassR, glow: true)
        } } }
        let tops: [(Int, Int, Int, Int)] = [(0, 0, 8, 2), (7, 0, 7, 1), (0, 2, 7, 1), (7, 2, 6, 2), (0, 4, 6, 0), (7, 4, 4, 1), (0, 6, 5, 2), (7, 6, 4, 1),
                                            (1, 1, 5, 1), (6, 1, 4, 1), (1, 5, 4, 0)]
        for (x, z, top, jag) in tops {
            for y in 3...top {
                let band = y == 4
                s.add(x, y, z, band ? rgb(0xE0B85C) : slab.mixed(with: rgb(0xB8A880), h(y, x + z, 603) * 0.7),
                      left: band ? rgb(0xB8923E) : rgb(0xBFB088), right: band ? rgb(0x8A6C2C) : rgb(0x80704E))
            }
            if jag > 0 { s.add(x, top + 1, z, rgb(0xEADFBE), left: rgb(0xD6C9A4), right: rgb(0x9C8C68)) }
            if jag > 1 { s.add(x + (x < 4 ? 1 : -1), top, z, rgb(0xD6C9A4)) }
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x2A1810))
        for (px, pz, py, r) in [(3.5, 1.5, 7.0, 1.6), (5.0, 3.0, 6.6, 1.1), (2.5, 3.5, 7.4, 1.0)] {
            let (cx, cy) = s.point(px, pz, py)
            canvas.sparkle(cx, cy, r, rgb(0xE6FBFF))
        }
    }
}
