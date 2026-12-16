import CoreGraphics
import CoreText
import Foundation
import ImageIO

enum RenderError: Error {
    case allocation
    case unsupported(String)
}

/// A small, offline Canvas command renderer backed by Quartz and Core Text.
/// The immutable game background is retained separately from animated objects.
final class CanvasRenderer {
    private let pixelSize = 720
    private var background: CGImage?
    private var images: [Int: CGImage] = [:]
    private var colors: [String: CGColor] = [:]
    private var fonts: [String: CTFont] = [:]
    private let media = ["mat_felt.jpg", "mat_walnut.jpg", "mat_night.jpg", "mat_metal.jpg",
                         "mat_enamel.jpg", "mat_turf.jpg", "harbor_gun.png", "harbor_guard.png",
                         "dock_concrete.jpg", "dock_blue.jpg", "dock_rust.jpg", "mat_maple.jpg"]

    private struct PaintState {
        var fill: Any = "#000000"
        var stroke: Any = "#000000"
        var alpha: CGFloat = 1
        var font = "16px sans-serif"
        var alignment = "center"
    }

    private func context() throws -> CGContext {
        guard let context = CGContext(data: nil, width: pixelSize, height: pixelSize,
                                      bitsPerComponent: 8, bytesPerRow: pixelSize * 4,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            throw RenderError.allocation
        }
        context.interpolationQuality = .medium
        context.setAllowsAntialiasing(true)
        return context
    }

    func render(base: [[Any]]?, front: [[Any]], crop: [Double]) throws -> CGImage {
        if let base {
            let context = try context()
            prepare(context)
            try replay(base, in: context)
            background = context.makeImage()
        }
        let context = try context()
        if let background {
            context.draw(background, in: CGRect(x: 0, y: 0, width: pixelSize, height: pixelSize))
        }
        prepare(context)
        try replay(front, in: context)
        guard let image = context.makeImage() else { throw RenderError.allocation }
        let bounds = CGRect(x: crop[0] * 2, y: crop[1] * 2, width: crop[2] * 2, height: crop[3] * 2)
        return image.cropping(to: bounds) ?? image
    }

    private func prepare(_ context: CGContext) {
        context.translateBy(x: 0, y: CGFloat(pixelSize))
        context.scaleBy(x: 2, y: -2)
        context.setLineCap(.round)
        context.setLineJoin(.round)
    }

    private func color(_ string: String) -> CGColor {
        if let cached = colors[string] { return cached }
        let result: CGColor
        if string.hasPrefix("#") {
            var hex = String(string.dropFirst())
            if hex.count == 3 { hex = hex.map { "\($0)\($0)" }.joined() }
            let value = UInt64(hex, radix: 16) ?? 0
            result = CGColor(red: CGFloat((value >> 16) & 255) / 255,
                             green: CGFloat((value >> 8) & 255) / 255,
                             blue: CGFloat(value & 255) / 255, alpha: 1)
        } else {
            let components = string.split(whereSeparator: { "(),".contains($0) })
                .dropFirst().compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
            result = CGColor(red: CGFloat(components.first ?? 0) / 255,
                             green: CGFloat(components.count > 1 ? components[1] : 0) / 255,
                             blue: CGFloat(components.count > 2 ? components[2] : 0) / 255,
                             alpha: CGFloat(components.count > 3 ? components[3] : 1))
        }
        // Wall shading varies with distance. Bound this cache during long matches.
        if colors.count > 2048 { colors.removeAll(keepingCapacity: true) }
        colors[string] = result
        return result
    }

