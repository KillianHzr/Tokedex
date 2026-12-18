import Foundation

extension DungeonSprites {
    private static func loreBlock(_ canvas: inout EggCanvas, _ s: Scene, _ xs: ClosedRange<Double>, _ zs: ClosedRange<Double>,
                                  _ ys: ClosedRange<Double>, _ c: C, left: C? = nil, right: C? = nil) {
        let (x0, x1, z0, z1, y0, y1) = (xs.lowerBound, xs.upperBound, zs.lowerBound, zs.upperBound, ys.lowerBound, ys.upperBound)
        poly(&canvas, [s.point(x0, z1, y1), s.point(x1, z1, y1), s.point(x1, z1, y0), s.point(x0, z1, y0)], left ?? c.mixed(with: .black, 0.2))
        poly(&canvas, [s.point(x1, z1, y1), s.point(x1, z0, y1), s.point(x1, z0, y0), s.point(x1, z1, y0)], right ?? c.mixed(with: .black, 0.38))
        poly(&canvas, [s.point(x0, z0, y1), s.point(x1, z0, y1), s.point(x1, z1, y1), s.point(x0, z1, y1)], c.mixed(with: .white, 0.1))
    }

    private static func loreRoof(_ canvas: inout EggCanvas, _ s: Scene, _ xs: ClosedRange<Double>, _ zs: ClosedRange<Double>,
                                 y: Double, rise: Double, inset: Double, _ c: C) {
        let (x0, x1, z0, z1) = (xs.lowerBound, xs.upperBound, zs.lowerBound, zs.upperBound)
        let (a0, a1, b0, b1, top) = (x0 + inset, x1 - inset, z0 + inset, z1 - inset, y + rise)
        poly(&canvas, [s.point(x0, z1, y), s.point(x1, z1, y), s.point(a1, b1, top), s.point(a0, b1, top)], c.mixed(with: .black, 0.15))
        poly(&canvas, [s.point(x1, z1, y), s.point(x1, z0, y), s.point(a1, b0, top), s.point(a1, b1, top)], c.mixed(with: .black, 0.36))
        poly(&canvas, [s.point(a0, b0, top), s.point(a1, b0, top), s.point(a1, b1, top), s.point(a0, b1, top)], c.mixed(with: .white, 0.08))
        let eave = c.mixed(with: .white, 0.3)
        let (p, q, r) = (s.point(x0, z1, y), s.point(x1, z1, y), s.point(x1, z0, y))
        canvas.line(p.0, p.1, q.0, q.1, width: 1, eave)
        canvas.line(q.0, q.1, r.0, r.1, width: 1, eave.mixed(with: .black, 0.25))
    }

    private static func loreLeftFace(_ canvas: inout EggCanvas, _ s: Scene, x: ClosedRange<Double>, z: Double, y: ClosedRange<Double>, _ c: C) {
        canvas.polygon([s.point(x.lowerBound, z, y.upperBound), s.point(x.upperBound, z, y.upperBound),
                        s.point(x.upperBound, z, y.lowerBound), s.point(x.lowerBound, z, y.lowerBound)], c, shade: false)
    }

    private static func loreRightFace(_ canvas: inout EggCanvas, _ s: Scene, x: Double, z: ClosedRange<Double>, y: ClosedRange<Double>, _ c: C) {
        canvas.polygon([s.point(x, z.lowerBound, y.upperBound), s.point(x, z.upperBound, y.upperBound),
                        s.point(x, z.upperBound, y.lowerBound), s.point(x, z.lowerBound, y.lowerBound)], c, shade: false)
    }

    private static func loreTree(_ canvas: inout EggCanvas, _ s: Scene, _ x: Double, _ z: Double, y: Double, _ colors: [C]) {
        let (bx, by) = s.point(x, z, y)
        canvas.line(bx, by, bx, by - 6, width: 2, rgb(0x5A3A24))
        let spots: [(Double, Double, Double)] = [(-3.2, -6.5, 3.6), (3.2, -6.5, 3.6), (0, -9.5, 4.4), (0, -6, 4.2)]
        for (i, (dx, dy, r)) in spots.enumerated() { canvas.ball(bx + dx, by + dy, r, colors[i % colors.count], gloss: 0.15) }
    }

