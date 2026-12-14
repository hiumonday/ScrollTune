import AppKit

// Art is measured from the top-left in Finder points. Only the preview
// draws icons and file names. The real DMG leaves these areas interactive.
let out = URL(fileURLWithPath: CommandLine.arguments[1])
let width = 680, height = 440
func color(_ hex: Int) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 255)/255, green: CGFloat((hex >> 8) & 255)/255,
            blue: CGFloat(hex & 255)/255, alpha: 1)
}
func rect(_ x: Int, _ y: Int, _ w: Int, _ h: Int) -> NSRect {
    NSRect(x: x, y: height-y-h, width: w, height: h)
}
func fill(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ ink: Int) {
    color(ink).setFill()
    rect(x,y,w,h).fill()
}
func label(_ str: String, _ x: Int, _ y: Int, _ size: CGFloat, _ weight: NSFont.Weight, _ ink: Int) {
    let style: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color(ink), .kern: size > 24 ? -1.15 : -0.2
    ]
    let bounds = str.size(withAttributes: style)
    str.draw(at: NSPoint(x: CGFloat(x)-bounds.width/2, y: CGFloat(height-y)-bounds.height), withAttributes: style)
}

let blue = 0x384aea, deep = 0x242964
let palette: [Character: Int] = [
    "#": deep, "b": blue, "s": 0xa8b7ff, "w": 0xfffdf8, "p": 0xff9dac,
    "r": 0xf57a91, "l": 0xd8dfff, "y": 0xffcf58, "o": 0xf29037, "a": 0x8798fa
]
func sprite(_ art: String, x: Int, y: Int, unit: Int) {
    for (row,line) in art.split(separator: "\n").enumerated() {
        for (col,c) in line.enumerated() {
            if let ink = palette[c] { fill(x+col*unit,y+row*unit,unit,unit,ink) }
        }
    }
}

let mouse = """
......#####.......#####.....
....##wwwww#.....#wwwww##...
...#wwppppww#####wwppppww#..
...#wpppppwwwwwwwwwpppppw#..
...#wppppwwwwwwwwwwwppppw#..
...#lwppwwwwwwwwwwwwwppwl#..
....#llwwwwwwwwwwwwwwwll#...
.....##wwwwwwwwwwwwwww##....
.....#wwwwwwwwwwwwwwwww#....
.....#wwww##wwwwww##www#....
....#wwwww##wwwwww##wwww#...
....#wwwppwww#ww#wwwppww#...
.....#wwppwwww##wwwwppw#....
.....##lwwwwwwwwwwwwwl##....
......##llwwwwwwwwwll##.....
.......#bb#########bbb#.....
......#wwbbbbsbbbsbbbbw#....
......#wl#bbbbsbsbbb#lw#....
.......##bbbbbbabbbbb##.....
.......#sbbbbbbbbbbbbbs#....
.......#l#############l#....
.......##www#.....#www##....
.........###.......###......
"""
let tail = """
..####........
.#pppp#.......
#p####p#......
#p#..#p#......
#p#..##.......
.#p#..........
..#pp#########
...##ppppppppp
.....#########
"""
let cloud = """
....wwww......
...wwwwww.....
..wwwwwwwwww..
.wwwwwwwwwwww.
wwwwwwwwwwwwww
"""
let heart = """
.pp.pp.
ppppppp
ppppppp
.ppppp.
..ppp..
...p...
"""
let star = """
..b..
..b..
bbbbb
..b..
..b..
"""
func background() {
    NSGradient(starting: color(0xfbfaff), ending: color(0xe2eaff))!.draw(in: rect(0,0,width,height),angle:90)
    for x in stride(from: 10, to: width, by: 18) {
        for y in stride(from: 9, to: height, by: 18) {
            if y>110 || abs(x-340)>244 { fill(x,y,1,1,0xc7d2f7) }
        }
    }
    for (x,y,u) in [(28,56,5),(578,86,4),(84,95,3),(520,36,3),(15,295,4),(585,305,5)] {
        sprite(cloud,x:x,y:y,unit:u)
    }
    for (x,y,u) in [(160,40,2),(222,59,3),(447,43,3),(627,185,2),(70,168,2),(261,301,2),(432,320,2)] {
        sprite(star,x:x,y:y,unit:u)
    }
    label("ScrollTune",340,34,36,.bold,deep)
    label("Drag ScrollTune into Applications to install.",340,86,16,.medium,0x444b78)

    // Pixel arrow between Finder's two real icons.
    for i in 0..<5 { fill(268+i*14,211,7,7,0x91a4ff) }
    fill(338,211,68,7,blue)
    for i in 1...4 {
        fill(399-i*6,211-i*6,9,7,blue)
        fill(399-i*6,211+i*6,9,7,blue)
    }
    // Layered, blocky hills and small flowers frame the mascot.
    for x in stride(from:0,to:width,by:8) {
        let t=Double(x)
        let back = 352 + 8*Int(3.5*sin(t/70-2.7)+1.4*cos(t/34))
        let front = 396 + 8*Int(3*sin(t/93-1.3)+cos(t/32))
        fill(x,back,8,height-back,0xd4ddff)
        fill(x,front,8,height-front,0xacbfff)
        if x%40 == 0 { fill(x,front+14,4,4,0x829bf6) }
    }
    for (x,y) in [(70,396),(156,414),(229,399),(482,399),(558,385),(630,412)] {
        fill(x+4,y+7,3,12,blue)
        fill(x+7,y+11,5,3,blue)
        fill(x,y+4,12,4,0xfff9e7)
        fill(x+4,y,4,12,0xfff9e7)
        fill(x+4,y+4,4,4,0xffbc3f)
    }
    fill(289,414,102,6,0x8199f5)
    fill(305,420,70,3,0x8199f5)
    sprite(tail,x:270,y:371,unit:4)
    sprite(mouse,x:284,y:325,unit:4)
    sprite(heart,x:397,y:307,unit:3)
}
func render(scale: Int, preview: Bool) throws {
    let image = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:width*scale,pixelsHigh:height*scale,
        bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:image)!
    NSGraphicsContext.current!.cgContext.scaleBy(x:CGFloat(scale),y:CGFloat(scale))
    background()
    if preview {
        for (name,x,path) in [("ScrollTune",170,"dist/ScrollTune.app"),("Applications",510,"/Applications")] {
            let icon = NSWorkspace.shared.icon(forFile: URL(fileURLWithPath:path).path)
            icon.draw(in: rect(x-56,158,112,112))
            label(name,x,278,14,.medium,0x181823)
        }
    }
    let filename = preview ? "preview.png" : (scale == 1 ? "install.png" : "install@2x.png")
    try image.representation(using:.png,properties:[:])!.write(to:out.appendingPathComponent(filename))
}
try render(scale:1, preview:false)
try render(scale:2, preview:false)
try render(scale:1, preview:true)
