import AppKit

enum OverlayDisplayMode {
    case lowBattery
    case criticalBattery
    case chargeReminder
}

final class OverlayView: NSView {
    var percentage: Int = 10 {
        didSet {
            needsDisplay = true
            updateAccessibilityMetadata()
        }
    }

    var timeRemainingText: String? {
        didSet {
            needsDisplay = true
            updateAccessibilityMetadata()
        }
    }

    var isTest: Bool = false {
        didSet {
            needsDisplay = true
            updateAccessibilityMetadata()
        }
    }

    var pulseEnabled: Bool = true {
        didSet { needsDisplay = true }
    }

    var pulseValue: CGFloat = 0 {
        didSet { needsDisplay = true }
    }

    var pulseIntensity: CGFloat = 1 {
        didSet { needsDisplay = true }
    }

    var displayMode: OverlayDisplayMode = .lowBattery {
        didSet {
            needsDisplay = true
            updateAccessibilityMetadata()
        }
    }

    var festiveAccentsEnabled: Bool = false {
        didSet {
            needsDisplay = true
            updateAccessibilityMetadata()
        }
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setAccessibilityElement(true)
        setAccessibilityRole(.group)
        updateAccessibilityMetadata()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setAccessibilityElement(true)
        setAccessibilityRole(.group)
        updateAccessibilityMetadata()
    }

    override var isFlipped: Bool {
        true
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        clearPreviousFrame()
        drawAccentWash(in: bounds)
        drawAccentVignette(in: bounds)
        if festiveAccentsEnabled, displayMode != .chargeReminder {
            drawFrozenAtmosphere(in: bounds)
        }
        drawWarningCard(in: bounds)
    }

    private func clearPreviousFrame() {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        context.saveGState()
        context.setBlendMode(.copy)
        context.setFillColor(NSColor.clear.cgColor)
        context.fill(bounds)
        context.restoreGState()
    }

    private func drawAccentWash(in rect: NSRect) {
        let pulse = pulseEnabled ? pulseValue : 1
        var baseAlpha: CGFloat
        var pulseAlpha: CGFloat

        switch displayMode {
        case .criticalBattery:
            baseAlpha = isTest ? 0.14 : 0.12
            pulseAlpha = 0.16
        case .chargeReminder:
            baseAlpha = 0.07
            pulseAlpha = 0.07
        case .lowBattery:
            baseAlpha = isTest ? 0.12 : 0.085
            pulseAlpha = 0.11
        }
        if isFrozenWarning {
            baseAlpha += 0.035
            pulseAlpha += 0.045
        }

        accentColor.withAlphaComponent((baseAlpha + (pulseAlpha * pulse)) * effectivePulseIntensity).setFill()
        rect.fill()
    }

    private func drawAccentVignette(in rect: NSRect) {
        let pulse = pulseEnabled ? pulseValue : 1
        let maxSteps = displayMode == .chargeReminder ? 24 : 34

        for step in 0..<maxSteps {
            let progress = CGFloat(step) / CGFloat(maxSteps)
            let alpha = (0.50 + (0.22 * pulse)) * pow(1 - progress, 2.0) * effectivePulseIntensity
            let inset = progress * min(rect.width, rect.height) * 0.14
            let strokeRect = rect.insetBy(dx: inset, dy: inset)
            let path = NSBezierPath(roundedRect: strokeRect, xRadius: 26, yRadius: 26)
            path.lineWidth = 2.1
            accentColor.withAlphaComponent(alpha * 0.13).setStroke()
            path.stroke()
        }

        let edgePath = NSBezierPath(roundedRect: rect.insetBy(dx: 8, dy: 8), xRadius: 24, yRadius: 24)
        edgePath.lineWidth = displayMode == .criticalBattery ? 5 : 4
        accentColor.withAlphaComponent((0.18 + (0.14 * pulse)) * effectivePulseIntensity).setStroke()
        edgePath.stroke()
    }

