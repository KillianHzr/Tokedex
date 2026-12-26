import Foundation

extension DungeonSprites {
    private static func paldea2Pine(_ s: inout Scene, _ x: Int, _ z: Int, _ y: Int) {
        s.add(x, y, z, rgb(0x4A3626))
        for (dx, dz) in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)] where (0..<8).contains(x + dx) && (0..<8).contains(z + dz) { s.add(x + dx, y + 1, z + dz, rgb(0x2A5240)) }
        s.add(x, y + 2, z, rgb(0x2E5E46))
    }

    /// Casseroya Lake: deep blue water with a terraced central island of grey-blue cliffs capped with grass and pines,
    /// a southern islet, a white waterfall off a cliff, and a round stone lookout.
    static func casseroyaLakeLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 32
        let rows = [
            "11111144",
            "11111144",
            "11233111",
            "12344311",
            "11334311",
            "11122111",
            "21111122",
            "21111122",
        ]
        func height(_ x: Int, _ z: Int) -> Int { Int(rows[z].map(String.init)[x]) ?? 1 }
        s.ground(height, top: { x, z, _ in
            if height(x, z) == 1 { return water(x, z, 0, rgb(0x2F6FC4)).mixed(with: rgb(0x1F58A8), h(x, z, 600) * 0.5) }
            if x >= 6 && z <= 1 { return rgb(0x68B030) }
            return rgb(0x68B030).mixed(with: rgb(0x58A028), h(x, z, 601))
        }, side: rgb(0x6A7A90))
        for (x, z) in [(2, 2), (4, 3), (6, 7)] { paldea2Pine(&s, x, z, height(x, z)) }
        for y in 1...3 { for z in 0...1 { s.add(7, y, z, rgb(0x6A7A90), right: rgb(0xEAF6FF)) } }
        s.draw(&canvas)
        let tower = s.point(0.5, 6.5, 2)
        canvas.polygon([(tower.0 - 4, tower.1 - 7), (tower.0 + 4, tower.1 - 7), (tower.0 + 4, tower.1), (tower.0 - 4, tower.1)], rgb(0x9098A4), shade: false)
        canvas.polygon([(tower.0, tower.1 - 7), (tower.0 + 4, tower.1 - 7), (tower.0 + 4, tower.1), (tower.0, tower.1 + 2)], rgb(0x6E7684), shade: false)
        canvas.ellipse(tower.0, tower.1 + 0.5, 4, 2, rgb(0x6E7684), flat: true)
        canvas.ellipse(tower.0, tower.1 - 7, 4, 2, rgb(0xC8CED8), flat: true)
        canvas.ellipse(tower.0, tower.1 - 7, 2.4, 1.2, rgb(0x7A828E), flat: true)
        canvas.outline(rgb(0x0E2850))
    }

    /// The Wistful Fields: a bright meadow on two terraces between two grey cliff walls, a blue pond with lily pads in a corner,
    /// small flat-crowned indigo wisterias on dark trunks and a big green leafy tree in the middle.
    static func wistfulFieldsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        func pond(_ x: Int, _ z: Int) -> Bool { x >= 5 && z >= 1 && z <= 4 }
        s.ground({ x, z in
            if x == 0 || z == 0 { return 0 }
            return x <= 3 && z <= 3 ? 3 : 2
        }, top: { x, z, _ in
            if pond(x, z) { return water(x, z, 0, rgb(0x2F6FC4)) }
            return rgb(0x3FB030).mixed(with: rgb(0x2E9A28), h(x, z, 610))
        }, side: rgb(0x6A7280))
        for x in 0..<8 { for z in 0..<8 where x == 0 || z == 0 {
            let top = 5 + Int(h(x, z, 611) * 1.6)
            for y in 0..<top {
                let c = rgb(0x8A94A4).mixed(with: rgb(0x6A7482), h(x, z, 612) * 0.5)
                s.add(x, y, z, c, left: x == 0 ? c.mixed(with: .black, 0.38) : nil, right: z == 0 ? c.mixed(with: .black, 0.2) : nil)
            }
            if h(x, z, 613) > 0.6 { s.add(x, top, z, rgb(0x4E9A3A)) }
        } }
        for (x, z, y) in [(1, 2, 3), (3, 1, 3), (2, 3, 3), (6, 4, 2)] {
            s.add(x, y, z, rgb(0x3A2A3A))
            s.add(x, y + 1, z, rgb(0x6A6AD0))
            s.add(x + 1, y + 1, z, rgb(0x5A5AC0)); s.add(x, y + 1, z + 1, rgb(0x7A7AE0))
        }
        for y in 2...3 { s.add(3, y, 5, rgb(0x4A5A60)) }
        for dx in -1...1 { for dz in -1...1 { s.add(3 + dx, 4, 5 + dz, rgb(0x3A9A38)) } }
        for (dx, dz) in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)] { s.add(3 + dx, 5, 5 + dz, rgb(0x4CB048)) }
        s.draw(&canvas)
        for (px, pz) in [(6.0, 2.4), (7.0, 1.8)] {
            let (lx, ly) = s.point(px, pz, 2)
            canvas.ellipse(lx, ly, 2.2, 1, rgb(0x5EB878), flat: true)
        }
        canvas.outline(rgb(0x1E2A38))
    }

    /// The Adorami Park altar: a bare dry-earth yard against two low walls, a blue-grey stone terrace with a square-posted
    /// balustrade and three steps, a brown-red A-roofed pavilion with two teal curtains and three magenta figurines on the altar, two bare trees.
    static func loyaltyPlazaLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let stone = rgb(0x5E6A82), roof = rgb(0x8A3A2A), curtain = rgb(0x2F8AA8)
        s.ground({ x, z in x == 0 || z == 0 ? 4 : 1 }, top: { x, z, _ in
            if x == 0 || z == 0 { return rgb(0xA89A84) }
            return rgb(0xBFAE96).mixed(with: rgb(0xAA9A82), h(x, z, 620))
        }, side: rgb(0x8A7A64))
        for x in 1...6 { for z in 1...4 { for y in 1...3 { s.add(x, y, z, stone.mixed(with: rgb(0x6E7A92), h(x + y, z, 621) * 0.6)) } } }
        for x in [3, 4] { for z in 5...7 { for y in 1...(8 - z) { s.add(x, y, z, stone.mixed(with: .white, 0.12)) } } }
        for x in [1, 6] { s.add(x, 4, 4, stone) }
        for z in 2...3 { s.add(6, 4, z, stone) }
        for (x, z) in [(1, 4), (6, 4), (6, 2)] { s.add(x, 5, z, stone.mixed(with: .white, 0.18)) }
        for z in 1...2 {
            for y in 4...5 { for x in [1, 6] { s.add(x, y, z, roof) } }
            for x in [2, 5] { s.add(x, 6, z, roof) }
            for x in [3, 4] { s.add(x, 7, z, roof.mixed(with: rgb(0xB84A30), 0.5)) }
            for x in 2...5 { for y in 4...5 { s.add(x, y, z, rgb(0x2A1A1E)) } }
            for x in 3...4 { s.add(x, 6, z, rgb(0x2A1A1E)) }
        }
        for y in 4...5 { for x in [2, 5] { s.add(x, y, 2, curtain, left: curtain.mixed(with: .black, 0.1)) } }
        s.add(3, 6, 2, curtain); s.add(4, 6, 2, curtain)
        s.box(3...4, 4...4, 3...3, stone.mixed(with: .white, 0.14))
        for (tx, tz, hgt) in [(1, 7, 2), (7, 7, 2)] {
            for y in 1...hgt { s.add(tx, y, tz, rgb(0x5A4636)) }
            s.add(tx, hgt + 1, tz, rgb(0x6A5642)); s.add(tx - 1, hgt + 1, tz, rgb(0x6A5642)); s.add(tx, hgt + 2, tz - 1, rgb(0x6A5642))
        }
        s.draw(&canvas)
        for (k, c) in [rgb(0xD83A8A), rgb(0x2A2430), rgb(0xD83A8A)].enumerated() {
            let (fx, fy) = s.point(3.0 + Double(k), 3.5, 5)
            canvas.ellipse(fx, fy - 1, 1.2, 2, c, gloss: 0.1)
            canvas.ball(fx, fy - 3.2, 1.1, c, gloss: 0.1)
        }
        canvas.outline(rgb(0x2A2230))
    }

    /// The Dreaded Den: a peaceful mass of smooth grey-beige rock on two walls, a small ragged black cave mouth in one,
    /// a white waterfall down the other, fresh green bushes at the foot, pale moss ground and a dark pool at the edge.
    static func dreadedDenLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        func pool(_ x: Int, _ z: Int) -> Bool { x >= 6 && z >= 2 && z <= 5 }
        s.ground({ x, z in
            if x == 0 || z == 0 { return 0 }
            return pool(x, z) ? 1 : 2
        }, top: { x, z, _ in
            if pool(x, z) { return rgb(0x3A5A6A).mixed(with: rgb(0x4A6E80), h(x, z, 630)) }
            return h(x, z, 631) > 0.55 ? rgb(0x6E8A50) : rgb(0xB8BEB8).mixed(with: rgb(0xA4AEA6), h(x, z, 632))
        }, side: rgb(0x8A8478))
        let rock = rgb(0xA89C90), cave = rgb(0x1A1618)
        for x in 0..<8 { for z in 0..<8 where x == 0 || z == 0 {
            let top = 6 + Int(h(x, z, 633) * 2.2) + (x + z < 4 ? 1 : 0)
            for y in 0..<top {
                let isCave = z == 0 && (3...4).contains(x) && (2...3).contains(y) || z == 0 && x == 3 && y == 4 || z == 0 && x == 5 && y == 2
                let c = isCave ? cave : rock.mixed(with: rgb(0x988C80), h(x + y, z, 634))
                s.add(x, y, z, c, left: isCave ? cave : x == 0 ? c.mixed(with: .black, 0.38) : nil, right: isCave ? cave : z == 0 ? c.mixed(with: .black, 0.2) : nil)
            }
        } }
        for z in 2...3 { for y in 1...5 { s.add(0, y, z, rock, right: rgb(0xE8F4FF)) } }
        for (x, z, hgt) in [(1, 5, 2), (2, 6, 2), (1, 7, 1), (6, 1, 2), (7, 1, 1)] {
            for y in 2..<(2 + hgt) { s.add(x, y, z, y == 2 ? rgb(0x3E8E3A) : rgb(0x4E9A3E)) }
            if hgt == 2 { s.add(x + 1, 2, z, rgb(0x3AA89A)); s.add(x, 2, z - 1, rgb(0x4E9A3E)) }
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x2A2622))
    }
}
