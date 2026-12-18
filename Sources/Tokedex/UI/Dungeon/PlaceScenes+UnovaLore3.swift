import Foundation

extension DungeonSprites {
    private static func loreFir3(_ s: inout Scene, _ x: Int, _ z: Int, _ ground: Int, wide: Bool = true, tall: Int = 4, leaf: C = rgb(0x2C8A6E)) {
        s.add(x, ground, z, rgb(0x5A3E2A))
        if wide {
            for (dx, dz) in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)] where (0..<8).contains(x + dx) && (0..<8).contains(z + dz) {
                s.add(x + dx, ground + 1, z + dz, leaf.mixed(with: .black, 0.1))
            }
        } else {
            s.add(x, ground + 1, z, leaf.mixed(with: .black, 0.1))
        }
        if tall > 3 { s.add(x, ground + 2, z, leaf) }
        s.add(x, ground + tall - 1, z, leaf.mixed(with: .white, 0.12))
    }

    /// Moor of Icirrus: a mint marsh cut by two big dark-blue ponds with pale shallows, floating logs and a Stunfisk in the mud, spruces closing in.
    static func moorOfIcirrusLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let deep: Set<[Int]> = [[1, 3], [2, 3], [1, 4], [2, 4], [1, 5], [2, 5], [1, 6], [2, 6], [4, 1], [5, 1], [6, 1], [4, 2], [5, 2], [6, 2], [6, 3]]
        func isDeep(_ x: Int, _ z: Int) -> Bool { deep.contains([x, z]) }
        func isShallow(_ x: Int, _ z: Int) -> Bool {
            guard !isDeep(x, z) else { return false }
            for dx in -1...1 { for dz in -1...1 where isDeep(x + dx, z + dz) { return true } }
            return false
        }
        s.ground({ _, _ in 2 }, top: { x, z, _ in
            if isDeep(x, z) { return rgb(0x24528C).mixed(with: rgb(0x2E6498), h(x, z, 3900)) }
            if isShallow(x, z) { return rgb(0x8CC8F0).mixed(with: rgb(0xA8DAF6), h(x, z, 3901)) }
            return rgb(0x7FD6A8).mixed(with: rgb(0x6CC498), h(x, z, 3902))
        }, side: rgb(0x6A8A5A))
        for (x, z) in [(5, 5), (6, 6), (5, 7), (7, 6)] { s.add(x, 2, z, rgb(0x3E9E78), left: rgb(0x2E8A68), right: rgb(0x226A50)) }
        for (x, z) in [(0, 0), (1, 0), (0, 1), (2, 0), (3, 0), (0, 2)] { loreFir3(&s, x, z, 2, wide: (x, z) == (0, 0), tall: (x + z) % 2 == 0 ? 4 : 3) }
        for (x, z) in [(7, 0), (7, 1), (0, 7)] { loreFir3(&s, x, z, 2, wide: false, tall: 3) }
        s.draw(&canvas)
        for (x, z) in [(1.2, 3.4), (3.4, 5.6), (5.2, 2.5)] {
            let p = s.point(x, z, 2), q = s.point(x + 1.6, z, 2)
            canvas.line(p.0, p.1, q.0, q.1, width: 2.4, rgb(0x7A4C2C))
            canvas.line(p.0, p.1 - 0.8, q.0, q.1 - 0.8, width: 1, rgb(0xA87848))
        }
        let (fx, fy) = s.point(3.5, 4.5, 2)
        canvas.ellipse(fx, fy, 2.6, 1.4, rgb(0xB89A6A), gloss: 0)
        canvas.set(Int(fx) + 1, Int(fy) - 1, rgb(0xF0D048))
        for (x, z) in [(5, 5), (4, 6), (6, 6), (1, 1), (4, 4)] {
            let (px, py) = s.point(Double(x) + 0.5, Double(z) + 0.5, 2)
            canvas.set(Int(px), Int(py), rgb(0xFFFFFF))
        }
        canvas.outline(rgb(0x14384A))
    }

    /// Pinwheel Forest: a dark spruce wood on a mint floor, a grey asphalt road across it, a hollow mossy log, a pale pond and a big training rock ringed with small ones among white flowers.
    static func pinwheelForestLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        func road(_ x: Int, _ z: Int) -> Bool { z == 3 || z == 4 }
        func pond(_ x: Int, _ z: Int) -> Bool { (5...6).contains(x) && (6...7).contains(z) }
        s.ground({ x, z in pond(x, z) ? 1 : 2 }, top: { x, z, _ in
            if pond(x, z) { return rgb(0x6FB8F0).mixed(with: rgb(0x8CCCF8), h(x, z, 3910)) }
            if road(x, z) { return rgb(0x8A8A94).mixed(with: rgb(0x7C7C86), h(x, z, 3911)) }
            return rgb(0x5FC094).mixed(with: rgb(0x4EAE86), h(x, z, 3912))
        }, side: rgb(0x4A6A4A))
        let leaf = rgb(0x24806A), dark = rgb(0x1F6A60)
        for x in 0..<8 { loreFir3(&s, x, 0, 2, wide: false, leaf: x % 2 == 0 ? dark : leaf) }
        for x in stride(from: 1, to: 8, by: 2) { loreFir3(&s, x, 1, 2, wide: false, tall: 3, leaf: dark) }
        for (x, z) in [(0, 6), (7, 5), (0, 2)] { loreFir3(&s, x, z, 2, wide: false, tall: 3, leaf: leaf) }
        let rock = rgb(0xB26E48)
        for (x, z) in [(3, 5), (4, 5), (3, 6), (4, 6)] { s.add(x, 2, z, rock) }
        s.add(3, 3, 5, rock.mixed(with: .white, 0.1)); s.add(4, 3, 6, rock.mixed(with: .white, 0.1)); s.add(4, 3, 5, rock.mixed(with: .white, 0.1))
        for (x, z) in [(2, 5), (5, 5), (2, 6), (4, 7), (5, 4)] { s.add(x, 2, z, rock.mixed(with: .black, 0.12)) }
        s.draw(&canvas)
        for (x, z) in [(6, 5), (7, 6), (1, 2), (0, 5), (2, 3), (7, 4)] {
            let (px, py) = s.point(Double(x) + 0.5, Double(z) + 0.5, 2)
            canvas.set(Int(px), Int(py), rgb(0xFFFFFF))
        }
        let (lx0, ly0) = s.point(0.6, 7.4, 2), (lx1, ly1) = s.point(3.4, 7.4, 2)
        canvas.line(lx0, ly0 - 1.5, lx1, ly1 - 1.5, width: 4.2, rgb(0x4B6B3A))
        canvas.line(lx0, ly0 - 2.6, lx1, ly1 - 2.6, width: 1.2, rgb(0x6E9448))
        canvas.ellipse(lx1, ly1 - 1.5, 1.5, 2.2, rgb(0x1E2A14), gloss: 0, flat: true)
        for k in 0..<4 {
            let p = s.point(Double(k) * 2 + 0.2, 2.9, 2), q = s.point(Double(k) * 2 + 1.2, 2.9, 2)
            canvas.line(p.0, p.1 - 1, q.0, q.1 - 1, width: 1, rgb(0xF0F0F4))
        }
        canvas.outline(rgb(0x12302C))
    }

    /// Abundant Shrine: a terraced plateau of ploughed brown fields and two small ponds, a dark-roofed wooden shrine on stone steps with red rails at its heart, a red kiosk to the north, ochre cliffs and spruces around.
    static func abundantShrineLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        func level(_ x: Int, _ z: Int) -> Int { x + z <= 3 ? 3 : x + z <= 8 ? 2 : 1 }
        func field(_ x: Int, _ z: Int) -> Bool { [[0, 0], [1, 0], [0, 1], [1, 1], [0, 2], [1, 2], [0, 3], [1, 3], [0, 4], [1, 4], [0, 5], [1, 5], [5, 4], [6, 4], [5, 5], [6, 5], [5, 6], [6, 6]].contains([x, z]) }
        func pond(_ x: Int, _ z: Int) -> Bool { [[7, 3], [7, 4], [2, 7], [3, 7]].contains([x, z]) }
        let steps: Set<[Int]> = [[3, 5], [4, 5], [3, 6], [4, 6]]
        let cliff = rgb(0xC8963C)
        for x in 0..<8 { for z in 0..<8 {
            let top: C
            if pond(x, z) { top = rgb(0x6FB8F0).mixed(with: rgb(0x8CCCF8), h(x, z, 3920)) }
            else if field(x, z) { top = (x + z) % 2 == 0 ? rgb(0x93663E) : rgb(0x7A522F) }
            else if steps.contains([x, z]) { top = rgb(0xCFC4B0) }
            else { top = rgb(0x7FD6A8).mixed(with: rgb(0x6CC498), h(x, z, 3921)) }
            for y in 0..<level(x, z) {
                if y == level(x, z) - 1 { s.add(x, y, z, top, left: cliff.mixed(with: .black, 0.15), right: cliff.mixed(with: .black, 0.35)) }
                else { s.add(x, y, z, cliff.mixed(with: .black, h(x, z, 3922) * 0.1)) }
            }
        } }
        let wood = rgb(0xB88A54), roof = rgb(0x4E3430), red = rgb(0xB0452E)
        for (x, z) in [(3, 3), (4, 3), (3, 4), (4, 4)] { for y in 2...3 { s.add(x, y, z, wood, left: z == 4 && x == 4 && y == 2 ? rgb(0x3A2418) : nil) } }
        for x in 2...5 { for z in 3...4 { s.add(x, 4, z, roof) } }
        for (x, z) in [(3, 3), (4, 3), (3, 4), (4, 4)] { s.add(x, 5, z, roof.mixed(with: .white, 0.08)) }
        for (x, z) in [(5, 0), (6, 0), (5, 1), (6, 1)] { s.add(x, 2, z, rgb(0xC8B48A)); s.add(x, 3, z, red) }
        s.add(5, 4, 0, red.mixed(with: .white, 0.12)); s.add(6, 4, 0, red.mixed(with: .white, 0.12))
        for (x, z) in [(3, 0), (7, 3), (7, 7)] { loreFir3(&s, x, z, level(x, z), wide: false, tall: 3) }
        s.draw(&canvas)
        for (a, b) in [((2.9, 5.0), (2.9, 7.0)), ((5.1, 5.0), (5.1, 7.0))] {
            let p = s.point(a.0, a.1, 2), q = s.point(b.0, b.1, 1)
            canvas.line(p.0, p.1 - 1, q.0, q.1 - 1, width: 1, red)
        }
        canvas.outline(rgb(0x3A2410))
    }

    private static func loreModule3(_ canvas: inout EggCanvas, _ s: Scene, _ x: Double, _ z: Double, _ y: Double, _ c: C) {
        let a = s.point(x, z, y + 0.9), b = s.point(x + 0.5, z, y + 0.9), d = s.point(x + 0.5, z + 0.5, y + 0.9), e = s.point(x, z + 0.5, y + 0.9)
        let lo = s.point(x, z + 0.5, y), lo2 = s.point(x + 0.5, z + 0.5, y), lo3 = s.point(x + 0.5, z, y)
        canvas.polygon([e, d, lo2, lo], c.mixed(with: .black, 0.2), shade: false)
        canvas.polygon([d, b, lo3, lo2], c.mixed(with: .black, 0.38), shade: false)
        canvas.polygon([a, b, d, e], c.mixed(with: .white, 0.1), shade: false)
    }

    /// Laboratory P2: a low light-timber lab under a big verdigris tin roof on a sand-and-lawn islet, blue glass door, spruces, a sand path with a small wooden bridge, a brown cliff spit into the sea and the four Genesect modules lined up in front of the door.
    static func p2LaboratoryLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        func island(_ x: Int, _ z: Int) -> Bool { (x >= 1 && x <= 7 && z >= 0 && z <= 6) || (x <= 1 && z == 7) }
        s.ground({ x, z in island(x, z) ? 2 : 1 }, top: { x, z, _ in
            if !island(x, z) { return water(x, z, 0, rgb(0x2A7FD0)) }
            if x <= 1 && z >= 5 { return rgb(0xC07A44) }
            if x == 6 && (4...5).contains(z) { return rgb(0x9A6A3A) }
            if z >= 3 && x <= 6 { return rgb(0xF0DCA8).mixed(with: rgb(0xE4CE94), h(x, z, 3930)) }
            return rgb(0x8ED8B0).mixed(with: rgb(0x7CC89E), h(x, z, 3931))
        }, side: rgb(0xB06A38))
        let wall = rgb(0xC8B48A), roof = rgb(0x2E7A5A)
        for x in 2...5 { for z in 0...2 { for y in 2...3 { s.add(x, y, z, wall, left: z == 2 && x == 3 ? rgb(0x3A8AD0) : z == 2 && y == 3 && x == 5 ? rgb(0x9CD0EC) : nil) } } }
        for x in 1...6 { for z in 0...2 { s.add(x, 4, z, roof, left: roof.mixed(with: .black, 0.15)) } }
        for x in 2...5 { s.add(x, 5, 1, roof.mixed(with: .white, 0.12)) }
        for (x, z) in [(7, 1), (7, 3)] { loreFir3(&s, x, z, 2, wide: false, tall: 3) }
        s.draw(&canvas)
        let colors = [rgb(0xF0D028), rgb(0xE04030), rgb(0x3A7AE0), rgb(0xDCEEFF)]
        for (i, c) in colors.enumerated() { loreModule3(&canvas, s, 1.9 + Double(i) * 0.8, 3.4, 2, c) }
        canvas.outline(rgb(0x142A3E))
    }
}
