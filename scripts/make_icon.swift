#!/usr/bin/env swift
// NicosSideScreen — draws the app icon with Core Graphics.
//
//   swift scripts/make_icon.swift
//
// Writes every size of MacHost/Resources/AppIcon.iconset, builds
// MacHost/Resources/AppIcon.icns from it with iconutil, and saves a 1024 px
// copy to resources/logo/nicossidescreen-icon.png.
//
// The icon follows Apple's macOS grid: an 824 px "squircle" centred on a
// 1024 px canvas, with the outer margin left for the drop shadow. Inside, an
// abstract display and a tablet share one blue "extended desktop".
// Everything is vector, so each size is drawn sharp instead of downscaled.

import AppKit
import SwiftUI

// MARK: - Palette (dark slate blue, the fork's colours)

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha)
}

let backgroundTop = rgb(0x34465F)
let backgroundBottom = rgb(0x121A27)
let glow = rgb(0x4A7BD8, 0.30)
let bezelTop = rgb(0xF2F5FA)
let bezelBottom = rgb(0xAEBBCD)
let screenTop = rgb(0x4C86EE)
let screenBottom = rgb(0x1F3E8A)

// MARK: - Shapes

/// Apple's icon outline: a rounded square with continuous ("squircle")
/// corners, the same curve SwiftUI uses for `.continuous` rectangles.
func squircle(in rect: CGRect) -> CGPath {
    RoundedRectangle(cornerRadius: rect.width * 0.225, style: .continuous).path(in: rect).cgPath
}

