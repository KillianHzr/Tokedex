import Foundation

extension DungeonSprites {
    /// Tower of Mastery: a square sand island in a blue sea, a red brick rampart with a gate, two blue conical roofs and a cream banded tower that narrows and rises well above the wall, ringed at its summit by a crown of white fins.
    static func towerOfMasteryLore(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 41
        let island = { (x: Int, z: Int) in (2...6).contains(x) && (2...6).contains(z) }
        s.ground({ x, z in island(x, z) ? 2 : 1 }, top: { x, z, _ in
            if island(x, z) { return rgb(0xE6CE96).mixed(with: rgb(0xD2B67C), h(x, z, 401)) }
            if x == 7 && (3...4).contains(z) { return rgb(0xEAD49C) }
            return water(x, z, phase, rgb(0x2E9CE0))
        }, side: rgb(0x2A86C8))
        let brick = rgb(0xB8603E)
        for i in 2...6 {
            s.add(6, 2, i, brick.mixed(with: rgb(0x9A4A30), h(i, 2, 402)))
            if i < 6 { s.add(i, 2, 6, brick.mixed(with: rgb(0x9A4A30), h(i, 2, 403))) }
        }
        for z in 3...4 { s.add(6, 2, z, rgb(0x2A1C1A), right: rgb(0x1E1414)) }
        for (x, z) in [(6, 2), (6, 6), (2, 6), (6, 4)] { s.add(x, 3, z, brick.mixed(with: .white, 0.1)) }
        for (x, z) in [(5, 3), (5, 4), (3, 5), (4, 5)] { s.add(x, 2, z, rgb(0x5E9A48)) }
        let cream = rgb(0xE8DCB8), band = rgb(0x8A5A3A)
        for y in 2...5 { for x in 2...4 { for z in 2...4 { s.add(x, y, z, y.isMultiple(of: 2) ? band : cream) } } }
        for y in 6...8 { for (x, z) in [(3, 3), (2, 3), (4, 3), (3, 2), (3, 4)] { s.add(x, y, z, y == 7 ? band : cream) } }
        for y in 9...10 { s.add(3, y, 3, y == 10 ? band : cream) }
        let fin = rgb(0xF2F2F0), shade = rgb(0xAEB8CC)
        for (x, z) in [(2, 3), (4, 3), (3, 2), (3, 4)] { s.add(x, 10, z, band) }
        for x in 2...4 { for z in 2...4 where x != 3 || z != 3 { s.add(x, 10, z, band) } }
        for (x, z, top) in [(2, 2, 14), (4, 2, 13), (2, 4, 13), (4, 4, 12), (3, 2, 11), (2, 3, 11), (4, 3, 11), (3, 4, 11)] {
            for y in 11...top { s.add(x, y, z, fin.mixed(with: shade, (x + z) % 2 == 0 ? 0.25 : 0), left: shade, right: shade.mixed(with: .black, 0.2)) }
        }
        for y in 11...12 { s.add(3, y, 3, band) }
        s.add(3, 13, 3, fin)
        let roof = rgb(0x3E62B8)
        for (x, z) in [(5, 2), (2, 5)] {
            s.add(x, 2, z, cream); s.add(x, 3, z, cream); s.add(x, 4, z, roof); s.add(x, 5, z, roof.mixed(with: .white, 0.1)); s.add(x, 6, z, rgb(0xDCDCE8))
        }
        for (x, z) in [(7, 6), (6, 7), (7, 2), (7, 7)] { s.add(x, 1, z, rgb(0x6E6C70)); s.add(x, 2, z, rgb(0x56545A)) }
        s.draw(&canvas)
        canvas.outline(rgb(0x2A1A18))
    }

    /// Pokémon Village: a wild meadow of yellow flowers, a river dropping off a brown cliff in a small fall, a half-buried tyre in a ring of earth, a dark tree and its leaf shelter, dark forest at the edge.
    static func pokemonVillageLore(_ t: Double, _ canvas: inout EggCanvas) {
        let phase = 2 * Double.pi * t
        var s = Scene()
        s.base = 36
        let river = { (x: Int) in x == 4 || x == 5 }
        s.ground({ _, z in z <= 1 ? 4 : 2 }, top: { x, z, _ in
            if river(x) { return z <= 1 ? rgb(0x4AA4EE) : water(x, z, phase, rgb(0x3E9AE8)) }
            if z <= 1 { return rgb(0x6AB848).mixed(with: rgb(0x58A03C), h(x, z, 411)) }
            if (1...3).contains(x) && (4...6).contains(z) { return rgb(0x9A6E44).mixed(with: rgb(0x825A38), h(x, z, 412)) }
            if h(x, z, 413) < 0.72 { return rgb(0xF4D81C).mixed(with: rgb(0xDDB810), h(x, z, 414)) }
            return rgb(0x7CC850).mixed(with: rgb(0x5CAA38), h(x, z, 415))
        }, side: rgb(0x8A6642))
        for x in 0..<8 where !river(x) { for y in 2...3 { for z in 0...1 { s.add(x, y, z, rgb(0x9A7650).mixed(with: rgb(0x6E5238), h(x + y, z, 416))) } } }
        for x in 4...5 { s.add(x, 2, 1, rgb(0x4AA4EE), left: rgb(0xCDEBFF), right: rgb(0x9CD2F4)); s.add(x, 3, 1, rgb(0x4AA4EE), left: rgb(0xE4F4FF), right: rgb(0xB4DCF8)) }
        let dark = rgb(0x1E4A2A)
        for z in 2...7 { for y in 2...3 { s.add(7, y, z, dark.mixed(with: rgb(0x2C6A38), h(7 + y, z, 419))) } }
        s.add(7, 4, 3, dark.mixed(with: .white, 0.05)); s.add(7, 4, 6, dark.mixed(with: .white, 0.05)); s.add(7, 4, 5, dark)
        for y in 2...3 { s.add(1, y, 2, rgb(0x5A3E2A)) }
        let leaf = rgb(0x2E6A34)
        for (x, z) in [(0, 2), (1, 1), (1, 2), (1, 3), (2, 2)] { s.add(x, 4, z, leaf.mixed(with: rgb(0x3E8442), h(x, z, 420))) }
        s.add(1, 5, 2, leaf.mixed(with: rgb(0x3E8442), 0.5))
        s.draw(&canvas)
        let (tx, ty) = s.point(2.5, 5.5, 2)
        canvas.polygon([(tx - 5, ty), (tx, ty - 2.6), (tx + 5, ty), (tx, ty + 2.6)], rgb(0x1A1A1E), shade: false)
        canvas.polygon([(tx - 2.4, ty), (tx, ty - 1.2), (tx + 2.4, ty), (tx, ty + 1.2)], rgb(0x8A6A42), shade: false)
        canvas.outline(rgb(0x1E2E1A))
    }