    private func paint(_ style: Any, path: CGPath, in context: CGContext) {
        if let value = style as? String {
            context.addPath(path)
            context.setFillColor(color(value))
            context.fillPath()
            return
        }
        guard let gradient = style as? [String: Any],
              let args = gradient["args"] as? [Double],
              let stops = gradient["stops"] as? [[Any]] else { return }
        let shades = stops.compactMap { ($0.last as? String).map(color) }
        let locations = stops.compactMap { ($0.first as? NSNumber).map { CGFloat($0.doubleValue) } }
        guard shades.count == locations.count,
              let value = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                     colors: shades as CFArray, locations: locations) else { return }
        context.saveGState()
        context.addPath(path)
        context.clip()
        if gradient["type"] as? String == "radial", args.count == 6 {
            context.drawRadialGradient(value, startCenter: CGPoint(x: args[0], y: args[1]),
                                       startRadius: args[2], endCenter: CGPoint(x: args[3], y: args[4]),
                                       endRadius: args[5], options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        } else if args.count == 4 {
            context.drawLinearGradient(value, start: CGPoint(x: args[0], y: args[1]),
                                       end: CGPoint(x: args[2], y: args[3]),
                                       options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        }
        context.restoreGState()
    }

    private func font(_ description: String) -> CTFont {
        if let font = fonts[description] { return font }
        let size = description.split(separator: " ")
            .first(where: { $0.hasSuffix("px") }).flatMap { Double($0.dropLast(2)) } ?? 16
        let name = description.contains("bold") ? ".AppleSystemUIFontBold" : ".AppleSystemUIFont"
        let result = CTFontCreateWithName(name as CFString, size, nil)
        fonts[description] = result
        return result
    }

    private func text(_ string: String, at point: CGPoint, state: PaintState, in context: CGContext) {
        let textColor = color(state.fill as? String ?? "#fff2d6")
        let attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): font(state.font),
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): textColor
        ]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: string, attributes: attributes))
        var ascent: CGFloat = 0
        var descent: CGFloat = 0
        let width = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, nil))
        let offset = state.alignment == "left" ? 0 : state.alignment == "right" ? width : width / 2
        context.saveGState()
        context.translateBy(x: point.x - offset, y: point.y + (ascent - descent) / 2)
        context.scaleBy(x: 1, y: -1)
        context.textPosition = .zero
        CTLineDraw(line, context)
        context.restoreGState()
    }

    private func image(_ index: Int) -> CGImage? {
        if let image = images[index] { return image }
        guard media.indices.contains(index),
              let url = Bundle.main.url(forResource: media[index], withExtension: nil),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        images[index] = image
        return image
    }

    private func replay(_ commands: [[Any]], in context: CGContext) throws {
        var state = PaintState()
        var saved: [PaintState] = []
        var path = CGMutablePath()
        for command in commands {
            guard let op = command.first as? String else { continue }
            func value(_ index: Int) -> CGFloat { CGFloat((command[index] as? NSNumber)?.doubleValue ?? 0) }
            func point(_ index: Int) -> CGPoint { CGPoint(x: value(index), y: value(index + 1)) }
            func rect(_ index: Int) -> CGRect {
                CGRect(x: value(index), y: value(index + 1), width: value(index + 2), height: value(index + 3))
            }
            switch op {
            case "save": context.saveGState(); saved.append(state)
            case "restore":
                if let previous = saved.popLast() { context.restoreGState(); state = previous }
            case "begin": path = CGMutablePath()
            case "close": path.closeSubpath()
            case "move": path.move(to: point(1))
            case "line": path.addLine(to: point(1))
            case "quad": path.addQuadCurve(to: point(3), control: point(1))
            case "rect": path.addRect(rect(1))
            case "arc":
                path.addArc(center: point(1), radius: value(3), startAngle: value(4), endAngle: value(5),
                            clockwise: command[6] as? Bool ?? false)
            case "ellipse":
                let transform = CGAffineTransform(translationX: value(1), y: value(2)).rotated(by: value(5))
                path.addEllipse(in: CGRect(x: -value(3), y: -value(4), width: value(3) * 2, height: value(4) * 2),
                                transform: transform)
            case "translate": context.translateBy(x: value(1), y: value(2))
            case "rotate": context.rotate(by: value(1))
            case "scale": context.scaleBy(x: value(1), y: value(2))
            case "clip": context.addPath(path); context.clip()
            case "fillStyle": state.fill = command[1]
            case "strokeStyle": state.stroke = command[1]
            case "globalAlpha": state.alpha = value(1); context.setAlpha(state.alpha)
            case "font": state.font = command[1] as? String ?? state.font
            case "textAlign": state.alignment = command[1] as? String ?? "center"
            case "textBaseline": break
            case "lineWidth": context.setLineWidth(value(1))
            case "dash":
                context.setLineDash(phase: 0, lengths: (command[1] as? [Double] ?? []).map { CGFloat($0) })
            case "fill": paint(state.fill, path: path, in: context)
            case "fillRect": paint(state.fill, path: CGPath(rect: rect(1), transform: nil), in: context)
            case "stroke":
                context.addPath(path)
                context.setStrokeColor(color(state.stroke as? String ?? "#fff2d6"))
                context.strokePath()
            case "text": text(command[1] as? String ?? "", at: point(2), state: state, in: context)
            case "image":
                guard let image = image(Int(value(1))) else { continue }
                context.saveGState()
                context.setAlpha(state.alpha * value(6))
                let vertices = command[7] as? [Double] ?? []
                if vertices.count >= 4 {
                    context.beginPath()
                    context.move(to: CGPoint(x: vertices[0], y: vertices[1]))
                    for i in stride(from: 2, to: vertices.count - 1, by: 2) {
                        context.addLine(to: CGPoint(x: vertices[i], y: vertices[i + 1]))
                    }
                    context.closePath()
                    context.clip()
                }
                let sourceWidth = value(9)
                let selected = sourceWidth > 0 ? image.cropping(to: CGRect(x: value(8), y: 0,
                                                                           width: sourceWidth, height: value(10))) : image
                if let selected {
                    let destination = rect(2)
                    context.translateBy(x: destination.minX, y: destination.maxY)
                    context.scaleBy(x: 1, y: -1)
                    context.draw(selected, in: CGRect(origin: .zero, size: destination.size))
                }
                context.restoreGState()
            default: throw RenderError.unsupported(op)
            }
        }
        while saved.popLast() != nil { context.restoreGState() }
    }
}