    private func drawWarningCard(in rect: NSRect) {
        let pulse = pulseEnabled ? pulseValue : 1
        let preferredCardWidth: CGFloat
        if isFrozenWarning {
            preferredCardWidth = min(max(rect.width * 0.34, 520), 620)
        } else {
            preferredCardWidth = min(
                max(rect.width * 0.30, displayMode == .chargeReminder ? 430 : 470),
                displayMode == .chargeReminder ? 520 : 560
            )
        }
        let cardWidth = min(preferredCardWidth, max(280, rect.width - 32))
        let cardHeight: CGFloat = isFrozenWarning ? 150 : 132
        let cardRect = NSRect(
            x: rect.midX - (cardWidth / 2),
            y: rect.midY - (cardHeight / 2),
            width: cardWidth,
            height: cardHeight
        )

        let shadow = NSShadow()
        shadow.shadowBlurRadius = 24 + ((pulse * 20) * effectivePulseIntensity) + (isFrozenWarning ? 18 : 0)
        shadow.shadowOffset = .zero
        shadow.shadowColor = accentColor.withAlphaComponent((0.28 + (pulse * 0.20)) * effectivePulseIntensity)

        NSGraphicsContext.saveGraphicsState()
        shadow.set()
        let cardPath = NSBezierPath(roundedRect: cardRect, xRadius: 32, yRadius: 32)
        cardBackgroundColor.setFill()
        cardPath.fill()
        NSGraphicsContext.restoreGraphicsState()

        let outline = NSBezierPath(roundedRect: cardRect, xRadius: 32, yRadius: 32)
        outline.lineWidth = NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast ? 3 : 1.8
        let outlineAlpha: CGFloat = NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast ? 1 : 0.60 + (pulse * 0.26)
        accentColor.withAlphaComponent(outlineAlpha).setStroke()
        outline.stroke()

        if festiveAccentsEnabled {
            if isFrozenWarning {
                drawFrozenCardGloss(in: cardRect, pulse: pulse)
            }
            drawFestiveAccents(around: cardRect, pulse: pulse)
        }
        drawWarningIcon(in: cardRect, pulse: pulse)
        drawWarningText(in: cardRect)
    }

    private func drawFrozenAtmosphere(in rect: NSRect) {
        let pulse = pulseEnabled ? pulseValue : 1
        let fogColor = NSColor(calibratedRed: 0.76, green: 0.95, blue: 1.0, alpha: 1)
        let fogClouds: [(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat, alpha: CGFloat)] = [
            (0.19, 0.25, 0.38, 0.20, 0.012),
            (0.78, 0.30, 0.42, 0.22, 0.011),
            (0.29, 0.75, 0.45, 0.24, 0.010),
            (0.73, 0.73, 0.38, 0.19, 0.012),
        ]

        for (cloudIndex, cloud) in fogClouds.enumerated() {
            let driftPhase = (pulse * .pi * 2) + (CGFloat(cloudIndex) * 1.35)
            let driftX = sin(driftPhase) * 22
            let driftY = cos(driftPhase * 0.72) * 9
            let cloudRect = NSRect(
                x: (rect.width * cloud.x) - (rect.width * cloud.width / 2) + driftX,
                y: (rect.height * cloud.y) - (rect.height * cloud.height / 2) + driftY,
                width: rect.width * cloud.width,
                height: rect.height * cloud.height
            )
            for layer in 0..<18 {
                let progress = CGFloat(layer) / 18
                let insetX = cloudRect.width * progress * 0.38
                let insetY = cloudRect.height * progress * 0.38
                let alpha = cloud.alpha * (0.72 + (pulse * 0.28)) * (1 - (progress * 0.42))
                fogColor.withAlphaComponent(alpha).setFill()
                NSBezierPath(ovalIn: cloudRect.insetBy(dx: insetX, dy: insetY)).fill()
            }
        }

        let flakes: [(x: CGFloat, y: CGFloat, size: CGFloat, alpha: CGFloat)] = [
            (0.07, 0.17, 25, 0.38), (0.16, 0.57, 14, 0.28),
            (0.11, 0.84, 19, 0.34), (0.25, 0.30, 12, 0.24),
            (0.35, 0.14, 18, 0.32), (0.43, 0.81, 13, 0.24),
            (0.56, 0.18, 14, 0.26), (0.62, 0.86, 21, 0.36),
            (0.73, 0.16, 12, 0.24), (0.82, 0.49, 17, 0.31),
            (0.91, 0.21, 24, 0.37), (0.88, 0.78, 15, 0.29),
            (0.51, 0.67, 11, 0.22), (0.28, 0.88, 12, 0.25),
        ]
        for (flakeIndex, flake) in flakes.enumerated() {
            let driftPhase = (pulse * .pi * 2) + (CGFloat(flakeIndex) * 0.83)
            let driftX = sin(driftPhase) * (3 + CGFloat(flakeIndex % 4))
            let driftY = cos(driftPhase * 0.78) * (4 + CGFloat(flakeIndex % 3))
            drawText(
                "❄︎",
                at: NSPoint(
                    x: (rect.width * flake.x) + driftX,
                    y: (rect.height * flake.y) + driftY
                ),
                font: .systemFont(ofSize: flake.size, weight: .medium),
                color: fogColor.withAlphaComponent(flake.alpha + (pulse * 0.08))
            )
        }

        let edgeFrost = NSBezierPath()
        let spikeCount = 24
        for index in 0..<spikeCount {
            let progress = (CGFloat(index) + 0.5) / CGFloat(spikeCount)
            let x = rect.width * progress
            let halfWidth = max(6, rect.width / CGFloat(spikeCount) * 0.28)
            let depth: CGFloat = 12 + CGFloat(index % 4) * 5
            edgeFrost.move(to: NSPoint(x: x - halfWidth, y: 9))
            edgeFrost.line(to: NSPoint(x: x, y: 9 + depth))
            edgeFrost.line(to: NSPoint(x: x + halfWidth, y: 9))
            edgeFrost.move(to: NSPoint(x: x - halfWidth, y: rect.maxY - 9))
            edgeFrost.line(to: NSPoint(x: x, y: rect.maxY - 9 - depth))
            edgeFrost.line(to: NSPoint(x: x + halfWidth, y: rect.maxY - 9))
        }
        edgeFrost.lineWidth = 1.2
        fogColor.withAlphaComponent(0.26 + (pulse * 0.12)).setStroke()
        edgeFrost.stroke()
        drawPerimeterGarland(in: rect, pulse: pulse)
    }

