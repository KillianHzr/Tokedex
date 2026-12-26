import Foundation

extension DungeonSprites {
    /// The stone door of a Paldea shrine on a wall face: a disc with a glowing maze, a ring at its middle and four chains crossed
    /// from the middle to anchors on the wall.
    private static func shrineDoor(_ canvas: inout EggCanvas, _ s: Scene, lit: Bool, u: Double, v: Double, r: Double,
                                   depth: Double, stone: C, glow: C, rock: C) {
        let map = { (a: Double, b: Double, d: Double) in lit ? s.point(u + a, 2 + d, v + b) : s.point(2 + d, u + a, v + b) }
        let circle = { (rad: Double, d: Double, from: Double, to: Double) -> [(Double, Double)] in
            stride(from: from, through: to, by: 15).map { deg in
                map(cos(deg * Double.pi / 180) * rad * r, sin(deg * Double.pi / 180) * rad * r, d)
            }
        }
        canvas.polygon(circle(1.3, 0, 0, 345), rock.mixed(with: glow, 0.22), shade: false)
        if depth > 0 {
            let back = circle(1, 0, 0, 345), front = circle(1, depth, 0, 345)
            for k in 0..<back.count {
                let n = (k + 1) % back.count
                canvas.polygon([back[k], back[n], front[n], front[k]], stone.mixed(with: .black, 0.45), shade: false)
            }
        }
        canvas.polygon(circle(1, depth, 0, 345), stone, shade: false)
        canvas.polygon(circle(0.88, depth, 0, 345), stone.mixed(with: .black, 0.5), shade: false)
        let bright = glow.mixed(with: .white, 0.45)
        let strokes: [[(Double, Double)]] = [
            circle(0.74, depth, 50, 320),
            circle(0.42, depth, 235, 485),
            [map(0, 0.42 * r, depth), map(0, 0.74 * r, depth)],
            [map(-0.74 * r, 0, depth), map(-0.42 * r, 0, depth)],
        ]
        for stroke in strokes { canvas.path(stroke, width: 1.7, glow) }
        for stroke in strokes.prefix(2) { canvas.path(stroke, width: 0.6, bright) }
        let (cx, cy) = map(0, 0, depth)
        for deg in [45.0, 135, 225, 315] {
            let (ax, ay) = map(cos(deg * Double.pi / 180) * 1.25 * r, sin(deg * Double.pi / 180) * 1.25 * r, depth)
            canvas.line(cx, cy, ax, ay, width: 1.3, rgb(0x1A1A24))
            for k in 1..<5 {
                let f = Double(k) / 5
                canvas.ball(cx + (ax - cx) * f, cy + (ay - cy) * f, 0.5, rgb(0x9A9AAA), gloss: 0)
            }
            canvas.ball(ax, ay, 1.2, rgb(0x2A2A36), gloss: 0)
            canvas.ball(ax, ay + 2, 0.8, bright, gloss: 0)
        }
        canvas.ball(cx, cy, 1.7, rgb(0x1A1A24), gloss: 0)
        canvas.ball(cx, cy, 0.9, bright, gloss: 0)
    }

    private static func shrineStake(_ canvas: inout EggCanvas, _ s: Scene, _ x: Double, _ z: Double, _ glow: C) {
        let (bx, by) = s.point(x, z, 1)
        canvas.line(bx, by, bx, by - 8, width: 1.2, rgb(0x23232E))
        canvas.ball(bx, by - 8.5, 1.8, rgb(0x23232E), gloss: 0.1)
        canvas.ball(bx, by - 8.5, 1, glow.mixed(with: .white, 0.35), gloss: 0)
    }

