#!/usr/bin/env swift

import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// Inamorata marka varlıkları: uygulama ikonu + launch mark.
// Kullanım (repo kökünden): swift scripts/generate-brand-assets.swift

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let iconURL = root.appendingPathComponent("Inamorata/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png")
let launchDir = root.appendingPathComponent("Inamorata/Resources/Assets.xcassets/LaunchMark.imageset")

try? FileManager.default.createDirectory(at: launchDir, withIntermediateDirectories: true)

let colorSpace = CGColorSpaceCreateDeviceRGB()
let background = CGColor(red: 0.055, green: 0.039, blue: 0.086, alpha: 1)
let champagne = CGColor(red: 0.847, green: 0.773, blue: 0.639, alpha: 1)
let violet = CGColor(red: 0.55, green: 0.36, blue: 0.92, alpha: 1)

func makeContext(size: CGFloat, opaque: Bool) -> CGContext {
    let alpha: CGImageAlphaInfo = opaque ? .noneSkipLast : .premultipliedLast

    guard let context = CGContext(
        data: nil,
        width: Int(size),
        height: Int(size),
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: alpha.rawValue
    ) else {
        fatalError("CGContext oluşturulamadı")
    }

    return context
}

func quatrefoilPath(center: CGPoint, size: CGFloat) -> CGPath {
    let path = CGMutablePath()
    let petalRadius = size * 0.23
    let distance = size * 0.155

    for angle in stride(from: 0.0, to: Double.pi * 2, by: Double.pi / 2) {
        let petalCenter = CGPoint(
            x: center.x + CGFloat(cos(angle)) * distance,
            y: center.y + CGFloat(sin(angle)) * distance
        )
        path.addEllipse(
            in: CGRect(
                x: petalCenter.x - petalRadius,
                y: petalCenter.y - petalRadius,
                width: petalRadius * 2,
                height: petalRadius * 2
            )
        )
    }

    let diamond = size * 0.145
    path.move(to: CGPoint(x: center.x, y: center.y - diamond))
    path.addLine(to: CGPoint(x: center.x + diamond, y: center.y))
    path.addLine(to: CGPoint(x: center.x, y: center.y + diamond))
    path.addLine(to: CGPoint(x: center.x - diamond, y: center.y))
    path.closeSubpath()

    return path
}

func diamondPath(center: CGPoint, radius: CGFloat) -> CGPath {
    let path = CGMutablePath()
    path.move(to: CGPoint(x: center.x, y: center.y - radius))
    path.addLine(to: CGPoint(x: center.x + radius, y: center.y))
    path.addLine(to: CGPoint(x: center.x, y: center.y + radius))
    path.addLine(to: CGPoint(x: center.x - radius, y: center.y))
    path.closeSubpath()
    return path
}

func drawMark(in context: CGContext, canvas: CGFloat, markSize: CGFloat) {
    let center = CGPoint(x: canvas / 2, y: canvas / 2)

    context.saveGState()
    context.setShadow(offset: .zero, blur: canvas * 0.035, color: CGColor(red: 0.55, green: 0.36, blue: 0.92, alpha: 0.35))
    context.addPath(quatrefoilPath(center: center, size: markSize))
    context.setFillColor(champagne)
    context.fillPath()
    context.restoreGState()

    context.addPath(diamondPath(center: center, radius: markSize * 0.105))
    context.setFillColor(background)
    context.fillPath()

    context.setStrokeColor(CGColor(red: 0.847, green: 0.773, blue: 0.639, alpha: 0.32))
    context.setLineWidth(max(1, canvas * 0.003))
    let ringSize = markSize * 1.06
    context.strokeEllipse(
        in: CGRect(
            x: center.x - ringSize / 2,
            y: center.y - ringSize / 2,
            width: ringSize,
            height: ringSize
        )
    )

    context.setStrokeColor(CGColor(red: 0.847, green: 0.773, blue: 0.639, alpha: 0.12))
    context.setLineWidth(max(0.8, canvas * 0.0015))
    let outer = markSize * 1.3
    context.strokeEllipse(
        in: CGRect(
            x: center.x - outer / 2,
            y: center.y - outer / 2,
            width: outer,
            height: outer
        )
    )
}

func writePNG(_ image: CGImage, to url: URL) {
    guard let destination = CGImageDestinationCreateWithURL(
        url as CFURL,
        UTType.png.identifier as CFString,
        1,
        nil
    ) else {
        fatalError("PNG hedefi oluşturulamadı: \(url.path)")
    }

    CGImageDestinationAddImage(destination, image, nil)

    guard CGImageDestinationFinalize(destination) else {
        fatalError("PNG yazılamadı: \(url.path)")
    }
}

// MARK: - Uygulama ikonu (1024, opak)

let iconSize: CGFloat = 1024
let icon = makeContext(size: iconSize, opaque: true)

let gradient = CGGradient(
    colorsSpace: colorSpace,
    colors: [
        CGColor(red: 0.16, green: 0.08, blue: 0.30, alpha: 1),
        CGColor(red: 0.035, green: 0.02, blue: 0.06, alpha: 1)
    ] as CFArray,
    locations: [0, 1]
)!

icon.drawRadialGradient(
    gradient,
    startCenter: CGPoint(x: iconSize * 0.5, y: iconSize * 0.62),
    startRadius: 20,
    endCenter: CGPoint(x: iconSize * 0.5, y: iconSize * 0.5),
    endRadius: iconSize * 0.78,
    options: [.drawsAfterEndLocation]
)

let patternSpacing: CGFloat = 128
let patternPath = CGMutablePath()

for row in 0..<10 {
    for column in 0..<10 {
        let offset = row.isMultiple(of: 2) ? 0 : patternSpacing / 2
        let center = CGPoint(
            x: CGFloat(column) * patternSpacing + offset - patternSpacing / 2,
            y: CGFloat(row) * patternSpacing - patternSpacing / 2
        )
        patternPath.addPath(quatrefoilPath(center: center, size: 36))
    }
}

icon.addPath(patternPath)
icon.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.035))
icon.fillPath()

icon.setFillColor(CGColor(red: 0.55, green: 0.36, blue: 0.92, alpha: 0.12))
icon.fillEllipse(in: CGRect(x: 220, y: 220, width: 584, height: 584))

drawMark(in: icon, canvas: iconSize, markSize: 560)

guard let iconImage = icon.makeImage() else {
    fatalError("İkon görseli oluşturulamadı")
}

writePNG(iconImage, to: iconURL)
print("✓ \(iconURL.path)")

// MARK: - Launch mark (şeffaf)

for scale in [1, 2, 3] {
    let points: CGFloat = 160
    let pixels = points * CGFloat(scale)
    let context = makeContext(size: pixels, opaque: false)
    context.clear(CGRect(x: 0, y: 0, width: pixels, height: pixels))
    drawMark(in: context, canvas: pixels, markSize: pixels * 0.66)

    guard let image = context.makeImage() else {
        fatalError("Launch mark oluşturulamadı")
    }

    let name = scale == 1 ? "LaunchMark.png" : "LaunchMark@\(scale)x.png"
    let url = launchDir.appendingPathComponent(name)
    writePNG(image, to: url)
    print("✓ \(url.path)")
}