    private func drawPerimeterGarland(in rect: NSRect, pulse: CGFloat) {
        let stringColor = NSColor(calibratedRed: 0.02, green: 0.20, blue: 0.34, alpha: 1)
        let iceBlue = NSColor(calibratedRed: 0.18, green: 0.72, blue: 1.0, alpha: 1)
        let frostBlue = NSColor(calibratedRed: 0.62, green: 0.94, blue: 1.0, alpha: 1)
        let warmGold = NSColor(calibratedRed: 1.0, green: 0.78, blue: 0.28, alpha: 1)
        let lightColors: [NSColor] = [iceBlue, .white, frostBlue, warmGold]

        let topString = NSBezierPath()
        let bottomString = NSBezierPath()
        let samples = 96
        for sample in 0...samples {
            let progress = CGFloat(sample) / CGFloat(samples)
            let x = 20 + ((rect.width - 40) * progress)
            let topY = 24 + ((1 - cos(progress * .pi * 8)) * 11)
            let bottomY = rect.maxY - 24 - ((1 - cos(progress * .pi * 6)) * 9)
            if sample == 0 {
                topString.move(to: NSPoint(x: x, y: topY))
                bottomString.move(to: NSPoint(x: x, y: bottomY))
            } else {
                topString.line(to: NSPoint(x: x, y: topY))
                bottomString.line(to: NSPoint(x: x, y: bottomY))
            }
        }
        stringColor.withAlphaComponent(0.82).setStroke()
        topString.lineWidth = 2.2
        bottomString.lineWidth = 1.8
        topString.stroke()
        bottomString.stroke()

        let sideString = NSBezierPath()
        let sideSamples = 64
        for isRight in [false, true] {
            for sample in 0...sideSamples {
                let progress = CGFloat(sample) / CGFloat(sideSamples)
                let y = 52 + ((rect.height - 104) * progress)
                let curl = (1 - cos(progress * .pi * 6)) * 7
                let x = isRight ? rect.maxX - 24 - curl : 24 + curl
                if sample == 0 {
                    sideString.move(to: NSPoint(x: x, y: y))
                } else {
                    sideString.line(to: NSPoint(x: x, y: y))
                }
            }
        }
        sideString.lineWidth = 1.8
        sideString.stroke()

        for index in 0..<32 {
            let progress = CGFloat(index) / 31
            let x = 26 + ((rect.width - 52) * progress)
            let y = 24 + ((1 - cos(progress * .pi * 8)) * 11)
            let twinkle = 0.28 + (0.72 * ((sin((pulse * .pi * 2) + (CGFloat(index) * 0.74)) + 1) / 2))
            drawFestiveBulb(at: NSPoint(x: x, y: y), color: lightColors[index % lightColors.count], pulse: twinkle, large: true)
        }
        for index in 0..<24 {
            let progress = CGFloat(index) / 23
            let x = 28 + ((rect.width - 56) * progress)
            let y = rect.maxY - 24 - ((1 - cos(progress * .pi * 6)) * 9)
            let twinkle = 0.30 + (0.70 * ((sin((pulse * .pi * 2) + (CGFloat(index) * 0.91)) + 1) / 2))
            drawFestiveBulb(at: NSPoint(x: x, y: y), color: lightColors[(index + 2) % lightColors.count], pulse: twinkle, large: false)
        }
        for isRight in [false, true] {
            for index in 0..<11 {
                let progress = CGFloat(index) / 10
                let y = 64 + ((rect.height - 128) * progress)
                let curl = (1 - cos(progress * .pi * 6)) * 7
                let x = isRight ? rect.maxX - 24 - curl : 24 + curl
                let offset = isRight ? 1 : 0
                let phaseOffset = isRight ? CGFloat.pi : 0
                let twinkle = 0.32 + (0.68 * ((sin((pulse * .pi * 2) + (CGFloat(index) * 1.07) + phaseOffset) + 1) / 2))
                drawFestiveBulb(at: NSPoint(x: x, y: y), color: lightColors[(index + offset) % lightColors.count], pulse: twinkle, large: false)
            }
        }
    }

