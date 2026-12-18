import Foundation

extension DungeonSprites {
    /// Mt. Moon as in FireRed: a rounded sand-beige hill dotted with green tufts on a grass plain, a black cave mouth in
    /// its front cliff and a small blue-grey Moon Stone at the foot of a boulder.
    static func mtMoonLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        let mound = { (x: Int, z: Int) -> Bool in (1...6).contains(x) && (1...6).contains(z) && !((x == 1 || x == 6) && (z == 1 || z == 6)) }
        s.ground({ x, z in mound(x, z) ? 3 : 1 }, top: { x, z, y in
            y == 0 ? rgb(0x7CBE56).mixed(with: rgb(0x62A44A), h(x, z, 500)) : rgb(0xD2BC86).mixed(with: rgb(0xB89E68), h(x, z, 502) * 0.7)
        }, side: rgb(0x9A8458))
        s.draw(&canvas)
        let rock = rgb(0xD6C08A)
        for (x, z, r) in [(2.6, 2.4, 6.6), (4.6, 3.0, 5.6), (3.0, 4.6, 5.2), (5.0, 5.0, 4.2), (1.8, 5.6, 3.6)] {
            let (bx, by) = s.point(x, z, 3 + r * 0.22)
            canvas.ball(bx, by, r, rock.mixed(with: rgb(0xB89E68), h(Int(x * 10), Int(z * 10), 503) * 0.5), gloss: 0.1)
        }
        let wall = { (x: Double, y: Double) in s.point(x, 7, y) }
        var mouth = [wall(2.2, 1)]
        for i in 0...12 {
            let a = Double.pi * Double(i) / 12
            mouth.append(wall(3.5 - 1.3 * cos(a), 1 + 2.0 * sin(a)))
        }
        mouth.append(wall(4.8, 1))
        canvas.polygon(mouth, rgb(0x20202E), shade: false)
        for (x, z) in [(1.4, 6.9), (6.6, 6.9), (3.0, 7.4), (7.2, 3.4)] {
            let (tx, ty) = s.point(x, z, 1)
            canvas.ellipse(tx, ty, 2.2, 1.2, rgb(0x6FAF4A), flat: true)
            canvas.set(Int(tx), Int(ty) - 1, rgb(0x8CCB60))
        }
        for (dx, dy) in [(-5.0, 2.0), (3.0, -4.0), (7.0, 5.0), (-2.0, 8.0), (-8.0, 7.0), (9.0, 8.0)] {
            let (tx, ty) = s.point(3.5, 3.5, 3)
            canvas.ellipse(tx + dx, ty + dy, 1.8, 1.1, rgb(0x6FAF4A), flat: true)
            canvas.set(Int(tx + dx), Int(ty + dy) - 1, rgb(0x8CCB60))
        }
        let (gx, gy) = s.point(6.5, 7.6, 1)
        canvas.ball(gx - 2.6, gy - 1.6, 2.4, rgb(0xB8A070), gloss: 0.1)
        canvas.polygon([(gx + 0.4, gy - 3.4), (gx + 2.4, gy - 1), (gx + 1.8, gy + 1.2), (gx - 0.8, gy + 1.2), (gx - 1.4, gy - 1)], rgb(0x8FA8D0), shade: false)
        canvas.polygon([(gx + 0.2, gy - 2.4), (gx + 1.2, gy - 1), (gx - 0.2, gy - 0.2)], rgb(0xD8E4FF), shade: false)
        canvas.outline(rgb(0x3A3020))
    }

    /// Cerulean Cave: a purple-grey cave cut open, a big cluster of glowing turquoise crystals on the rear ledge, a dark
    /// blue pool at the ledge's foot and a wooden ladder up the back wall.
    static func ceruleanCaveLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let rock = rgb(0x5E5680)
        let pool = { (x: Int, z: Int) in (4...6).contains(x) && (4...6).contains(z) }
        for x in 0..<8 { for z in 0..<8 {
            if x == 0 || z == 0 {
                for y in 0..<8 { s.add(x, y, z, rock.mixed(with: rgb(0x40395E), h(x + y, z, 510) * 0.7)) }
            } else if pool(x, z) {
                for y in 0...1 { s.add(x, y, z, y == 1 ? water(x, z, 0, rgb(0x2A4C98)) : rgb(0x3E3A5C)) }
            } else {
                let ledge = z <= 3
                for y in 0..<(ledge ? 3 : 2) {
                    s.add(x, y, z, y == (ledge ? 2 : 1) ? rgb(0x8E86A8).mixed(with: rgb(0x7C7498), h(x, z, 511)) : rgb(0x5A5278))
                }
            }
        } }
        let core = rgb(0xC8FFFF), body = rgb(0x58E0E0), edge = rgb(0x2FB4C4)
        for (x, z, top) in [(3, 2, 8), (2, 2, 6), (4, 2, 6), (3, 1, 6), (3, 3, 5), (2, 3, 4), (4, 3, 4), (5, 2, 4), (1, 2, 4), (2, 1, 5)] {
            for y in 3..<top { s.add(x, y, z, y >= top - 2 ? (x == 3 && z == 2 ? core : body) : edge, glow: true) }
        }
        for (x, z) in [(6, 3), (1, 5), (7, 3)] { s.add(x, 3, z, body, glow: true) }
        s.draw(&canvas)
        for (x, z, top, lean) in [(3.0, 2.0, 8, 0.0), (2.0, 2.0, 6, -1.0), (4.0, 2.0, 6, 1.0), (3.0, 1.0, 6, 0.0), (2.0, 1.0, 5, -1.0)] {
            let (px, py) = s.point(x + 0.5, z + 0.5, Double(top))
            canvas.polygon([(px - 2.6, py), (px + 2.6, py), (px + lean * 1.5, py - 5)], rgb(0xA8FAFA), shade: false)
        }
        let wallZ = { (x: Double, y: Double) in s.point(x, 1, y) }
        let rails = [5.6, 6.8]
        for x in rails { canvas.line(wallZ(x, 3).0, wallZ(x, 3).1, wallZ(x, 7.2).0, wallZ(x, 7.2).1, width: 1, rgb(0xB0824A)) }
        for y in stride(from: 3.6, through: 7.0, by: 0.9) {
            canvas.line(wallZ(rails[0], y).0, wallZ(rails[0], y).1, wallZ(rails[1], y).0, wallZ(rails[1], y).1, width: 0.9, rgb(0xD8AA6A))
        }
        for (i, (x, z)) in [(2.0, 3.6), (5.0, 3.2), (6.4, 2.0), (3.0, 5.4), (6.2, 7.2)].enumerated() {
            let (px, py) = s.point(x, z, i < 4 ? 3 : 2)
            canvas.set(Int(px), Int(py), rgb(0xE8FFFF))
        }
        canvas.outline(rgb(0x1E1A34))
    }

    /// Seafoam Islands: a pale blue ice cave cut open, white-blue ice platforms split by deep blue channels that wind
    /// between them, icicles hanging from the walls, ice spikes on the floor and a red ladder.
    static func seafoamIslandsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let channel = { (x: Int, z: Int) -> Bool in
            ((1...4).contains(x) && (2...3).contains(z)) || ((3...4).contains(x) && (4...5).contains(z)) || ((3...6).contains(x) && (5...6).contains(z))
        }
        let ice = rgb(0x8FCCD8)
        for x in 0..<8 { for z in 0..<8 {
            if x == 0 || z == 0 {
                for y in 0..<8 { s.add(x, y, z, ice.mixed(with: rgb(0x5EA6BC), h(x + y, z, 520) * 0.8)) }
            } else if channel(x, z) {
                s.add(x, 0, z, rgb(0x1E4A9A)); s.add(x, 1, z, rgb(0x1E4A9A)); s.add(x, 2, z, water(x, z, 0, rgb(0x2C6CD0)))
            } else {
                s.add(x, 0, z, rgb(0xA8D8E4)); s.add(x, 1, z, rgb(0xC4E6F0))
                s.add(x, 2, z, rgb(0xE6F4FA).mixed(with: rgb(0xCDE6F2), h(x, z, 521)))
            }
        } }
        for (x, z, top) in [(1, 5, 6), (2, 7, 5), (6, 2, 6), (7, 4, 5), (7, 7, 5)] {
            for y in 3..<top { s.add(x, y, z, rgb(0xBDEAF2).mixed(with: .white, Double(y - 3) * 0.12), glow: true) }
        }
        s.draw(&canvas)
        let icicle = rgb(0x9AE0EA)
        for k in 0..<3 {
            let a = 2.4 + Double(k) * 2.2 + h(k, 0, 522)
            let (x0, y0) = s.point(a, 1, 7.8), (x1, y1) = s.point(a + 0.9, 1, 7.8), (xt, yt) = s.point(a + 0.45, 1, 5.6 - Double(k % 2) * 0.5)
            canvas.polygon([(x0, y0), (x1, y1), (xt, yt)], icicle, shade: false)
            let (u0, v0) = s.point(1, a, 7.8), (u1, v1) = s.point(1, a + 0.9, 7.8), (ut, vt) = s.point(1, a + 0.45, 5.4 + Double(k % 2) * 0.4)
            canvas.polygon([(u0, v0), (u1, v1), (ut, vt)], icicle.mixed(with: .white, 0.2), shade: false)
        }
        let wallZ = { (x: Double, y: Double) in s.point(x, 1, y) }
        let rails = [6.0, 7.2]
        for x in rails { canvas.line(wallZ(x, 3).0, wallZ(x, 3).1, wallZ(x, 6.6).0, wallZ(x, 6.6).1, width: 1, rgb(0xD83A3A)) }
        for y in stride(from: 3.6, through: 6.4, by: 0.95) {
            canvas.line(wallZ(rails[0], y).0, wallZ(rails[0], y).1, wallZ(rails[1], y).0, wallZ(rails[1], y).1, width: 0.9, rgb(0xE8605A))
        }
        for (x, z) in [(2.2, 4.2), (5.6, 3.8), (7.2, 6.4)] {
            let (px, py) = s.point(x, z, 3)
            canvas.set(Int(px), Int(py), rgb(0xFFFFFF))
        }
        canvas.outline(rgb(0x1A3A5E))
    }

    /// Victory Road as in Let's Go: a dark brown cave cut open, a warm sand floor, two square stone pillars topped by
    /// lit braziers, a round boulder to push and a square stone slab.
    static func victoryRoadKantoLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let pillars = [(3, 2, 3), (5, 6, 2)]
        for x in 0..<8 { for z in 0..<8 {
            if x == 0 || z == 0 {
                for y in 0..<8 { s.add(x, y, z, rgb(0x4A3A2C).mixed(with: rgb(0x2C2218), h(x + y, z, 530) * 0.8)) }
            } else {
                let near = pillars.map { hypot(Double(x - $0.0), Double(z - $0.1)) }.min() ?? 9
                let sand = rgb(0xC09A62).mixed(with: rgb(0xA8854F), h(x, z, 531) * 0.8).mixed(with: rgb(0xF2BE6A), max(0, 0.45 - near * 0.13))
                let ledge = z <= 2 && x >= 2
                s.add(x, 0, z, rgb(0x5A4630))
                if ledge { s.add(x, 1, z, rgb(0x6E5438)) }
                s.add(x, ledge ? 2 : 1, z, sand)
            }
        } }
        for (x, z, base) in pillars {
            for y in base...(base + 1) { s.add(x, y, z, rgb(0x82827A).mixed(with: rgb(0x6A6A62), h(x + y, z, 532) * 0.6)) }
            s.add(x, base + 2, z, rgb(0x3A3834))
        }
        s.add(6, 3, 1, rgb(0xB6B6AC)); s.add(6, 4, 1, rgb(0xC8C8BE)); s.add(2, 2, 6, rgb(0x3A3834))
        s.draw(&canvas)
        for (x, z, base) in pillars {
            let (fx, fy) = s.point(Double(x) + 0.5, Double(z) + 0.5, Double(base + 3))
            canvas.flame(baseX: fx, baseY: fy, height: 5, width: 2.4, lean: 0.04, outer: rgb(0xE8701C), middle: rgb(0xF6A93C), core: rgb(0xFFE690))
        }
        let (tx, ty) = s.point(2.5, 6.5, 3.2)
        canvas.flame(baseX: tx, baseY: ty, height: 3.5, width: 1.7, lean: 0.04, outer: rgb(0xE8701C), middle: rgb(0xF6A93C), core: rgb(0xFFE690))
        let (bx, by) = s.point(6.6, 4.6, 2.8)
        canvas.ball(bx, by, 3.8, rgb(0x9A8670), gloss: 0.1)
        canvas.outline(rgb(0x1A120A))
    }

    /// The Cinnabar Island lab: a cream capsule-shaped lab with an orange striped roof, a blue solar panel on top, a
    /// round blue glass door and a small Poké Ball on its wall, on a volcanic island.
    static func cinnabarLabLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let land = { (x: Int, z: Int) -> Bool in
            let dx = Double(x) - 3.5, dz = Double(z) - 3.5
            return dx * dx + dz * dz <= 17
        }
        s.ground({ x, z in land(x, z) ? 1 : 0 }, top: { x, z, _ in
            z >= 7 ? rgb(0xD8C08A) : rgb(0x78B85C).mixed(with: rgb(0x62A048), h(x, z, 540))
        }, side: rgb(0x6A4A40))
        for x in 0..<8 { for z in 0..<8 where !land(x, z) { s.add(x, 0, z, water(x, z, 0, rgb(0x3E8ADA))) } }
        let wall = rgb(0xF0E8CC), pane = rgb(0x7FB8E6)
        for x in 2...6 { for z in 3...5 { for y in 1...3 {
            let door = y <= 2 && x == 4 && z == 5
            let window = y == 3 && (x == 3 || x == 5) && z == 5
            s.add(x, y, z, wall, left: door ? rgb(0x4A96E8) : window ? pane : nil)
        } } }
        for x in 2...6 { for z in 3...5 where !((x == 2 || x == 6) && (z == 3 || z == 5)) {
            let panel = (3...5).contains(x) && z == 4
            s.add(x, 4, z, panel ? (h(x, z, 542) > 0.5 ? rgb(0x3C7ED8) : rgb(0x5A9AEA)) : x % 2 == 0 ? rgb(0xE8603A) : rgb(0xF2A060))
        } }
        s.draw(&canvas)
        let (bx, by) = s.point(7, 3.9, 2.4)
        canvas.ball(bx, by, 2.2, rgb(0xF2F2F6), gloss: 0)
        canvas.polygon([(bx - 2.2, by - 0.3), (bx + 2.2, by - 0.3), (bx + 1.7, by - 1.6), (bx - 1.7, by - 1.6)], rgb(0xD84A3A), shade: false)
        let (fx, fy) = s.point(1.4, 6.2, 1)
        canvas.ellipse(fx, fy - 1, 2.2, 1.7, rgb(0xB88A52), gloss: 0.3)
        canvas.line(fx - 1.4, fy - 1.2, fx + 1.4, fy - 1.2, width: 0.7, rgb(0x7A5A32))
        canvas.outline(rgb(0x2A1E1A))
    }
}