    private static func lorePine(_ canvas: inout EggCanvas, _ s: Scene, _ x: Double, _ z: Double, _ c: C) {
        loreBlock(&canvas, s, (x - 0.15)...(x + 0.15), (z - 0.15)...(z + 0.15), 1...1.6, rgb(0x5A3A24))
        for (k, (half, rise)) in [(0.95, 1.1), (0.72, 1.1), (0.48, 1.2)].enumerated() {
            let y = 1.3 + Double(k) * 0.95
            loreRoof(&canvas, s, (x - half)...(x + half), (z - half)...(z + half), y: y, rise: rise, inset: half * 0.72, c.mixed(with: .white, Double(k) * 0.05))
        }
    }

    private static func loreBehind(_ canvas: inout EggCanvas, _ draw: (inout EggCanvas) -> Void) {
        var layer = EggCanvas(size: canvas.size)
        draw(&layer)
        let front = canvas
        for y in 0..<canvas.size {
            for x in 0..<canvas.size where front.isEmpty(x, y) && !layer.isEmpty(x, y) {
                let i = (y * canvas.size + x) * 4
                canvas.set(x, y, C(Double(layer.pixels[i]) / 255, Double(layer.pixels[i + 1]) / 255, Double(layer.pixels[i + 2]) / 255))
            }
        }
    }