    private func drawFestiveBulb(at point: NSPoint, color: NSColor, pulse: CGFloat, large: Bool) {
        let diameter: CGFloat = (large ? 7.4 : 6.2) + (pulse * 1.6)
        let glowDiameter = diameter * 3.2
        color.withAlphaComponent(0.11 + (pulse * 0.08)).setFill()
        NSBezierPath(
            ovalIn: NSRect(
                x: point.x - (glowDiameter / 2),
                y: point.y - (glowDiameter / 2),
                width: glowDiameter,
                height: glowDiameter
            )
        ).fill()
        color.withAlphaComponent(0.88 + (pulse * 0.10)).setFill()
        NSBezierPath(
            ovalIn: NSRect(
                x: point.x - (diameter / 2),
                y: point.y - (diameter / 2),
                width: diameter,
                height: diameter
            )
        ).fill()
    }

    private func drawFrozenCardGloss(in cardRect: NSRect, pulse: CGFloat) {
        let glossRect = NSRect(
            x: cardRect.minX + 18,
            y: cardRect.minY + 13,
            width: cardRect.width - 36,
            height: 34
        )
        NSColor.white.withAlphaComponent(0.035 + (pulse * 0.025)).setFill()
        NSBezierPath(roundedRect: glossRect, xRadius: 16, yRadius: 16).fill()

        let shine = NSBezierPath()
        shine.move(to: NSPoint(x: cardRect.minX + 42, y: cardRect.minY + 16))
        shine.curve(
            to: NSPoint(x: cardRect.maxX - 42, y: cardRect.minY + 16),
            controlPoint1: NSPoint(x: cardRect.midX - 100, y: cardRect.minY + 7),
            controlPoint2: NSPoint(x: cardRect.midX + 100, y: cardRect.minY + 7)
        )
        shine.lineWidth = 1.3
        NSColor.white.withAlphaComponent(0.20 + (pulse * 0.12)).setStroke()
        shine.stroke()
    }