func rounded(_ rect: CGRect, _ radius: CGFloat) -> CGPath {
    CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

func fillGradient(_ ctx: CGContext, _ path: CGPath, top: CGColor, bottom: CGColor, in rect: CGRect) {
    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()
    let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                              colors: [top, bottom] as CFArray, locations: [0, 1])!
    // The context is flipped (y grows downwards), so "top" is minY.
    ctx.drawLinearGradient(gradient, start: CGPoint(x: rect.midX, y: rect.minY),
                           end: CGPoint(x: rect.midX, y: rect.maxY),
                           options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.restoreGState()
}

// MARK: - Drawing (in a 1024 × 1024 space, y downwards)

func drawIcon(_ ctx: CGContext) {
    let body = CGRect(x: 100, y: 100, width: 824, height: 824)
    let bodyPath = squircle(in: body)

    // Drop shadow under the whole tile.
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: 12), blur: 28, color: rgb(0x000000, 0.35))
    ctx.addPath(bodyPath)
    ctx.setFillColor(backgroundBottom)
    ctx.fillPath()
    ctx.restoreGState()

    // Background: slate gradient plus a soft blue glow behind the glyph.
    fillGradient(ctx, bodyPath, top: backgroundTop, bottom: backgroundBottom, in: body)
    ctx.saveGState()
    ctx.addPath(bodyPath)
    ctx.clip()
    let radial = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                            colors: [glow, rgb(0x4A7BD8, 0)] as CFArray, locations: [0, 1])!
    ctx.drawRadialGradient(radial, startCenter: CGPoint(x: 512, y: 470), startRadius: 0,
                           endCenter: CGPoint(x: 512, y: 470), endRadius: 400, options: [])
    ctx.restoreGState()

    // Hairline edge: light along the top, fading out, like Apple's icons.
    ctx.saveGState()
    ctx.addPath(bodyPath)
    ctx.clip()
    ctx.addPath(bodyPath)
    ctx.setLineWidth(4)
    ctx.replacePathWithStrokedPath()
    ctx.clip()
    let edge = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                          colors: [rgb(0xFFFFFF, 0.22), rgb(0xFFFFFF, 0.02)] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(edge, start: CGPoint(x: 512, y: body.minY), end: CGPoint(x: 512, y: body.maxY), options: [])
    ctx.restoreGState()

    // Glyph: a display with a tablet in front of its lower-right corner.
    // Designed at full size here, then scaled down below.
    let display = CGRect(x: 268, y: 318, width: 420, height: 282)
    let neck = CGRect(x: display.midX - 34, y: display.maxY, width: 68, height: 52)
    let foot = CGRect(x: display.midX - 92, y: neck.maxY - 2, width: 184, height: 18)
    let tablet = CGRect(x: 596, y: 448, width: 172, height: 248)
    let gap: CGFloat = 16
    // One gradient across both screens, so they read as one desktop.
    let desktop = display.union(tablet)

    // Scale the glyph around its centre and put that centre in the middle of
    // the tile (a touch high, where the eye expects it). `glyphScale` is the
    // knob for "more or less space around the drawing".
    let glyphScale: CGFloat = 0.9
    let glyphBounds = display.union(foot).union(tablet)
    ctx.saveGState()
    ctx.translateBy(x: 512, y: 506)
    ctx.scaleBy(x: glyphScale, y: glyphScale)
    ctx.translateBy(x: -glyphBounds.midX, y: -glyphBounds.midY)

    // Draw the glyph in its own layer so the gap around the tablet can be cut
    // out of the display and stand, then cast one soft shadow for both.
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: 10), blur: 26, color: rgb(0x050A14, 0.55))
    ctx.beginTransparencyLayer(auxiliaryInfo: nil)

    // Stand
    fillGradient(ctx, rounded(neck, 6), top: rgb(0xB9C5D6), bottom: rgb(0x8F9DB2), in: neck)
    fillGradient(ctx, rounded(foot, 9), top: bezelTop, bottom: bezelBottom, in: foot)
    // Display: light bezel around a blue screen
    fillGradient(ctx, rounded(display, 30), top: bezelTop, bottom: bezelBottom, in: glyphBounds)
    let displayScreen = display.insetBy(dx: 18, dy: 18)
    fillGradient(ctx, rounded(displayScreen, 14), top: screenTop, bottom: screenBottom, in: desktop)

    // Cut the gap, then the tablet
    ctx.saveGState()
    ctx.setBlendMode(.clear)
    ctx.addPath(rounded(tablet.insetBy(dx: -gap, dy: -gap), 30 + gap))
    ctx.fillPath()
    ctx.restoreGState()
    fillGradient(ctx, rounded(tablet, 30), top: bezelTop, bottom: bezelBottom, in: glyphBounds)
    let tabletScreen = tablet.insetBy(dx: 15, dy: 15)
    // The tablet's screen continues the display's gradient: one desktop.
    fillGradient(ctx, rounded(tabletScreen, 16), top: screenTop, bottom: screenBottom, in: desktop)

    ctx.endTransparencyLayer()
    ctx.restoreGState()

    // A faint sheen on both screens.
    for screen in [rounded(displayScreen, 14), rounded(tabletScreen, 16)] {
        ctx.saveGState()
        ctx.addPath(screen)
        ctx.clip()
        let sheen = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                               colors: [rgb(0xFFFFFF, 0.16), rgb(0xFFFFFF, 0)] as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(sheen, start: CGPoint(x: 300, y: 330), end: CGPoint(x: 560, y: 640), options: [])
        ctx.restoreGState()
    }
    ctx.restoreGState() // glyph transform
}

// MARK: - Output

func renderPNG(size: Int, to url: URL) throws {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    guard let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                              space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
        throw NSError(domain: "make_icon", code: 1)
    }
    ctx.interpolationQuality = .high
    ctx.setShouldAntialias(true)
    // Flip to y-down and scale the 1024 design to the requested size.
    ctx.translateBy(x: 0, y: CGFloat(size))
    ctx.scaleBy(x: CGFloat(size) / 1024, y: -CGFloat(size) / 1024)
    drawIcon(ctx)
    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    try rep.representation(using: .png, properties: [:])!.write(to: url)
}

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let iconset = root.appendingPathComponent("MacHost/Resources/AppIcon.iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)

for base in [16, 32, 128, 256, 512] {
    try renderPNG(size: base, to: iconset.appendingPathComponent("icon_\(base)x\(base).png"))
    try renderPNG(size: base * 2, to: iconset.appendingPathComponent("icon_\(base)x\(base)@2x.png"))
}
try renderPNG(size: 1024, to: root.appendingPathComponent("resources/logo/nicossidescreen-icon.png"))

let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset.path, "-o", root.appendingPathComponent("MacHost/Resources/AppIcon.icns").path]
try iconutil.run()
iconutil.waitUntilExit()
print(iconutil.terminationStatus == 0 ? "✓ Icon written" : "✗ iconutil failed")