    /// The Grasswither Shrine: bright grass at the foot of two red-brown cliffs, the violet maze disc set in the lit one under
    /// its crossed chains, two black stakes with violet orbs planted in the grass, a few grass tufts.
    static func grasswitherShrineLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        s.ground({ _, _ in 1 }, top: { x, z, _ in rgb(0x5FC24A).mixed(with: rgb(0x46A63C), h(x, z, 601)) }, side: rgb(0x7A5030))
        let clay = rgb(0xA8643C), clayDark = rgb(0x84462E)
        for x in 0..<8 { for z in 0..<8 where x <= 1 || z <= 1 {
            let top = 7 + Int(h(x, z, 602) * 2)
            for y in 1...top { s.add(x, y, z, clay.mixed(with: clayDark, h(x + y, z, 603))) }
            if h(x, z, 604) > 0.55 { s.add(x, top, z, rgb(0x5FC24A)) }
        } }
        for (x, z) in [(4, 5), (6, 6), (2, 6), (5, 3), (7, 4)] { s.add(x, 1, z, rgb(0x7ADA62)) }
        s.add(6, 1, 5, rgb(0x2E7A3A)); s.add(6, 2, 5, rgb(0x3E9A48)); s.add(7, 1, 5, rgb(0x2E7A3A))
        s.draw(&canvas)
        shrineDoor(&canvas, s, lit: true, u: 5.1, v: 4.6, r: 2.2, depth: 0.2, stone: rgb(0x4E3A3A), glow: rgb(0xB83CFF), rock: clay)
        shrineStake(&canvas, s, 3.2, 3.1, rgb(0xB83CFF))
        shrineStake(&canvas, s, 7.3, 3.1, rgb(0xB83CFF))
        canvas.outline(rgb(0x2A1A18))
    }

    /// The Icerend Shrine: two cliffs of blue-black rock under snow, the yellow-orange maze disc in the shaded one with a rim of
    /// snow on its top edge, snow drifts on the floor and a snowy boulder, one black stake with a yellow orb on the left.
    static func icerendShrineLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        let snow = rgb(0xEAF2FA)
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            h(x, z, 611) > 0.5 ? snow : rgb(0x4A5470).mixed(with: rgb(0x3A4260), h(x, z, 612))
        }, side: rgb(0x2C3248))
        let rock = rgb(0x30385A), rockDark = rgb(0x1E2440)
        for x in 0..<8 { for z in 0..<8 where x <= 1 || z <= 1 {
            let top = 7 + Int(h(x, z, 613) * 2)
            for y in 1..<top { s.add(x, y, z, rock.mixed(with: rockDark, h(x + y, z, 614) * 0.9)) }
            s.add(x, top, z, snow, left: rgb(0xB8C6DA), right: rgb(0x8C9AB8))
            if h(x, z, 615) > 0.5 { s.add(x, top - 1, z, rock.mixed(with: .white, 0.35)) }
        } }
        for (x, z) in [(2, 7), (3, 7), (7, 2), (6, 2)] { s.add(x, 1, z, snow, left: rgb(0xB8C6DA), right: rgb(0x8C9AB8)) }
        s.box(5...6, 1...1, 5...6, rgb(0x4A5270))
        s.add(5, 2, 5, rgb(0x4A5270)); s.add(5, 2, 6, snow); s.add(6, 2, 6, snow, left: rgb(0xB8C6DA), right: rgb(0x8C9AB8))
        s.draw(&canvas)
        shrineDoor(&canvas, s, lit: false, u: 5, v: 4.8, r: 2.2, depth: 0.2, stone: rgb(0x3A3A50), glow: rgb(0xFFB820), rock: rock)
        let door = { (deg: Double) in s.point(2.2, 5 + cos(deg * Double.pi / 180) * 2.25, 4.8 + sin(deg * Double.pi / 180) * 2.25) }
        canvas.path(stride(from: 35.0, through: 145, by: 15).map(door), width: 1.4, snow)
        shrineStake(&canvas, s, 3.2, 7.1, rgb(0xFFB820))
        canvas.outline(rgb(0x121628))
    }

    /// The Groundblight Shrine: grey-blue cliffs over dry brown earth with yellowed grass tufts and a raised ledge, the thick
    /// lime-green maze disc in the lit cliff under its chains, one black stake with a lime orb.
    static func groundblightShrineLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 38
        s.ground({ x, z in x >= 2 && x <= 3 && z >= 3 && z <= 5 ? 2 : 1 }, top: { x, z, _ in
            h(x, z, 621) > 0.7 ? rgb(0x5E4228) : rgb(0x9A7440).mixed(with: rgb(0x80602F), h(x, z, 622))
        }, side: rgb(0x6A4E2C))
        let rock = rgb(0x5A6E90), rockDark = rgb(0x3C4C6C)
        for x in 0..<8 { for z in 0..<8 where x <= 1 || z <= 1 {
            let top = 7 + Int(h(x, z, 623) * 3)
            for y in 1..<top { s.add(x, y, z, rock.mixed(with: rockDark, h(x + y, z, 624) * 0.9)) }
            s.add(x, top, z, rock.mixed(with: .white, 0.12))
        } }
        for (x, z) in [(4, 6), (6, 5), (5, 4), (7, 7), (3, 7), (6, 3)] { s.add(x, 1, z, rgb(0xC8B84A), left: rgb(0xA89A38), right: rgb(0x8A7C2C)) }
        s.add(6, 1, 6, rgb(0x6A7A98)); s.add(7, 1, 6, rgb(0x6A7A98)); s.add(6, 2, 6, rgb(0x8294B0))
        s.draw(&canvas)
        shrineDoor(&canvas, s, lit: true, u: 5.1, v: 4.7, r: 2.3, depth: 0.5, stone: rgb(0x46567A), glow: rgb(0xB8F020), rock: rock)
        shrineStake(&canvas, s, 3.2, 6.6, rgb(0xB8F020))
        canvas.outline(rgb(0x1A2030))
    }

    /// The Firescourge Shrine: a small cave of brown-grey rock with a lip hanging over both walls, dirt underfoot, the turquoise
    /// maze disc in the shaded wall under its chains, a patch of grass in front with a black stake and a turquoise orb.
    static func firescourgeShrineLore(_ t: Double, _ canvas: inout EggCanvas) {
        var s = Scene()
        s.base = 40
        s.ground({ _, _ in 1 }, top: { x, z, _ in
            x >= 5 && z >= 4 && z <= 6 ? rgb(0x5A9C48).mixed(with: rgb(0x488A3C), h(x, z, 631)) : rgb(0x8A7258).mixed(with: rgb(0x72604A), h(x, z, 632))
        }, side: rgb(0x5A4A3A))
        let rock = rgb(0x6E5E50), rockDark = rgb(0x463A30)
        for x in 0..<8 { for z in 0..<8 where x <= 1 || z <= 1 {
            for y in 1...(8 + Int(h(x, z, 637) * 2)) { s.add(x, y, z, rock.mixed(with: rockDark, 0.3 + h(x + y, z, 633) * 0.6)) }
        } }
        for k in 2..<7 { for d in 2...3 where d <= k && (d == 2 || h(k, d, 636) > 0.4) {
            for y in 8...9 { s.add(d, y, k, rock.mixed(with: rockDark, h(k, y, 634))); s.add(k, y, d, rock.mixed(with: rockDark, h(k, y, 635))) }
        } }
        for (x, z) in [(4, 2), (5, 2), (2, 3), (2, 7)] { s.add(x, 1, z, rgb(0x7A6A5A)) }
        s.add(4, 2, 2, rgb(0x7A6A5A)); s.add(2, 7, 2, rgb(0x7A6A5A))
        s.add(6, 2, 4, rgb(0x6AAE56)); s.add(7, 2, 6, rgb(0x6AAE56))
        s.draw(&canvas)
        shrineDoor(&canvas, s, lit: false, u: 5, v: 4.2, r: 2.1, depth: 0.2, stone: rgb(0x4A4440), glow: rgb(0x20E8F0), rock: rock)
        shrineStake(&canvas, s, 5.6, 5.2, rgb(0x20E8F0))
        canvas.outline(rgb(0x20160E))
    }
}