    private func drawFestiveAccents(around cardRect: NSRect, pulse: CGFloat) {
        let iceBlue = NSColor(calibratedRed: 0.22, green: 0.72, blue: 1.0, alpha: 1)
        let frostBlue = NSColor(calibratedRed: 0.58, green: 0.90, blue: 1.0, alpha: 1)

        let garland = NSBezierPath()
        garland.move(to: NSPoint(x: cardRect.minX + 24, y: cardRect.minY + 9))
        garland.curve(
            to: NSPoint(x: cardRect.maxX - 24, y: cardRect.minY + 9),
            controlPoint1: NSPoint(x: cardRect.midX - 82, y: cardRect.minY + 18),
            controlPoint2: NSPoint(x: cardRect.midX + 82, y: cardRect.minY + 18)
        )
        garland.lineWidth = 1.4
        iceBlue.withAlphaComponent(0.62).setStroke()
        garland.stroke()

        let warmGold = NSColor(calibratedRed: 1.0, green: 0.78, blue: 0.28, alpha: 1)
        let lightColors: [NSColor] = [iceBlue, frostBlue, .white, warmGold]
        let lightCount = 19
        for index in 0..<lightCount {
            let progress = CGFloat(index) / CGFloat(lightCount - 1)
            let x = cardRect.minX + 27 + ((cardRect.width - 54) * progress)
            let curve = sin(progress * .pi)
            let y = cardRect.minY + 8 + (curve * 7)
            let diameter: CGFloat = 5.2 + (pulse * 1.5)
            let lightRect = NSRect(
                x: x - (diameter / 2),
                y: y - (diameter / 2),
                width: diameter,
                height: diameter
            )
            let color = lightColors[index % lightColors.count]
            let twinkle = 0.30 + (0.70 * ((sin((pulse * .pi * 2) + (CGFloat(index) * 0.88)) + 1) / 2))
            color.withAlphaComponent(0.10 + (twinkle * 0.12)).setFill()
            NSBezierPath(ovalIn: lightRect.insetBy(dx: -diameter, dy: -diameter)).fill()
            color.withAlphaComponent(0.78 + (twinkle * 0.20)).setFill()
            NSBezierPath(ovalIn: lightRect).fill()
        }

        let frostCrown = NSBezierPath()
        let crystalCount = 14
        for index in 0..<crystalCount {
            let progress = CGFloat(index) / CGFloat(crystalCount - 1)
            let x = cardRect.minX + 42 + ((cardRect.width - 84) * progress)
            let depth: CGFloat = index.isMultiple(of: 2) ? 13 : 7
            frostCrown.move(to: NSPoint(x: x - 4, y: cardRect.minY + 1))
            frostCrown.line(to: NSPoint(x: x, y: cardRect.minY + depth))
            frostCrown.line(to: NSPoint(x: x + 4, y: cardRect.minY + 1))
        }
        frostCrown.lineWidth = 1.15
        frostBlue.withAlphaComponent(0.42 + (pulse * 0.18)).setStroke()
        frostCrown.stroke()

        let lowerFrost = NSBezierPath()
        for index in 0..<crystalCount {
            let progress = CGFloat(index) / CGFloat(crystalCount - 1)
            let x = cardRect.minX + 42 + ((cardRect.width - 84) * progress)
            let depth: CGFloat = index.isMultiple(of: 3) ? 9 : 5
            lowerFrost.move(to: NSPoint(x: x - 3, y: cardRect.maxY - 1))
            lowerFrost.line(to: NSPoint(x: x, y: cardRect.maxY - depth))
            lowerFrost.line(to: NSPoint(x: x + 3, y: cardRect.maxY - 1))
        }
        lowerFrost.lineWidth = 1.0
        iceBlue.withAlphaComponent(0.30 + (pulse * 0.16)).setStroke()
        lowerFrost.stroke()

        let snowflakeColor = frostBlue.withAlphaComponent(0.76 + (pulse * 0.18))
        drawText(
            "❄︎",
            at: NSPoint(x: cardRect.minX - 40, y: cardRect.midY - 14),
            font: .systemFont(ofSize: 28, weight: .semibold),
            color: snowflakeColor
        )
        drawText(
            "❄︎",
            at: NSPoint(x: cardRect.maxX + 11, y: cardRect.midY - 14),
            font: .systemFont(ofSize: 28, weight: .semibold),
            color: iceBlue.withAlphaComponent(0.84)
        )
        drawText(
            "❄︎",
            at: NSPoint(x: cardRect.minX + 52, y: cardRect.minY - 25),
            font: .systemFont(ofSize: 16, weight: .medium),
            color: NSColor.white.withAlphaComponent(0.72)
        )
        drawText(
            "❄︎",
            at: NSPoint(x: cardRect.maxX - 70, y: cardRect.minY - 24),
            font: .systemFont(ofSize: 17, weight: .medium),
            color: frostBlue.withAlphaComponent(0.78)
        )
        drawText(
            "❄︎",
            at: NSPoint(x: cardRect.minX + 8, y: cardRect.maxY + 6),
            font: .systemFont(ofSize: 20, weight: .semibold),
            color: iceBlue.withAlphaComponent(0.70)
        )
        drawText(
            "❄︎",
            at: NSPoint(x: cardRect.maxX - 28, y: cardRect.maxY + 5),
            font: .systemFont(ofSize: 22, weight: .semibold),
            color: NSColor.white.withAlphaComponent(0.74)
        )
    }