    /// Lumiose City: the Place Centrale on a sunny day, a pink paved roundabout around a round plinth carrying the white Prism Tower with its blue glass bays, cyan edges, wasp waist and three-pronged crown, two cream Haussmann buildings with grey-green and pink roofs, a street lamp and a tree.
    static func lumioseCityLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let d = { (x: Int, z: Int) in (pow(Double(x) + 0.5 - 4, 2) + pow(Double(z) + 0.5 - 4, 2)).squareRoot() }
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            let r = d(x, z)
            if r < 3.1 { return rgb(0xD8A9A6).mixed(with: rgb(0xC48E94), h(x, z, 421)) }
            if r < 4.3 { return rgb(0x7E7E8E).mixed(with: rgb(0x6C6C7C), h(x, z, 422)) }
            return (x + z) % 2 == 0 ? rgb(0xCDB6BC) : rgb(0xB8A8B4)
        }, side: rgb(0x8E8290))
        let white = rgb(0xF4F6FA), cyan = rgb(0x4AE0F0), grey = rgb(0xC4CEDC), glass = rgb(0x3A78C8), dark = rgb(0x24407A)
        for x in 0..<8 { for z in 0..<8 where d(x, z) < 2.6 { s.add(x, 1, z, white.mixed(with: grey, 0.3)) } }
        for x in 2...5 { for z in 2...5 {
            let arch = (x == 5 && (z == 3 || z == 4)) || (z == 5 && (x == 3 || x == 4))
            s.add(x, 2, z, arch ? dark : white)
        } }
        for x in 2...5 { for z in 2...5 where x == 5 || z == 5 { s.add(x, 3, z, (x + z) % 2 == 1 ? glass : cyan, glow: (x + z) % 2 == 0) } }
        for x in 3...4 { for z in 3...4 { s.add(x, 3, z, white) } }
        for x in 3...4 { for z in 3...4 {
            for y in 4...10 {
                let line = x == 4 && z == 4 && y % 3 == 2
                let win = y == 6 || y == 9
                s.add(x, y, z, line ? cyan : (win && (x == 4 || z == 4) ? glass : white.mixed(with: grey, h(x + y, z, 423) * 0.4)), glow: line)
            }
        } }
        for x in 2...5 { for z in 2...5 where x == 2 || x == 5 || z == 2 || z == 5 { s.add(x, 11, z, (x == 5 || z == 5) && (x + z) % 2 == 1 ? glass : white) } }
        for (x, z) in [(2, 2), (5, 2), (2, 5), (5, 5)] { s.add(x, 12, z, white); s.add(x, 13, z, cyan, glow: true) }
        for (x, z) in [(3, 3), (4, 3), (3, 4), (4, 4)] { s.add(x, 11, z, white) }
        let tan = rgb(0xE6D4A8), win = rgb(0x3A4A78)
        for (xs, zs, roof) in [(0...1, 5...7, 0x7E9C8E), (5...7, 0...1, 0xD8788E)] {
            for x in xs { for z in zs {
                for y in 1...3 {
                    let w = y == 2 && (x + z) % 2 == 0
                    s.add(x, y, z, tan, left: w ? win : nil, right: w ? win.mixed(with: .black, 0.3) : nil)
                }
                s.add(x, 4, z, rgb(roof))
            } }
        }
        for y in 1...3 { s.add(7, y, 4, rgb(0x2A2A34)) }
        s.add(7, 4, 4, rgb(0xFFE890), glow: true)
        for y in 1...2 { s.add(7, y, 7, rgb(0x5A3E2A)) }
        let leaf = rgb(0x4CA03C)
        for (x, y, z) in [(7, 3, 7), (6, 3, 7), (7, 3, 6), (7, 4, 7)] { s.add(x, y, z, leaf.mixed(with: rgb(0x68BC48), h(x + y, z, 424))) }
        s.draw(&canvas)
        canvas.outline(rgb(0x2E2A3A))
    }
}
