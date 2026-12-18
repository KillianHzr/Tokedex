import Foundation

extension DungeonSprites {
    private static func sn3Fir(_ s: inout Scene, _ x: Int, _ z: Int, ground: Int, height: Int = 3, tone: C = rgb(0x2F7A3A)) {
        s.add(x, ground, z, rgb(0x6A4A2A))
        var y = ground + 1
        for layer in 0..<height {
            let reach = layer == height - 1 ? 0 : 1
            for dx in -reach...reach { for dz in -reach...reach where reach == 0 || abs(dx) + abs(dz) < 2 || layer == 0 {
                let c = tone.mixed(with: .white, Double(layer) * 0.07 + h(x + dx, z + dz, 371) * 0.06)
                s.add(x + dx, y, z + dz, c)
            } }
            y += 1
        }
    }

    private static func sn3Turbine(_ canvas: inout EggCanvas, _ s: Scene, x: Double, z: Double, base: Double, mast: Double, spin: Double) {
        let (bx, by) = s.point(x, z, base)
        let (hx, hy) = s.point(x, z, base + mast)
        canvas.polygon([(bx - 2, by), (hx - 1.2, hy), (hx, hy), (bx, by)], rgb(0xF4F4F4), shade: false)
        canvas.polygon([(bx, by), (hx, hy), (hx + 1.2, hy), (bx + 2, by)], rgb(0xC4CCD8), shade: false)
        for k in 0..<3 {
            let a = spin + Double(k) * 2 * .pi / 3
            canvas.line(hx, hy, hx + 8 * cos(a), hy - 8 * sin(a), width: 2.2, rgb(0xF4F4F4))
        }
        canvas.ball(hx, hy, 2, rgb(0x3FB0C8), gloss: 0.1)
        canvas.ball(hx - 1.4, hy + 0.6, 1, rgb(0xE8E0C8), gloss: 0)
    }