    private func drawWarningIcon(in cardRect: NSRect, pulse: CGFloat) {
        let badgeRect = NSRect(x: cardRect.minX + 28, y: cardRect.midY - 34, width: 76, height: 68)
        let badge = NSBezierPath(roundedRect: badgeRect, xRadius: 20, yRadius: 20)
        accentColor.withAlphaComponent(0.12 + (pulse * 0.05)).setFill()
        badge.fill()
        badge.lineWidth = 1.5
        accentColor.withAlphaComponent(0.58).setStroke()
        badge.stroke()

        let innerGlow = NSBezierPath(roundedRect: badgeRect.insetBy(dx: 8, dy: 8), xRadius: 15, yRadius: 15)
        innerGlow.lineWidth = 1.2
        accentColor.withAlphaComponent(0.22).setStroke()
        innerGlow.stroke()

        drawBatteryGlyph(
            in: NSRect(x: badgeRect.minX + 16, y: badgeRect.midY - 12, width: 42, height: 24),
            color: accentColor,
            fillFraction: displayMode == .chargeReminder ? CGFloat(percentage) / 100.0 : 0.24
        )
    }

    private func drawBatteryGlyph(in rect: NSRect, color: NSColor, fillFraction: CGFloat) {
        let bodyRect = NSRect(x: rect.minX, y: rect.midY - rect.height * 0.36, width: rect.width * 0.82, height: rect.height * 0.72)
        let body = NSBezierPath(roundedRect: bodyRect, xRadius: rect.height * 0.18, yRadius: rect.height * 0.18)
        body.lineWidth = max(2.0, rect.height * 0.12)
        color.setStroke()
        body.stroke()

        let nub = NSBezierPath(roundedRect: NSRect(x: bodyRect.maxX + rect.width * 0.07, y: bodyRect.midY - bodyRect.height * 0.22, width: rect.width * 0.09, height: bodyRect.height * 0.44), xRadius: 2, yRadius: 2)
        color.setFill()
        nub.fill()

        let innerWidth = max(3, bodyRect.width - 10)
        let fillWidth = min(innerWidth, max(innerWidth * 0.16, innerWidth * fillFraction))
        let fill = NSBezierPath(roundedRect: NSRect(x: bodyRect.minX + 5, y: bodyRect.minY + 5, width: fillWidth, height: max(3, bodyRect.height - 10)), xRadius: 3, yRadius: 3)
        color.withAlphaComponent(0.72).setFill()
        fill.fill()
    }

    private func drawWarningText(in cardRect: NSRect) {
        let eyebrow: String
        let title: String
        let subtitle: String

        switch displayMode {
        case .chargeReminder:
            if percentage >= 100 {
                eyebrow = festiveAccentsEnabled ? "FESTIVE CHARGING COMPLETE" : "CHARGING COMPLETE"
                title = "Fully charged"
                subtitle = "Your Mac is ready to go."
            } else {
                eyebrow = festiveAccentsEnabled ? "FESTIVE CHARGE MILESTONE" : "CHARGE MILESTONE"
                title = "Battery reached \(percentage)%"
                subtitle = "You can unplug now, or keep charging."
            }
        case .criticalBattery:
            eyebrow = isTest
                ? (festiveAccentsEnabled ? "FESTIVE PREVIEW" : "PREVIEW MODE")
                : "CRITICAL BATTERY"
            title = "\(percentage)% battery left"
            subtitle = timeRemainingText ?? "Plug in now. Your Mac may shut down soon."
        case .lowBattery:
            eyebrow = isTest
                ? (festiveAccentsEnabled ? "FESTIVE PREVIEW" : "PREVIEW MODE")
                : (festiveAccentsEnabled ? "FESTIVE LOW BATTERY" : "LOW BATTERY WARNING")
            title = "\(percentage)% battery left"
            subtitle = isTest
                ? "This preview stops automatically after a few seconds."
                : (timeRemainingText ?? "Connect your charger to dismiss this alert.")
        }

        let textOriginX = cardRect.minX + (cardRect.width < 420 ? 104 : 124)
        let textRightInset: CGFloat = 28
        let textWidth = max(120, cardRect.maxX - textOriginX - textRightInset)
        let titleFont = fittedSystemFont(
            for: title,
            size: 31,
            minimumSize: 23,
            weight: .black,
            maximumWidth: textWidth
        )
        let subtitleFont = fittedSystemFont(
            for: subtitle,
            size: 14,
            minimumSize: 12,
            weight: .medium,
            maximumWidth: textWidth - 2
        )
        let verticalOffset: CGFloat = isFrozenWarning ? 9 : 0

        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(
            rect: NSRect(
                x: textOriginX,
                y: cardRect.minY + 10,
                width: textWidth,
                height: cardRect.height - 20
            )
        ).addClip()

        drawText(
            eyebrow,
            at: NSPoint(x: textOriginX, y: cardRect.minY + 25 + verticalOffset),
            font: .systemFont(ofSize: 11, weight: .black),
            color: accentColor.withAlphaComponent(0.78),
            kern: 1.0
        )
        drawText(
            title,
            at: NSPoint(x: textOriginX, y: cardRect.minY + 47 + verticalOffset),
            font: titleFont,
            color: accentColor
        )
        drawText(
            subtitle,
            at: NSPoint(x: textOriginX + 2, y: cardRect.minY + 88 + verticalOffset),
            font: subtitleFont,
            color: NSColor.white.withAlphaComponent(0.68)
        )
        NSGraphicsContext.restoreGraphicsState()
    }