    /// Sprout Tower in the anime: a narrow wooden pagoda of three storeys under three grey-green tiled roofs that shrink
    /// upward, the dark central pillar just showing above the last one, on a pink-beige courtyard with a paved path and a pond.
    static func sproutTowerLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let pond: (Int, Int) -> Bool = { x, z in x >= 5 && z >= 5 && z <= 6 }
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            if pond(x, z) { return rgb(0x5AA8E0).mixed(with: rgb(0x8AD0F0), h(x, z, 601)) }
            if (2...3).contains(x) && z >= 4 { return rgb(0xB8C8C0).mixed(with: rgb(0xA4B6B0), h(x, z, 602)) }
            return rgb(0xD8B8A0).mixed(with: rgb(0xC6A08C), h(x, z, 603))
        }, side: rgb(0xA88470))
        for (x, z) in [(4, 5), (4, 6), (5, 7), (6, 7), (7, 7), (7, 4)] { s.add(x, 1, z, rgb(0xDCE0DC)) }
        s.draw(&canvas)
        loreTree(&canvas, s, 6.4, 1.2, y: 1, [rgb(0x4E9A44), rgb(0x68B050), rgb(0x3E8A3E), rgb(0x5AA84A)])
        loreTree(&canvas, s, 0.8, 6.4, y: 1, [rgb(0x5AA84A), rgb(0x7CC050), rgb(0x4E9A44), rgb(0x68B050)])
        let wood = rgb(0xC89A5A), roof = rgb(0x6F8E8A), dark = rgb(0x6B4A2B), pane = rgb(0xF0E4C8)
        loreBlock(&canvas, s, 1.7...4.3, 1.7...4.3, 1...1.5, rgb(0xB8C0B8))
        loreBlock(&canvas, s, 1.9...4.1, 1.9...4.1, 1.5...3.4, wood)
        for k in 0..<3 {
            let a = 2.15 + Double(k) * 0.65
            loreLeftFace(&canvas, s, x: a...(a + 0.5), z: 4.1, y: 1.9...3.0, pane)
            loreRightFace(&canvas, s, x: 4.1, z: a...(a + 0.5), y: 1.9...3.0, pane.mixed(with: .black, 0.3))
        }
        loreLeftFace(&canvas, s, x: 2.85...3.15, z: 4.1, y: 1.5...2.6, dark)
        loreRoof(&canvas, s, 0.8...5.2, 0.8...5.2, y: 3.4, rise: 1.0, inset: 0.9, roof)
        loreBlock(&canvas, s, 2.05...3.95, 2.05...3.95, 4.2...6.0, wood)
        for k in 0..<2 {
            let a = 2.35 + Double(k) * 0.8
            loreLeftFace(&canvas, s, x: a...(a + 0.55), z: 3.95, y: 4.7...5.5, pane)
            loreRightFace(&canvas, s, x: 3.95, z: a...(a + 0.55), y: 4.7...5.5, pane.mixed(with: .black, 0.3))
        }
        loreBlock(&canvas, s, 1.8...4.2, 1.8...4.2, 4.2...4.55, dark.mixed(with: .white, 0.25))
        loreRoof(&canvas, s, 1.3...4.7, 1.3...4.7, y: 6.0, rise: 0.9, inset: 0.7, roof)
        loreBlock(&canvas, s, 2.3...3.7, 2.3...3.7, 6.7...8.3, wood)
        loreLeftFace(&canvas, s, x: 2.6...3.4, z: 3.7, y: 7.1...7.9, pane)
        loreRightFace(&canvas, s, x: 3.7, z: 2.6...3.4, y: 7.1...7.9, pane.mixed(with: .black, 0.3))
        loreBlock(&canvas, s, 2.1...3.9, 2.1...3.9, 6.7...7.0, dark.mixed(with: .white, 0.25))
                loreRoof(&canvas, s, 1.9...4.1, 1.9...4.1, y: 8.3, rise: 0.8, inset: 0.75, roof)
        loreBlock(&canvas, s, 2.7...3.3, 2.7...3.3, 9.0...10.2, rgb(0x5A3824))
        for (x, z) in [(1.4, 4.6), (4.8, 4.5), (1.0, 5.2)] {
            let (bx, by) = s.point(x, z, 1.4)
            canvas.ball(bx, by, 2.2, rgb(0x4E9A44), gloss: 0.15)
        }
        canvas.outline(rgb(0x2E2A26))
    }

    /// Burned Tower: a low pavilion of dark red walls and blackened wood under a blue-grey roof holed at the top, on a scorched
    /// terrace with a stair, ringed by red-orange maples.
    static func burnedTowerLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        s.ground({ x, z in (1...6).contains(x) && (1...5).contains(z) ? 2 : 1 }, top: { x, z, y in
            if y == 1 { return rgb(0x6A4A3C).mixed(with: rgb(0x4A3A34), h(x, z, 611)) }
            return rgb(0x5E5048).mixed(with: rgb(0x3E3632), h(x, z, 612))
        }, side: rgb(0x4A3A32))
        s.add(3, 2, 6, rgb(0x7A6458)); s.add(4, 2, 6, rgb(0x7A6458))
        s.add(3, 1, 7, rgb(0x6A5448)); s.add(4, 1, 7, rgb(0x6A5448))
        s.draw(&canvas)
        let reds = [rgb(0xE0502A), rgb(0xC83A22), rgb(0xF08A30), rgb(0xD84A28)]
        loreTree(&canvas, s, 0.8, 0.8, y: 1, reds)
        loreTree(&canvas, s, 2.4, 0.5, y: 1, reds.reversed())
        loreTree(&canvas, s, 6.9, 0.7, y: 1, reds.reversed())
        loreTree(&canvas, s, 0.5, 4.6, y: 1, [rgb(0xF08A30), rgb(0xE0502A), rgb(0xD84A28), rgb(0xC83A22)])
        let wall = rgb(0x7A2A28), roof = rgb(0x5A6A94), char = rgb(0x2A2220)
        loreBlock(&canvas, s, 1.9...5.5, 1.7...5.1, 2...5.0, wall, left: wall.mixed(with: .black, 0.2), right: wall.mixed(with: .black, 0.42))
        loreLeftFace(&canvas, s, x: 2.4...3.5, z: 5.1, y: 2...3.8, char)
        loreLeftFace(&canvas, s, x: 3.9...5.0, z: 5.1, y: 3.0...4.3, rgb(0x7E9488))
        loreLeftFace(&canvas, s, x: 4.2...4.7, z: 5.1, y: 3.2...4.1, rgb(0x5E7468))
        loreRightFace(&canvas, s, x: 5.5, z: 2.3...3.3, y: 3.0...4.2, rgb(0x56685E))
        loreRightFace(&canvas, s, x: 5.5, z: 3.7...4.7, y: 2.2...4.3, char)
        loreRoof(&canvas, s, 1.2...6.2, 1.0...5.8, y: 5.0, rise: 1.5, inset: 1.2, roof)
        let hole = [s.point(2.7, 2.6, 6.5), s.point(4.7, 2.6, 6.5), s.point(4.7, 4.3, 6.5), s.point(2.7, 4.3, 6.5)]
        canvas.polygon(hole, rgb(0x1E1A1C), shade: false)
        let (b0, b1, b2, b3) = (s.point(2.5, 3.2, 6.7), s.point(4.9, 3.8, 6.7), s.point(3.6, 2.4, 6.7), s.point(4.0, 4.5, 6.6))
        canvas.line(b0.0, b0.1, b1.0, b1.1, width: 1.2, rgb(0x4A3224))
        canvas.line(b2.0, b2.1, b3.0, b3.1, width: 1.2, rgb(0x4A3224))
        let notch = [s.point(2.2, 5.3, 5.2), s.point(3.2, 5.3, 5.2), s.point(3.4, 4.9, 5.9), s.point(2.6, 4.9, 5.9)]
        canvas.polygon(notch, rgb(0x2A2024), shade: false)
        let (px, py) = s.point(6.2, 5.4, 2)
        canvas.line(px, py, px - 1.5, py - 7, width: 1.5, char)
        loreBlock(&canvas, s, 4.7...5.2, 5.6...6.1, 2...2.5, rgb(0x8A8A86))
        canvas.outline(rgb(0x241418))
    }

    /// Bell Tower in the anime: a very tall, narrow tower of eight small blue-grey roofs with gold balconies and a gold spire,
    /// a six-band rainbow behind it, on a stone forecourt with autumn maples.
    static func bellTowerLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            let slab = (x + z).isMultiple(of: 2)
            return (slab ? rgb(0xB4AE9E) : rgb(0xA29C8E)).mixed(with: rgb(0x8E8A7E), h(x, z, 621) * 0.4)
        }, side: rgb(0x726E64))
        for (x, z) in [(0, 0), (1, 0), (0, 1), (7, 0), (6, 0), (7, 1), (0, 7), (7, 7)] { s.add(x, 1, z, rgb(0x6AAA4E)) }
        s.draw(&canvas)
        loreTree(&canvas, s, 6.4, 1.0, y: 2, [rgb(0xE0502A), rgb(0xF08A30), rgb(0xC83A22), rgb(0xD84A28)])
        loreTree(&canvas, s, 0.9, 6.3, y: 1, [rgb(0xF08A30), rgb(0xE0502A), rgb(0xD84A28), rgb(0xC83A22)])
        let wall = rgb(0xE4E0D0), roof = rgb(0x8AA2C4), gold = rgb(0xE0B040)
        for k in 0..<8 {
            let y0 = 1 + Double(k) * 1.55, half = 1.45 - Double(k) * 0.08, cx = 3.5
            loreBlock(&canvas, s, (cx - half + 0.2)...(cx + half - 0.2), (cx - half + 0.2)...(cx + half - 0.2), y0...(y0 + 0.85), wall)
            let edge = cx + half - 0.2
            for j in 0..<1 {
                let a = cx - half * 0.2 + Double(j) * half * 0.75
                loreLeftFace(&canvas, s, x: a...(a + 0.32), z: edge, y: (y0 + 0.4)...(y0 + 0.8), rgb(0x3A4458))
            }
            loreRightFace(&canvas, s, x: edge, z: (cx - 0.15)...(cx + 0.35), y: (y0 + 0.4)...(y0 + 0.85), rgb(0x2A3244))
            loreBlock(&canvas, s, (cx - half)...(cx + half), (cx - half)...(cx + half), y0...(y0 + 0.25), gold)
            loreRoof(&canvas, s, (cx - half - 0.15)...(cx + half + 0.15), (cx - half - 0.15)...(cx + half + 0.15), y: y0 + 0.85, rise: 0.7, inset: half * 0.6, roof)
        }
        loreBlock(&canvas, s, 3.3...3.7, 3.3...3.7, 13.2...15.4, gold)
        let (sx, sy) = s.point(3.5, 3.5, 15.7)
        canvas.ball(sx, sy, 1.7, gold.mixed(with: .white, 0.2), gloss: 0.4)
        canvas.outline(rgb(0x232838))
        loreBehind(&canvas) { layer in
            let bands = [0xFF5A5A, 0xFFA040, 0xFFE050, 0x60D070, 0x50A8F0, 0xA070E0]
            for (i, hex) in bands.enumerated() {
                let rx = 22.0 - Double(i) * 1.2, ry = 32.0 - Double(i) * 1.2
                let pts = stride(from: 0.0, through: Double.pi, by: 0.1).map { a in (34 + rx * cos(a), 50 - ry * sin(a)) }
                layer.path(pts, width: 1.6, rgb(hex))
            }
        }
    }

    /// Ruins of Alph on the Undaunted card: a low pavilion of dark olive stone blocks with a flat roof and a black doorway,
    /// a big stone disc lit yellow on the ground, tufts of grass and rocks, an Unown floating beside it.
    static func ruinsOfAlphLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            rgb(0x8C8658).mixed(with: rgb(0x6E6A44), h(x, z, 631) * 0.9)
        }, side: rgb(0x5A5638))
        s.draw(&canvas)
        let stone = rgb(0x6E6A40)
        loreBlock(&canvas, s, 2.2...6.8, 0.2...3.8, 1...4.0, stone)
        let left = stone.mixed(with: .black, 0.2), right = stone.mixed(with: .black, 0.38)
        for k in 0..<3 {
            let y = 1.9 + Double(k) * 0.9
            let (a, b) = (s.point(2.2, 3.8, y), s.point(6.8, 3.8, y))
            canvas.line(a.0, a.1, b.0, b.1, width: 0.8, left.mixed(with: .black, 0.3))
            let (c, d) = (s.point(6.8, 3.8, y), s.point(6.8, 0.2, y))
            canvas.line(c.0, c.1, d.0, d.1, width: 0.8, right.mixed(with: .black, 0.3))
        }
        loreLeftFace(&canvas, s, x: 3.9...5.1, z: 3.8, y: 1...3.0, rgb(0x14120E))
        let slab = stone.mixed(with: .white, 0.12)
        loreBlock(&canvas, s, 1.9...7.1, 0.0...4.1, 4.0...4.5, slab)
        let seam = slab.mixed(with: .black, 0.3)
        for k in 1..<5 {
            let z = Double(k) * 0.82
            let (a, b) = (s.point(1.9, z, 4.5), s.point(7.1, z, 4.5))
            canvas.line(a.0, a.1, b.0, b.1, width: 0.7, seam)
        }
        for x in [3.6, 5.3] {
            let (a, b) = (s.point(x, 0.0, 4.5), s.point(x, 4.1, 4.5))
            canvas.line(a.0, a.1, b.0, b.1, width: 0.7, seam)
        }
        let (e0, e1) = (s.point(1.9, 4.1, 4.25), s.point(7.1, 4.1, 4.25))
        canvas.line(e0.0, e0.1, e1.0, e1.1, width: 0.7, seam)
        let sprout = rgb(0x6AAA3E)
        for (x, z) in [(1.2, 3.5), (5.8, 5.0), (7.0, 4.2), (2.6, 4.6), (6.6, 6.6), (4.2, 6.2)] {
            let (px, py) = s.point(x, z, 1)
            for dx in [-1.0, 0, 1.0] { canvas.line(px + dx, py, px + dx * 1.6, py - 3, width: 0.9, sprout) }
        }
        let (dx, dy) = s.point(2.7, 5.5, 1)
        canvas.ellipse(dx, dy + 1.2, 12, 6, rgb(0x3E3A26), flat: true)
        canvas.ellipse(dx, dy, 12, 6, rgb(0xC4BE88), flat: true)
        canvas.ellipse(dx, dy, 10, 5, rgb(0x5E5A3A), flat: true)
        canvas.ellipse(dx, dy, 8.6, 4.3, rgb(0xB4AE7A), flat: true)
        canvas.ellipse(dx, dy, 5.4, 2.7, rgb(0x5E5A3A), flat: true)
        canvas.ellipse(dx, dy, 4.4, 2.2, rgb(0xFFE848), flat: true)
        canvas.ellipse(dx, dy, 2.2, 1.1, rgb(0xFFFAD0), flat: true)
        canvas.line(dx - 12, dy - 0.3, dx - 5, dy - 0.1, width: 1.4, rgb(0xFFE848))
        canvas.line(dx + 5, dy + 0.1, dx + 12, dy + 0.3, width: 1.4, rgb(0xFFE848))
        for (x, z, r) in [(0.8, 1.5, 1.7), (1.9, 0.9, 1.3), (6.8, 6.9, 1.5)] {
            let (rx, ry) = s.point(x, z, 1)
            canvas.ball(rx, ry - 1, r, rgb(0x4A4838), gloss: 0.2)
        }
        let (ux, uy) = (50.0, 31.0)
        let ink = rgb(0x24202C)
        canvas.line(ux - 4.5, uy + 4.5, ux + 4.5, uy - 4.5, width: 2, ink)
        canvas.line(ux - 4.5, uy - 4.5, ux + 4.5, uy + 4.5, width: 2, ink)
        canvas.ball(ux, uy, 3.6, ink, gloss: 0)
        canvas.ball(ux, uy, 2.2, rgb(0xF4F4F4), gloss: 0)
        canvas.ball(ux, uy, 1, ink, gloss: 0)
        canvas.outline(rgb(0x1E1C10))
    }

    /// Professor Elm's Laboratory at New Bark Town: a long cream wooden lab under a green-teal roof with a big window, a white
    /// windmill beside it, a red mailbox, a sand path on turquoise grass and a border of pines.
    static func elmLabLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            if (x >= 6 && z >= 3 && z <= 4) || (z >= 5 && x >= 2 && x <= 6) || (x == 6 && z >= 3) {
                return rgb(0xDCC48C).mixed(with: rgb(0xC8AE76), h(x, z, 641))
            }
            return rgb(0x6CCBAA).mixed(with: rgb(0x4FB496), h(x, z, 642))
        }, side: rgb(0x8A6A3C))
        s.draw(&canvas)
        for (x, z) in [(0.5, 0.5), (2.6, 0.4), (5.0, 0.4), (7.3, 0.5), (0.5, 3.0), (0.5, 5.6)] { lorePine(&canvas, s, x, z, rgb(0x3E7A44)) }
        let cream = rgb(0xF2E4BC), teal = rgb(0x2F9A84)
        loreBlock(&canvas, s, 1.0...5.4, 1.0...3.6, 1...3.2, cream, left: cream.mixed(with: .black, 0.14), right: cream.mixed(with: .black, 0.34))
        loreLeftFace(&canvas, s, x: 1.5...3.9, z: 3.6, y: 1.6...2.9, rgb(0x6A5A3C))
        loreLeftFace(&canvas, s, x: 1.65...3.75, z: 3.6, y: 1.75...2.8, rgb(0xA4DCF0))
        loreLeftFace(&canvas, s, x: 2.65...2.7, z: 3.6, y: 1.75...2.8, rgb(0x6A5A3C))
        loreLeftFace(&canvas, s, x: 4.4...5.1, z: 3.6, y: 1...2.5, rgb(0x7A4A24))
        loreRightFace(&canvas, s, x: 5.4, z: 1.5...2.4, y: 1.8...2.8, rgb(0xA4DCF0).mixed(with: .black, 0.25))
        let gable = [s.point(5.4, 1.0, 3.2), s.point(5.4, 3.6, 3.2), s.point(5.4, 2.3, 4.7)]
        canvas.polygon(gable, cream.mixed(with: .black, 0.34), shade: false)
        let slope = [s.point(0.7, 3.9, 3.1), s.point(5.7, 3.9, 3.1), s.point(5.7, 2.3, 4.8), s.point(0.7, 2.3, 4.8)]
        canvas.polygon(slope, teal.mixed(with: .black, 0.1), shade: false)
        let (e0, e1) = (s.point(0.7, 3.9, 3.1), s.point(5.7, 3.9, 3.1))
        canvas.line(e0.0, e0.1, e1.0, e1.1, width: 1, teal.mixed(with: .white, 0.3))
        let (r0, r1) = (s.point(0.7, 2.3, 4.8), s.point(5.7, 2.3, 4.8))
        canvas.line(r0.0, r0.1, r1.0, r1.1, width: 1, teal.mixed(with: .white, 0.35))
        let (m0, m1) = (s.point(5.7, 3.9, 3.1), s.point(5.7, 2.3, 4.8))
        canvas.line(m0.0, m0.1, m1.0, m1.1, width: 1, teal.mixed(with: .black, 0.3))
        loreBlock(&canvas, s, 6.3...6.8, 1.7...2.2, 1...5.6, rgb(0xF4F6F8))
        let (wx, wy) = s.point(6.55, 2.1, 5.6)
        for k in 0..<3 {
            let a = Double.pi / 2 + Double(k) * 2 * Double.pi / 3 + 0.25
            canvas.line(wx, wy, wx + 8 * cos(a), wy - 8 * sin(a), width: 2, rgb(0xF4F6F8))
        }
        canvas.ball(wx, wy, 1.4, rgb(0xC8CCD2), gloss: 0.3)
        let (mx, my) = s.point(6.0, 4.6, 1)
        canvas.line(mx, my, mx, my - 4.5, width: 1.2, rgb(0x6A5A4A))
        canvas.polygon([(mx - 2.4, my - 4.4), (mx + 2.4, my - 4.4), (mx + 2.4, my - 7), (mx - 2.4, my - 7)], rgb(0xD83A32), shade: false)
        canvas.outline(rgb(0x1E3A32))
    }
}
