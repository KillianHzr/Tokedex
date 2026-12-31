import Foundation

extension DungeonSprites {
    /// Union Cave, basement 1 in section: grey-blue rock floor, beige ledges stepping along brown-grey walls, a big blue T of water opening toward the sea, a few dark tufts, a Lapras swimming in it.
    static func unionCaveLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let wall = rgb(0x70685F), floor = rgb(0x566C7E), ledge = rgb(0xB4A992), sea = rgb(0x2F78C8)
        let pool = { (x: Int, z: Int) in ((1...7).contains(x) && (1...2).contains(z)) || ((4...5).contains(x) && z >= 1) }
        let ledgeHeight = { (x: Int, z: Int) -> Int in
            if (1...3).contains(x), z >= 4 { return z >= 5 && x <= 2 ? 4 : 3 }
            if x >= 6, z >= 4 { return x == 7 && z >= 5 ? 4 : 3 }
            return 0
        }
        for x in 0..<8 { for z in 0..<8 {
            if x == 0 || z == 0 {
                for y in 0..<(4 + Int(h(x, z, 600) * 2)) { s.add(x, y, z, wall.mixed(with: rgb(0x5A544C), h(x + y, z, 601) * 0.7)) }
            } else if pool(x, z) {
                s.add(x, 0, z, water(x, z, 0, sea))
            } else if ledgeHeight(x, z) > 0 {
                for y in 0..<ledgeHeight(x, z) { s.add(x, y, z, y >= 2 ? ledge.mixed(with: rgb(0x8E846E), h(x + y, z, 602) * 0.5) : wall.mixed(with: rgb(0x5A544C), h(x, z, 603))) }
            } else {
                for y in 0...1 { s.add(x, y, z, floor.mixed(with: rgb(0x445A6C), h(x + y, z, 604) * 0.8)) }
            }
        } }
        for (x, z) in [(3, 3), (6, 3), (5, 6)] { s.add(x, 2, z, rgb(0x1E4A4A)) }
        s.draw(&canvas)
        let (lx, ly) = s.point(3.2, 1.9, 1.4)
        canvas.ellipse(lx, ly - 1.5, 5.5, 2.6, rgb(0x4A86D0), gloss: 0.3)
        canvas.ball(lx + 4.5, ly - 6, 1.7, rgb(0x4A86D0), gloss: 0.3)
        canvas.line(lx + 3.5, ly - 3.5, lx + 4.5, ly - 6, width: 2.2, rgb(0x4A86D0))
        canvas.ball(lx + 5.6, ly - 7.6, 2.1, rgb(0x5A94DA), gloss: 0.3)
        canvas.ellipse(lx - 0.5, ly - 4.2, 3.3, 2, angle: 0.2, rgb(0x8C96A4), gloss: 0.3)
        canvas.ellipse(lx + 1.5, ly - 0.2, 2.8, 1, rgb(0xE8E4D0), flat: true)
        canvas.set(Int(lx + 6.8), Int(ly - 8), rgb(0x1A1A2A))
        canvas.outline(rgb(0x141C26))
    }

    /// Mt. Mortar in section: stepped brown-grey terraces, a big central waterfall with pale foam falling from a high basin to a low one, wooden ladders, black arches in the back walls.
    static func mtMortarLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let rock = rgb(0x8A7A66), dark = rgb(0x5E5042), sea = rgb(0x3E8ED8)
        let strata = { (x: Int, y: Int, z: Int) in (y % 2 == 0 ? rock : rock.mixed(with: dark, 0.35)).mixed(with: dark, h(x + y, z, 610) * 0.3) }
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0..<9 {
                    let arch = (z <= 1 && x == 6 && (6...7).contains(y) && z == 1) || (x <= 1 && z == 6 && (3...4).contains(y) && x == 1)
                    s.add(x, y, z, strata(x, y, z), left: arch ? rgb(0x120E0A) : nil, right: arch ? rgb(0x120E0A) : nil)
                }
            } else if z <= 3 {
                let basin = (4...5).contains(x) && z >= 2
                for y in 0..<(basin ? 5 : 6) {
                    let fall = basin && z == 3 && y >= 1
                    s.add(x, y, z, strata(x, y, z), left: fall ? rgb(0x7CC8F4).mixed(with: .white, y % 2 == 0 ? 0.45 : 0.1) : nil)
                }
                if basin { s.add(x, 5, z, water(x, z, 0, sea), glow: true) }
            } else if (4...5).contains(x) {
                for y in 0...1 { s.add(x, y, z, strata(x, y, z)) }
                if z <= 5 { s.add(x, 0, z, water(x, z, 0.5, sea)) ; s.map[x + 64 * (0 + 64 * 1) + 100_000] = nil }
            } else {
                for y in 0..<3 { s.add(x, y, z, strata(x, y, z)) }
            }
        } }
        s.draw(&canvas)
        let wood = rgb(0x9A5E2E), rail = { (x: Double, z: Double, y: Double) in s.point(x, z, y) }
        for off in [0.0, 0.7] {
            let a = rail(4 + 0, 6.2 + off, 0.2), b = rail(4 + 0, 6.2 + off, 2.8)
            canvas.line(a.0, a.1, b.0, b.1, width: 0.9, wood)
        }
        for k in 0..<4 {
            let y = 0.5 + Double(k) * 0.7, a = rail(4, 6.2, y), b = rail(4, 6.9, y)
            canvas.line(a.0, a.1, b.0, b.1, width: 0.8, rgb(0xC48A50))
        }
        for off in [0.0, 0.7] {
            let a = rail(2.2 + off, 4, 3.2), b = rail(2.2 + off, 4, 5.8)
            canvas.line(a.0, a.1, b.0, b.1, width: 0.9, wood)
        }
        for k in 0..<4 {
            let y = 3.5 + Double(k) * 0.7, a = rail(2.2, 4, y), b = rail(2.9, 4, y)
            canvas.line(a.0, a.1, b.0, b.1, width: 0.8, rgb(0xC48A50))
        }
        let (fx, fy) = s.point(4.5, 4.6, 0.8)
        canvas.ellipse(fx, fy, 5, 1.6, rgb(0xEAF6FF), flat: true)
        canvas.outline(rgb(0x1E1812))
    }

    /// Mt. Silver: a mountain of ochre-brown strata in steps, a black cave mouth on a ledge, the orange roof of a Pokemon Center at its foot, bright tall grass and a little pond, snow on the summit only.
    static func mtSilverLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 44
        let strata = [rgb(0xB88A5C), rgb(0xA07848)], sand = rgb(0xE2CA9A), grass = rgb(0x34B04C)
        let tier = { (x: Int, z: Int) -> Int in
            switch x + z { case 0...1: return 8; case 2...3: return 6; case 4...5: return 4; case 6...7: return 2; default: return 1 }
        }
        for x in 0..<8 { for z in 0..<8 {
            let hgt = tier(x, z)
            let pond = x >= 6 && z >= 6
            for y in 0..<hgt {
                let c = strata[y % 2].mixed(with: rgb(0x7A5A38), h(x + y, z, 620) * 0.35)
                let cave = (x, z) == (1, 2) && y >= 4
                let top = y == hgt - 1
                let color: C = top ? (hgt >= 8 ? rgb(0xF4F8FF) : pond ? water(x, z, 0, rgb(0x3A8ED8)) : hgt == 1 ? sand.mixed(with: rgb(0xCDB27E), h(x, z, 621)) : strata[0].mixed(with: rgb(0xD0A878), 0.35)) : c
                s.add(x, y, z, color, left: cave ? rgb(0x100C0A) : nil)
            }
        } }
        for (x, z) in [(3, 5), (4, 5), (3, 6), (4, 4), (5, 4), (5, 6), (4, 7), (2, 7)] { s.add(x, 1, z, grass) }
        for x in 6...7 { for z in 2...4 { for y in 1...2 { s.add(x, y, z, rgb(0xE8E4DC), left: z == 4 && y == 1 && x == 6 ? rgb(0x4A8EC8) : nil) } } }
        s.box(6...7, 3...3, 2...4, rgb(0xF08028))
        s.draw(&canvas)
        let (cx, cy) = s.point(7, 4.9, 2.2)
        canvas.ball(cx, cy, 1.2, rgb(0xE8E4DC), gloss: 0.2)
        for (x, z) in [(7.0, 5.0), (5.0, 7.0)] {
            let (px, py) = s.point(x, z, 1)
            canvas.line(px, py, px, py - 5, width: 1.6, rgb(0x6A4A28))
            canvas.ball(px, py - 7, 4, rgb(0x3E8E3E), gloss: 0.3)
        }
        canvas.outline(rgb(0x2A1C10))
    }

    /// Dragon's Den: a dark blue-grey cave round a deep lake with white-capped waves, a wooden pier to an islet with a shrine of red pillars and a curved dark green roof, a little Dratini rising from the water.
    static func dragonsDenLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let rock = rgb(0x424C62), deep = rgb(0x1C4E8C), wood = rgb(0xB48A5A), red = rgb(0xC83030), roof = rgb(0x24523A)
        for x in 0..<8 { for z in 0..<8 {
            if x <= 1 || z <= 1 {
                for y in 0..<(5 + Int(h(x, z, 630) * 3)) { s.add(x, y, z, rock.mixed(with: rgb(0x2E3648), h(x + y, z, 631) * 0.8)) }
            } else if (2...4).contains(x), (2...4).contains(z) {
                s.add(x, 0, z, rgb(0x2E3648)); s.add(x, 1, z, rgb(0x8C8A82))
            } else if (x == 3 && z >= 5) {
                s.add(x, 0, z, rgb(0x2E3648)); s.add(x, 1, z, wood)
            } else {
                s.add(x, 0, z, water(x, z, 0, deep))
            }
        } }
        for (x, z) in [(2, 2), (4, 2), (2, 4), (4, 4)] { for y in 2...3 { s.add(x, y, z, red) } }
        s.box(2...4, 4...4, 2...4, roof)
        for (x, z) in [(1, 1), (5, 1), (1, 5), (5, 5)] where x + z > 2 { s.add(x, 4, z, roof.mixed(with: .white, 0.1)) }
        s.box(2...4, 4...4, 1...1, roof); s.box(2...4, 4...4, 5...5, roof); s.box(1...1, 4...4, 2...4, roof); s.box(5...5, 4...4, 2...4, roof)
        s.box(3...3, 5...5, 3...3, roof.mixed(with: .white, 0.1))
        s.draw(&canvas)
        for (cx, cy) in [(14.0, 52.0), (44.0, 56.0), (50.0, 44.0), (22.0, 59.0)] {
            canvas.path([(cx - 3, cy), (cx - 1, cy - 1.2), (cx + 1, cy - 1.2), (cx + 3, cy)], width: 1, rgb(0xE8F4FF))
        }
        let (bx, by) = s.point(6.4, 4.4, 0.5)
        var head = (bx, by)
        for k in 0..<4 {
            let u = Double(k) / 3, x = bx - u, y = by - 1 - u * 8
            canvas.ball(x, y, 2.2 - u * 0.3, rgb(0x5E8FE6), gloss: 0.5)
            head = (x, y)
        }
        canvas.ball(head.0 + 1.5, head.1 + 0.5, 1.2, rgb(0xF2F4FA), gloss: 0.3)
        canvas.set(Int(head.0 + 0.5), Int(head.1 - 0.5), rgb(0x1A1A2A))
        canvas.ellipse(bx, by + 0.5, 4, 1.2, rgb(0xB8DCF4), flat: true)
        canvas.outline(rgb(0x0E1420))
    }

    /// Slowpoke Well in the anime: orange rock in terraces, a small well in the middle under a square pyramid roof of blue-green tiles on four grey posts, a pink Slowpoke with a cream belly lying at its edge.
    static func slowpokeWellLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 42
        let orange = rgb(0xD89048), brown = rgb(0xA8622C), post = rgb(0xA4AAB2), tiles = rgb(0x3A9A8A)
        let level = { (x: Int, z: Int) -> Int in
            let d = max(abs(Double(x) - 3.5), abs(Double(z) - 3.5))
            return d <= 1.5 ? 3 : d <= 2.5 ? 2 : 1
        }
        s.ground(level, top: { x, z, _ in orange.mixed(with: rgb(0xC27A38), h(x, z, 640)) }, side: brown)
        s.box(4...4, 3...3, 4...4, rgb(0x9AA0A8))
        for (x, z) in [(3, 3), (5, 3), (3, 5), (5, 5)] { for y in 3...6 { s.add(x, y, z, post) } }
        s.box(2...6, 7...7, 2...6, tiles)
        s.box(3...5, 8...8, 3...5, tiles.mixed(with: .white, 0.06))
        s.box(4...4, 9...9, 4...4, tiles.mixed(with: .white, 0.12))
        s.draw(&canvas)
        let (px, py) = s.point(6.3, 5.6, 2)
        canvas.ellipse(px, py - 3, 5, 3, rgb(0xF29AB8), gloss: 0.4)
        canvas.ellipse(px + 1, py - 1.2, 3, 1.6, rgb(0xF8E4C8), flat: true)
        canvas.ball(px - 4.5, py - 4.5, 2.6, rgb(0xF29AB8), gloss: 0.4)
        canvas.ball(px - 6, py - 3.6, 1.5, rgb(0xF8E4C8), gloss: 0.3)
        canvas.line(px + 4, py - 2.5, px + 8, py - 0.5, width: 2, rgb(0xF29AB8))
        canvas.ball(px + 8.5, py - 0.3, 1.2, rgb(0xF8E4C8), gloss: 0.3)
        canvas.set(Int(px - 5), Int(py - 5.6), rgb(0x1A1A2A))
        canvas.outline(rgb(0x3A2010))
    }
}