    private func drawText(
        _ text: String,
        at point: NSPoint,
        font: NSFont,
        color: NSColor,
        kern: CGFloat = 0
    ) {
        NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: color,
                .kern: kern
            ]
        ).draw(at: point)
    }

    private func fittedSystemFont(
        for text: String,
        size: CGFloat,
        minimumSize: CGFloat,
        weight: NSFont.Weight,
        maximumWidth: CGFloat
    ) -> NSFont {
        let font = NSFont.systemFont(ofSize: size, weight: weight)
        let width = NSAttributedString(string: text, attributes: [.font: font]).size().width
        guard width > maximumWidth, width > 0 else { return font }
        let fittedSize = max(minimumSize, floor(size * maximumWidth / width))
        return NSFont.systemFont(ofSize: fittedSize, weight: weight)
    }

    private var accentColor: NSColor {
        switch displayMode {
        case .chargeReminder:
            return .systemGreen
        case .criticalBattery, .lowBattery:
            if festiveAccentsEnabled {
                return NSColor(calibratedRed: 0.22, green: 0.72, blue: 1.0, alpha: 1)
            }
            return .systemRed
        }
    }

    private var cardBackgroundColor: NSColor {
        switch displayMode {
        case .chargeReminder:
            return NSColor(calibratedRed: 0.035, green: 0.13, blue: 0.075, alpha: 0.95)
        case .criticalBattery, .lowBattery:
            if festiveAccentsEnabled {
                return NSColor(calibratedRed: 0.018, green: 0.065, blue: 0.13, alpha: 0.96)
            }
            return NSColor(calibratedWhite: 0.075, alpha: 0.95)
        }
    }

    private var effectivePulseIntensity: CGFloat {
        switch displayMode {
        case .criticalBattery:
            return min(pulseIntensity * 1.25, 1.9)
        case .chargeReminder:
            return min(pulseIntensity * 0.72, 1.0)
        case .lowBattery:
            return pulseIntensity
        }
    }

    private var isFrozenWarning: Bool {
        festiveAccentsEnabled && displayMode != .chargeReminder
    }

    private func updateAccessibilityMetadata() {
        var label: String
        let detail: String
        switch displayMode {
        case .chargeReminder:
            label = percentage >= 100 ? "Charging complete" : "Charging reminder"
            detail = percentage >= 100
                ? "Battery is fully charged. Your Mac is ready to go."
                : "Battery reached \(percentage) percent. You can unplug now or keep charging."
        case .criticalBattery:
            label = isTest ? "Critical battery preview" : "Critical battery warning"
            detail = "\(percentage) percent battery remaining. \(timeRemainingText ?? "Plug in your charger now.")"
        case .lowBattery:
            label = isTest ? "Low battery preview" : "Low battery warning"
            detail = "\(percentage) percent battery remaining. \(timeRemainingText ?? "Connect your charger.")"
        }
        if festiveAccentsEnabled {
            label = "Festive \(label.lowercased())"
        }
        setAccessibilityLabel(label)
        setAccessibilityValue(detail)
    }
}
