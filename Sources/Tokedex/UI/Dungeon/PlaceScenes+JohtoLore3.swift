import Foundation

extension DungeonSprites {
    private static func lorePine(_ canvas: inout EggCanvas, _ x: Double, _ y: Double, _ size: Double) {
        let lit = rgb(0x6E8E2A), shade = rgb(0x56741F)
        canvas.line(x, y, x, y - 3, width: 1.5, rgb(0x4A3A24))
        for (k, w) in [(0.0, 3.4), (3.4, 2.7), (6.4, 1.9)].enumerated() {
            let by = y - 1 - w.0 * size, top = by - 5.5 * size
            canvas.polygon([(x - w.1 - 1, by), (x, by), (x, top)], k.isMultiple(of: 2) ? lit : lit.mixed(with: .white, 0.08))
            canvas.polygon([(x, by), (x + w.1 + 1, by), (x, top)], shade)
        }
    }

    /// National Park: a winding stone path between two greens, two green lamp posts, a bench, a big tree and an orange
    /// flower bed, the blue garlanded arch of the Bug-Catching Contest at its end.
    static func nationalParkLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let pathX: [Int: ClosedRange<Int>] = [0: 3...4, 1: 3...4, 2: 4...5, 3: 3...4, 4: 2...3, 5: 2...3, 6: 3...4, 7: 4...5]
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            if pathX[z]?.contains(x) == true { return rgb(0xE6D8B0).mixed(with: rgb(0xD0C092), h(x, z, 211)) }
            if x >= 5 && z >= 5 { return rgb(0x4FA83A) }
            return (x + z).isMultiple(of: 3) ? rgb(0x8CC850) : rgb(0x4FA83A).mixed(with: rgb(0x8CC850), h(x, z, 213))
        }, side: rgb(0x8A5A30))
        let blue = rgb(0x3A5AC0)
        for y in 1...3 { s.add(2, y, 0, blue); s.add(5, y, 0, blue) }
        s.box(2...5, 4...4, 0...0, blue)
        for x in 3...4 { s.add(x, 3, 0, rgb(0xE8E8F0), left: rgb(0x20202A), right: rgb(0x20202A)) }
        for (x, z) in [(1, 3), (6, 4)] {
            for y in 1...3 { s.add(x, y, z, rgb(0x5A6A4A)) }
            s.add(x, 4, z, rgb(0xFFE070), glow: true)
        }
        s.box(6...7, 1...1, 2...2, rgb(0xF4F4EC))
        s.box(6...7, 2...2, 2...2, rgb(0xF4F4EC))
        for y in 1...3 { s.add(0, y, 2, rgb(0x6A4A38)) }
        s.box(0...1, 4...4, 1...3, rgb(0x3A8A30))
        s.box(0...1, 5...5, 1...2, rgb(0x58B038))
        for (x, z) in [(6, 6), (5, 7), (7, 7)] { s.add(x, 1, z, rgb(0xF08A30)) }
        s.draw(&canvas)
        for k in 0..<7 {
            let (gx, gy) = s.point(3.2 + Double(k) * 0.25, 0.5, 3.4 - abs(Double(k) - 3) * 0.1)
            canvas.ball(gx + 1, gy, 0.7, k.isMultiple(of: 2) ? .white : rgb(0x20202A), gloss: 0)
        }
        canvas.outline(rgb(0x1E3A14))
    }

    /// Route 36: a T of narrow sand path between dense olive pines on turquoise ground, a teal roof peeking out behind the pines.
    static func route36Lore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        func path(_ x: Int, _ z: Int) -> Bool { (3...4).contains(z) || ((3...4).contains(x) && z >= 4) }
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            path(x, z) ? rgb(0xE8D098).mixed(with: rgb(0xD6BE84), h(x, z, 221)) : rgb(0x4EC8A0).mixed(with: rgb(0x3FB890), h(x, z, 223))
        }, side: rgb(0x9A6A48))
        s.box(6...7, 1...2, 0...1, rgb(0xE8E4D0))
        s.box(6...7, 3...3, 0...1, rgb(0x2A8A80))
        s.add(6, 4, 0, rgb(0x2A8A80)); s.add(7, 4, 1, rgb(0x2A8A80))
        s.draw(&canvas)
        for sum in 0...14 { for x in 0..<8 where (0..<8).contains(sum - x) {
            let z = sum - x
            if path(x, z) || (x >= 6 && z <= 1) || (x + z).isMultiple(of: 2) == (x >= 4) && x != 0 && z != 0 { continue }
            let (px, py) = s.point(Double(x) + 0.5, Double(z) + 0.5, 1)
            lorePine(&canvas, px, py, 1)
        } }
        canvas.outline(rgb(0x1E3A14))
    }

    /// Lake of Rage: a bright blue lake ringed with olive pines, a brown cliff in a corner, a red-roofed fisherman's
    /// house on the south-east shore, a single red Gyarados rising out of the water.
    static func lakeOfRageLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        func lake(_ x: Int, _ z: Int) -> Bool { (1...6).contains(x) && (1...6).contains(z) && !(x >= 5 && z <= 1) && !(x >= 6 && z >= 6) }
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            lake(x, z) ? water(x, z, 0, rgb(0x2A80D8)) : rgb(0x5EC8A0).mixed(with: rgb(0x4DB890), h(x, z, 231))
        }, side: rgb(0x8A5A30))
        for (x, z, hgt) in [(5, 0, 4), (6, 0, 5), (7, 0, 5), (5, 1, 3), (6, 1, 4), (7, 1, 4)] {
            for y in 1...hgt { s.add(x, y, z, rgb(0xB08A5A).mixed(with: rgb(0x8E6A40), y.isMultiple(of: 2) ? 0.3 : 0)) }
        }
        s.box(6...7, 1...1, 6...7, rgb(0xE8D8B0))
        s.box(6...7, 2...2, 6...7, rgb(0xE0502C))
        s.box(6...7, 3...3, 6...7, rgb(0xC8442A))
        s.draw(&canvas)
        for sum in 0...14 { for x in 0..<8 where (0..<8).contains(sum - x) {
            let z = sum - x
            let edge = x == 0 || z == 0 || (x == 7 && z >= 2 && z.isMultiple(of: 2))
            if lake(x, z) || (x >= 5 && z <= 1) || (x >= 6 && z >= 6) || !edge { continue }
            let (px, py) = s.point(Double(x) + 0.5, Double(z) + 0.5, 1)
            lorePine(&canvas, px, py, 1)
        } }
        let red = rgb(0xD83A2A), belly = rgb(0xF0D8B0), fin = rgb(0xF2C84A)
        let (wx, wy) = s.point(3.5, 3.4, 1)
        canvas.ellipse(wx, wy + 1, 5, 2, rgb(0xE6F2FF), flat: true)
        canvas.ellipse(wx, wy + 1, 3.4, 1.2, rgb(0x2A80D8), flat: true)
        let k = 0.4
        var head = (wx, wy)
        for i in 0..<7 {
            let u = Double(i) / 6
            let x = wx + 3.5 * k * sin(u * 3.3), y = wy - 1 - u * 19 * k
            let r = (4.8 - u * 1.4) * k
            canvas.ball(x, y, r, red, gloss: 0.4)
            canvas.ball(x + 1.6 * k, y + 0.4, r * 0.5, belly, gloss: 0.1)
            head = (x, y)
        }
        canvas.polygon([(head.0 - 1 * k, head.1 - 4 * k), (head.0 - 4.5 * k, head.1 - 9 * k), (head.0 + 2 * k, head.1 - 5 * k)], fin)
        canvas.ball(head.0 + 1.5 * k, head.1 - 2.5 * k, 4.6 * k, red, gloss: 0.4)
        canvas.polygon([(head.0 + 3.5 * k, head.1 - 4 * k), (head.0 + 10 * k, head.1 - 1.5 * k), (head.0 + 3.5 * k, head.1 + 0.5 * k)], red)
        canvas.polygon([(head.0 + 4 * k, head.1 - 0.5 * k), (head.0 + 8.5 * k, head.1 - 0.5 * k), (head.0 + 5.5 * k, head.1 + 2.2 * k)], belly)
        canvas.line(head.0 - 4 * k, head.1 + 1, head.0 - 7 * k, head.1 + 3 * k, width: 1.2, fin)
        EggDesigns.light(&canvas, head.0 + 3 * k, head.1 - 3.5 * k, .black, behind: false)
        canvas.outline(rgb(0x2A0E0A))
    }

    /// Ilex Forest: the edge of a dark wood under a dense canopy in three greens, a
    /// small two-pitched wooden shrine at the back of a lit patch of grass.
    static func ilexForestLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let greens = [rgb(0x1E5A3A), rgb(0x2E7A3A), rgb(0x58B038)]
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            (1...6).contains(x) && (2...6).contains(z) ? rgb(0x8ACA40).mixed(with: rgb(0x6AB030), h(x, z, 241)) : rgb(0x1E4A2A).mixed(with: rgb(0x143A20), h(x, z, 243))
        }, side: rgb(0x3A2A1A))
        for (x, z, hgt) in [(0, 2, 5), (0, 4, 5), (0, 6, 4), (2, 0, 5), (4, 0, 5), (6, 0, 5)] {
            for y in 1...hgt { s.add(x, y, z, rgb(0x3A2616)) }
            let rx = max(0, x - 1)...min(7, x + 1), rz = max(0, z - 1)...min(7, z + 1)
            s.box(rx, (hgt + 1)...(hgt + 1), rz, greens[0])
            s.box(rx, (hgt + 2)...(hgt + 2), rz, greens[1])
            s.add(x, hgt + 3, z, greens[2])
        }
        s.box(3...4, 1...1, 3...4, rgb(0xE0B068))
        s.box(3...4, 2...2, 3...5, rgb(0xB87A40))
        s.box(3...4, 3...3, 4...4, rgb(0xD09050))
        s.add(3, 1, 4, rgb(0xE0B068), left: rgb(0x2A1A10), right: rgb(0x2A1A10))
        for (x, z) in [(2, 5), (5, 3), (5, 6), (3, 6), (6, 5)] { s.add(x, 2, z, rgb(0xB8E060)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x0A1A10))
    }

    /// Whirl Islands: a light blue sea, a rocky beige islet with a sharp peak and a few pointed rocks, three whirlpools
    /// with a white foam ring and a deep navy heart.
    static func whirlIslandsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 34
        let pillars: [(Int, Int, Int)] = [(6, 0, 4), (7, 1, 3), (0, 6, 3), (5, 7, 2), (7, 6, 2)]
        s.ground({ x, z in
            if let p = pillars.first(where: { $0.0 == x && $0.1 == z }) { return p.2 }
            let d = ((Double(x) - 1.2) * (Double(x) - 1.2) + (Double(z) - 1.2) * (Double(z) - 1.2)).squareRoot()
            return max(1, Int((7.4 - d * 3.0).rounded()))
        }, top: { x, z, y in
            y == 0 ? water(x, z, 0, rgb(0x3AA8E8)) : (y == 1 ? rgb(0xE8D8A8) : rgb(0xCDBE96).mixed(with: rgb(0xB0A07A), h(x, z, 251)))
        }, side: rgb(0xB8A880))
        s.draw(&canvas)
        func whirl(_ x: Double, _ z: Double, _ rx: Double, _ ry: Double, _ turn: Double) {
            let (cx, cy) = s.point(x, z, 0.5)
            canvas.fill(cx - rx, cy - ry, cx + rx, cy + ry) { px, py in
                let dx = (px - cx) / rx, dy = (py - cy) / ry
                let r = (dx * dx + dy * dy).squareRoot()
                guard r <= 1 else { return nil }
                if r > 0.72 { return rgb(0xF4FAFF) }
                if r > 0.58 { return rgb(0x3A7AC8) }
                return sin(atan2(dy, dx) + turn) > 0.75 && r > 0.25 ? rgb(0x4A8AD0) : rgb(0x1E3A78)
            }
        }
        whirl(4.6, 5.0, 15, 6.6, 0.3)
        whirl(1.8, 5.6, 9, 4.2, 1.7)
        whirl(6.6, 2.6, 8, 3.8, 2.9)
        canvas.outline(rgb(0x10264A))
    }
}