    /// The Valley Windworks: a squat red-brick power station with grey pilasters, a beige roof edge and a blue awning
    /// over its double door, three tall white wind turbines on stone bases, a square of tall grass and an orange cliff.
    static func valleyWindworksLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        s.ground({ x, z in x >= 5 && z <= 4 ? 0 : 1 }, top: { x, z, _ in
            x == 4 && z >= 3 && z <= 6 ? rgb(0xB8803A).mixed(with: rgb(0xA06A2E), h(x, z, 360))
                : rgb(0x6CC24A).mixed(with: rgb(0x58AC3E), h(x, z, 361))
        }, side: rgb(0x8A5A30))
        for x in 5...7 { for z in 0...4 { for y in 0..<(x == 5 ? 3 : 4) {
            s.add(x, y, z, y % 2 == 0 ? rgb(0xB8683A) : rgb(0xA05430), left: y % 2 == 0 ? rgb(0x9A5030) : rgb(0x874628), right: y % 2 == 0 ? rgb(0x8A4A2C) : rgb(0x723A20))
        } } }
        let brick = rgb(0xA8483C), stone = rgb(0x8A8F98), pane = rgb(0xC8D878), door = rgb(0x3A3A58)
        for x in 0...3 { for z in 0...2 { for y in 1...4 {
            let pilaster = (x == 0 || x == 3) && z == 2
            let leftColor = pilaster ? stone : (y == 3 && x != 1 && x != 2 ? pane : (x == 1 || x == 2) && y <= 2 ? door : brick.mixed(with: .black, h(x, y, 362) * 0.12 + 0.18))
            let rightColor = z != 1 ? stone : (y == 3 ? pane : brick.mixed(with: .black, 0.3))
            s.add(x, y, z, brick, left: z == 2 ? leftColor : nil, right: x == 3 ? rightColor.mixed(with: .black, 0.2) : nil)
        } } }
        for x in 0...3 { for z in 0...2 { s.add(x, 5, z, rgb(0xE8D8A8)) } }
        s.box(1...2, 6...6, 0...1, rgb(0x4A6AA8))
        for x in 1...2 { s.add(x, 3, 3, rgb(0x3A62B0)); s.add(x, 3, 2, rgb(0x2E4E90)) }
        for x in 0...2 { for z in 3...5 {
            s.add(x, 1, z, rgb(0x3FA83C).mixed(with: rgb(0x62C84E), h(x, z, 364)))
        } }
        for x in 0...1 { for z in 6...7 { s.add(x, 1, z, rgb(0x3FA83C).mixed(with: rgb(0x62C84E), h(x, z, 364))) } }
        for (x, z) in [(1, 4), (0, 5), (2, 3), (0, 7)] { s.add(x, 2, z, rgb(0x4FBA46)) }
        for (x, z) in [(0, 6), (6, 6)] { for dx in 0...1 { for dz in 0...1 where x + dx < 8 && z + dz < 8 {
            s.add(x + dx, 1, z + dz, rgb(0xD8DCE4))
        } } }
        s.draw(&canvas)
        sn3Turbine(&canvas, s, x: 0.5, z: 6.5, base: 2, mast: 6, spin: 0.55)
        sn3Turbine(&canvas, s, x: 7, z: 6.5, base: 2, mast: 6, spin: 1.6)
        sn3Turbine(&canvas, s, x: 6.5, z: 1.5, base: 4, mast: 5, spin: 2.65)
        canvas.outline(rgb(0x3A2A24))
    }

    /// The Old Chateau: a wide manor under golden ivy-covered tiles, a front gable with a red double door between
    /// grey-blue pillars, violet arched windows and two lit dormers, a low stone fence and dark firs in a green mist.
    static func oldChateauLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 42
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            x >= 3 && x <= 4 && z >= 5 ? rgb(0xC8B890).mixed(with: rgb(0xB0A078), h(x, z, 365))
                : rgb(0x4E9A58).mixed(with: rgb(0x3E8648), h(x, z, 366)).mixed(with: rgb(0xC0E8C8), z >= 5 ? 0.3 : 0.1)
        }, side: rgb(0x3A5A38))
        let wall = rgb(0xB8B490), pillar = rgb(0x56667A), gold = rgb(0xD4B030), arch = rgb(0x9A66F0), ivy = rgb(0x3E8A34), red = rgb(0x9A2A2A)
        let shade = wall.mixed(with: .black, 0.2), shadeR = wall.mixed(with: .black, 0.38), brown = rgb(0x6A4A2A)
        func tile(_ x: Int, _ z: Int, _ seed: Int, _ dark: Double) -> C { h(x, z, seed) > 0.78 ? ivy : gold.mixed(with: .black, dark + (x % 2 == 0 ? 0.05 : 0)) }
        for x in 0...7 { for z in 0...2 { for y in 1...4 {
            let front: C = x == 0 || x == 7 ? pillar : (x == 1 || x == 6) && y >= 2 && y <= 3 ? arch : h(x, y, 367) > 0.82 ? ivy : shade
            let side: C = z == 2 ? pillar : z == 1 && y >= 2 && y <= 3 ? arch : shadeR
            s.add(x, y, z, wall, left: z == 2 ? front : nil, right: x == 7 ? side : nil)
        } } }
        for x in 0...7 { for z in 0...2 { s.add(x, 5, z, gold, left: tile(x, z, 368, 0.25), right: x == 7 ? tile(z, 5, 369, 0.42) : nil) } }
        for x in 0...7 { s.add(x, 6, 1, gold.mixed(with: .white, 0.16), left: tile(x, 1, 370, 0.2), right: x == 7 ? gold.mixed(with: .black, 0.4) : nil) }
        for x in [1, 6] { s.add(x, 6, 2, gold, left: arch, right: x == 6 ? nil : gold.mixed(with: .black, 0.4)) }
        for x in 2...5 { for z in 3...4 { for y in 1...3 {
            let face: C = x == 2 || x == 5 ? pillar : y <= 2 ? red : wall.mixed(with: brown, 0.35)
            let side: C = y >= 2 && z == 3 ? arch : shadeR
            s.add(x, y, z, wall, left: z == 4 ? face : nil, right: x == 5 ? side : nil)
        } } }
        for x in 2...5 { for z in 3...4 { s.add(x, 4, z, gold, left: z == 4 ? wall.mixed(with: brown, x == 2 || x == 5 ? 0.5 : 0.12) : nil, right: x == 5 ? gold.mixed(with: .black, 0.45) : nil) } }
        for x in 3...4 { for z in 3...4 { s.add(x, 5, z, gold.mixed(with: .white, 0.16), left: z == 4 ? wall.mixed(with: .white, 0.1) : nil, right: x == 4 ? gold.mixed(with: .black, 0.4) : nil) } }
        for x in 0...7 where x != 3 && x != 4 { s.add(x, 1, 7, rgb(0x9A9EA6).mixed(with: .black, 0.1 * h(x, 7, 371)), left: x % 2 == 0 ? rgb(0x7A7E86) : rgb(0x8E929A)) }
        sn3Fir(&s, 0, 6, ground: 1, height: 3, tone: rgb(0x2A7438))
        sn3Fir(&s, 7, 6, ground: 1, height: 2, tone: rgb(0x2A7438))
        for (x, z) in [(1, 5), (2, 6)] { s.add(x, 1, z, rgb(0x62C050).mixed(with: rgb(0x4AA83C), h(x, z, 372))) }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E3A28))
    }

    /// The Great Marsh: an orange tram with two green carriages on a straight track between two grey stone stations,
    /// damp blue-green grass, murky puddles, a clear pond, dead stumps and thick trees.
    static func pastoriaGreatMarshLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let ponds: Set<[Int]> = [[1, 6], [2, 6], [1, 7], [2, 7], [6, 1], [6, 0], [7, 1]]
        let puddles: Set<[Int]> = [[5, 6], [6, 6], [3, 2], [4, 2], [0, 5], [5, 7]]
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            z == 4 ? (x % 2 == 0 ? rgb(0x8A6A3A) : rgb(0x6A5030)) : rgb(0x3E8A6A).mixed(with: rgb(0x58AC7A), h(x, z, 369))
        }, side: rgb(0x2F5A48))
        for x in 0...7 { for z in 0...7 {
            if ponds.contains([x, z]) { s.add(x, 0, z, rgb(0x6AB8F0)) } else if puddles.contains([x, z]) { s.add(x, 0, z, rgb(0x3A7A78)) }
        } }
        for x in 1...2 { for y in 1...2 { s.add(x, y, 4, rgb(0xE8742A), left: y == 2 ? rgb(0xFFB06A) : nil) } }
        s.add(1, 3, 4, rgb(0xE8742A), left: rgb(0xF08A40))
        for x in 3...6 { for y in 1...2 {
            let wagon = x < 5 ? rgb(0x4A8A4A) : rgb(0x3E7E44)
            s.add(x, y, 4, wagon, left: y == 2 ? rgb(0xD6EAD8) : wagon.mixed(with: .black, 0.2), right: x == 6 ? rgb(0x2E5E2E) : nil)
        } }
        for x in [0, 7] { for z in 3...5 { for y in 1...2 { s.add(x, y, z, rgb(0xB8C0C0)) } } }
        for x in [0, 7] { for z in 3...5 { s.add(x, 3, z, rgb(0x5A6068)) } }
        for (x, z) in [(2, 6), (5, 6), (4, 1), (3, 2)] {
            s.add(x, 1, z, rgb(0x6A5A44), left: rgb(0x4A3C2C))
            if x != 3 { s.add(x, 2, z, rgb(0x7A6A52), left: rgb(0x4A3C2C)) }
        }
        for (x, z) in [(0, 1), (7, 0), (7, 3)] {
            s.add(x, 1, z, rgb(0x5A4A2A)); s.add(x, 2, z, rgb(0x5A4A2A))
            for dx in -1...1 { for dz in -1...1 where x + dx >= 0 && x + dx < 8 && z + dz >= 0 && z + dz < 8 {
                s.add(x + dx, 3, z + dz, rgb(0x2F7A3A).mixed(with: rgb(0x58A83A), h(x + dx, z + dz, 370)))
            } }
            s.add(x, 4, z, rgb(0x4A9A44))
        }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E3A38))
    }

    /// The Solaceon Ruins of the anime: a large grey stepped temple with a central stair on a square lawn walled in
    /// ochre, dark stone stelae standing on the grass and an Unown floating in front.
    static func solaceonRuinsLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let ochre = rgb(0xC89A58), grey = rgb(0x9A9E9C), step = rgb(0xC4C4BA), stele = rgb(0x4A5560)
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            x == 0 || z == 0 || x == 7 || z == 7 ? rgb(0xD8B070).mixed(with: ochre, h(x, z, 373))
                : rgb(0x4FB838).mixed(with: rgb(0x66C84A), h(x, z, 372))
        }, side: ochre)
        for i in 0...7 { s.add(i, 1, 0, ochre); s.add(0, 1, i, ochre) }
        s.box(1...5, 1...2, 1...5, grey.mixed(with: .black, 0.06))
        s.box(2...4, 3...3, 2...4, grey)
        s.add(3, 4, 3, grey.mixed(with: .white, 0.1)); s.add(3, 5, 3, grey.mixed(with: .white, 0.18))
        for (x, z) in [(2, 2), (4, 2), (2, 4), (4, 4)] { s.add(x, 4, z, grey.mixed(with: .white, 0.14)) }
        for k in 3...4 {
            s.add(k, 1, 6, step, left: rgb(0xA8A8A0)); s.add(k, 3, 5, step, left: rgb(0xA8A8A0))
            s.add(6, 1, k, step, right: rgb(0x8A8A82)); s.add(5, 3, k, step, right: rgb(0x8A8A82))
        }
        for (x, z) in [(1, 6), (2, 6), (5, 6), (6, 6), (6, 1), (6, 2)] {
            let tall = (x + z) % 2 == 0
            s.add(x, 1, z, stele, left: stele.mixed(with: .black, 0.2), right: stele.mixed(with: .black, 0.4))
            if tall { s.add(x, 2, z, stele.mixed(with: .white, 0.14), left: stele.mixed(with: .black, 0.1), right: stele.mixed(with: .black, 0.35)) }
        }
        s.add(1, 1, 7, rgb(0x2F7A3A)); s.add(7, 1, 1, rgb(0x2F7A3A)); s.add(7, 2, 1, rgb(0x3B9E44))
        s.draw(&canvas)
        let (ux, uy) = s.point(0.3, 7.6, 4.5)
        let ink = rgb(0x24202C)
        canvas.line(ux - 4.5, uy + 4.5, ux + 4.5, uy - 4.5, width: 2, ink)
        canvas.line(ux - 4.5, uy - 4.5, ux + 4.5, uy + 4.5, width: 2, ink)
        canvas.ball(ux, uy, 3.6, ink, gloss: 0)
        canvas.ball(ux, uy, 2.2, rgb(0xF4F4F4), gloss: 0)
        canvas.ball(ux, uy, 1, ink, gloss: 0)
        canvas.outline(rgb(0x2E3A24))
    }

    /// The Flower Paradise: a four-level hill of flower terraces, yellow, pink, violet and sky blue from the foot to the
    /// top, with brown wooden stairs running up the front and the right side, on a brown rim.
    static func flowerParadiseLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 36
        let flowers = [rgb(0xFFD81C), rgb(0xFF7AA8), rgb(0xB45CF0), rgb(0x4CC8FF)]
        let green = rgb(0x4CB060), tread = rgb(0xD08A50), riser = rgb(0x7A4A28)
        for x in 0...7 { for z in 0...7 {
            let top = 4 - Int(max(abs(Double(x) - 3.5), abs(Double(z) - 3.5)) - 0.5)
            s.add(x, 0, z, rgb(0x8A5A3A), left: rgb(0x7A4A30))
            let stairF = x >= 3 && x <= 4 && z >= 4, stairR = z >= 3 && z <= 4 && x >= 4
            for y in 1...top {
                let flower = flowers[h(x, z, 374) > 0.78 ? top % 4 : top - 1].mixed(with: .white, h(x, z, 375) > 0.8 ? 0.3 : 0)
                let isTop = y == top
                s.add(x, y, z, isTop ? (stairF && z >= 5) || (stairR && x >= 5) ? tread : flower : green,
                      left: stairF ? riser : green.mixed(with: .black, 0.18),
                      right: stairR ? riser.mixed(with: .black, 0.15) : green.mixed(with: .black, 0.38))
            }
        } }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E2E4A))
    }

    /// Professor Rowan's lab at Sandgem: a half-timbered plaster house with orange beams under a stepped turquoise
    /// roof, a yellow-roofed annex, a green door, a white fence, round firs and a brown path.
    static func rowanLabLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            (x == 2 || x == 3) && z >= 4 ? rgb(0xA86A38).mixed(with: rgb(0x94582E), h(x, z, 375))
                : rgb(0x5AA040).mixed(with: rgb(0x6AB24C), h(x, z, 376))
        }, side: rgb(0x7A5A30))
        let plaster = rgb(0xE8D8B0), beam = rgb(0xC8782A), teal = rgb(0x2EA8C8)
        for x in 1...4 { for z in 0...2 { for y in 1...3 {
            let leftBeam = x == 1 || x == 4 || y == 3
            let door = x == 3 && y <= 2
            let leftColor: C = door ? rgb(0x3A8A6A) : (leftBeam || (y == 1 && x != 3) ? beam : plaster.mixed(with: .black, 0.1))
            let rightColor: C = z == 0 || z == 2 || y == 3 ? beam.mixed(with: .black, 0.2) : plaster.mixed(with: .black, 0.3)
            s.add(x, y, z, plaster, left: z == 2 ? leftColor.mixed(with: .black, 0.1) : nil, right: x == 4 ? rightColor : nil)
        } } }
        for x in 0...5 { for z in 0...2 { s.add(x, 4, z, teal.mixed(with: rgb(0x7AD8F0), (x + z) % 2 == 0 ? 0.12 : 0)) } }
        for x in 1...4 { for z in 0...2 { s.add(x, 5, z, teal.mixed(with: rgb(0x7AD8F0), 0.15)) } }
        for x in 2...3 { s.add(x, 6, 1, teal.mixed(with: rgb(0x7AD8F0), 0.3)) }
        for x in 5...7 { for z in 0...1 { for y in 1...2 {
            s.add(x, y, z, plaster, left: z == 1 ? (y == 2 ? beam : plaster.mixed(with: .black, 0.14)) : nil)
        } } }
        for x in 5...7 { for z in 0...1 { s.add(x, 3, z, rgb(0xD8A828)) } }
        for x in 6...7 { s.add(x, 4, 0, rgb(0xE8C040)) }
        s.add(7, 5, 0, rgb(0x8A8F98))
        for x in 0...7 where x != 2 && x != 3 { s.add(x, 1, 7, rgb(0xD8D8D8)) }
        for (x, z) in [(0, 6), (6, 6)] { sn3Fir(&s, x, z, ground: 1, height: 3, tone: rgb(0x2F8A3A)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x1E3A2A))
    }
}
