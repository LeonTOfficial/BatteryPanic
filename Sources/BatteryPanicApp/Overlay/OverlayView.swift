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
        drawRedWash(in: bounds)
        drawRedVignette(in: bounds)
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

    private func drawRedWash(in rect: NSRect) {
        let pulse = pulseEnabled ? pulseValue : 1
        let baseAlpha: CGFloat
        let pulseAlpha: CGFloat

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

        accentColor.withAlphaComponent((baseAlpha + (pulseAlpha * pulse)) * effectivePulseIntensity).setFill()
        rect.fill()
    }

    private func drawRedVignette(in rect: NSRect) {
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
        let preferredCardWidth = min(
            max(rect.width * 0.30, displayMode == .chargeReminder ? 430 : 470),
            displayMode == .chargeReminder ? 520 : 560
        )
        let cardWidth = min(preferredCardWidth, max(280, rect.width - 32))
        let cardHeight: CGFloat = 132
        let cardRect = NSRect(
            x: rect.midX - (cardWidth / 2),
            y: rect.midY - (cardHeight / 2),
            width: cardWidth,
            height: cardHeight
        )

        let shadow = NSShadow()
        shadow.shadowBlurRadius = 24 + ((pulse * 20) * effectivePulseIntensity)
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
            drawFestiveAccents(around: cardRect, pulse: pulse)
        }
        drawWarningIcon(in: cardRect, pulse: pulse)
        drawWarningText(in: cardRect)
    }

    private func drawFestiveAccents(around cardRect: NSRect, pulse: CGFloat) {
        let garland = NSBezierPath()
        garland.move(to: NSPoint(x: cardRect.minX + 24, y: cardRect.minY + 9))
        garland.curve(
            to: NSPoint(x: cardRect.maxX - 24, y: cardRect.minY + 9),
            controlPoint1: NSPoint(x: cardRect.midX - 82, y: cardRect.minY + 18),
            controlPoint2: NSPoint(x: cardRect.midX + 82, y: cardRect.minY + 18)
        )
        garland.lineWidth = 1.4
        NSColor.systemGreen.withAlphaComponent(0.52).setStroke()
        garland.stroke()

        let lightColors: [NSColor] = [.systemRed, .systemGreen, .white]
        let lightCount = 11
        for index in 0..<lightCount {
            let progress = CGFloat(index) / CGFloat(lightCount - 1)
            let x = cardRect.minX + 27 + ((cardRect.width - 54) * progress)
            let curve = sin(progress * .pi)
            let y = cardRect.minY + 8 + (curve * 7)
            let diameter: CGFloat = 4.2 + (pulse * 0.8)
            let lightRect = NSRect(
                x: x - (diameter / 2),
                y: y - (diameter / 2),
                width: diameter,
                height: diameter
            )
            lightColors[index % lightColors.count]
                .withAlphaComponent(0.72 + (pulse * 0.18))
                .setFill()
            NSBezierPath(ovalIn: lightRect).fill()
        }

        let snowflakeColor = NSColor.white.withAlphaComponent(0.70 + (pulse * 0.18))
        drawText(
            "❄︎",
            at: NSPoint(x: cardRect.minX - 34, y: cardRect.midY - 12),
            font: .systemFont(ofSize: 24, weight: .semibold),
            color: snowflakeColor
        )
        drawText(
            "❄︎",
            at: NSPoint(x: cardRect.maxX + 11, y: cardRect.midY - 12),
            font: .systemFont(ofSize: 24, weight: .semibold),
            color: NSColor.systemGreen.withAlphaComponent(0.78)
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
            at: NSPoint(x: textOriginX, y: cardRect.minY + 25),
            font: .systemFont(ofSize: 11, weight: .black),
            color: accentColor.withAlphaComponent(0.78),
            kern: 1.0
        )
        drawText(
            title,
            at: NSPoint(x: textOriginX, y: cardRect.minY + 47),
            font: titleFont,
            color: accentColor
        )
        drawText(
            subtitle,
            at: NSPoint(x: textOriginX + 2, y: cardRect.minY + 88),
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
            return .systemRed
        }
    }

    private var cardBackgroundColor: NSColor {
        switch displayMode {
        case .chargeReminder:
            return NSColor(calibratedRed: 0.035, green: 0.13, blue: 0.075, alpha: 0.95)
        case .criticalBattery, .lowBattery:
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
