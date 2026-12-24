import Foundation
import CoreGraphics
import UIKit
import QuartzCore

private let axsPerspective: CGFloat = {
    let bounds = UIScreen.main.bounds
    return (bounds.width + bounds.height) * 0.5
}()

private extension UIView {
    func axs_translate(x: CGFloat, y: CGFloat, z: CGFloat) {
        var transform = layer.transform
        transform.m34 = -1.0 / axsPerspective
        layer.transform = CATransform3DTranslate(transform, x, y, z)
    }

    func axs_scale(_ scale: CGFloat) {
        var transform = layer.transform
        transform.m34 = -1.0 / axsPerspective
        layer.transform = CATransform3DScale(transform, scale, scale, 1.0)
    }
}

@objc(AxsAppiconDancePageAnimator)
final class AxsAppiconDancePageAnimator: NSObject {
    @objc func axs_appicondance_apply(_ view: SBIconListView,
                                      offset: CGFloat,
                                      effects: [String]) {
        guard view.bounds.width > 0.0, view.bounds.height > 0.0, !effects.isEmpty else {
            return
        }
        for effect in effects {
            switch effect {
            case "cardHorizontal":
                card(view, offset: offset, horizontal: true)
            case "cardVertical":
                card(view, offset: offset, horizontal: false)
            case "chomp":
                chomp(view, offset: offset)
            case "cubeInside":
                cubeInside(view, offset: offset)
            case "cubeOutside":
                cubeOutside(view, offset: offset)
            case "doubleHelix":
                doubleHelix(view, offset: offset)
            case "hinge":
                hinge(view, offset: offset)
            case "horizontalAntLines":
                horizontalAntLines(view, offset: offset)
            case "hyperspace":
                hyperspace(view, offset: offset)
            case "iconCollection":
                iconCollection(view, offset: offset)
            case "pageFlip":
                pageFlip(view, offset: offset)
            case "pageTwist":
                pageTwist(view, offset: offset)
            case "psychospiral":
                psychospiral(view, offset: offset)
            case "scatter":
                scatter(view, offset: offset)
            case "spin":
                spin(view, offset: offset)
            case "suck":
                suck(view, offset: offset)
            case "verticalAntLines":
                verticalAntLines(view, offset: offset)
            case "vortex":
                vortex(view, offset: offset)
            case "wheel":
                wheel(view, offset: offset)
            default:
                break
            }
        }
    }

    private func progress(_ view: UIView, _ offset: CGFloat) -> CGFloat {
        return offset / view.bounds.width
    }

    private func movePositionX(_ view: UIView, by offset: CGFloat) {
        var position = view.layer.position
        position.x += offset
        view.layer.position = position
    }

    private func rotate(_ view: UIView, angle: CGFloat,
                        x: CGFloat, y: CGFloat, z: CGFloat, perspective: Bool) {
        var transform = view.layer.transform
        if perspective {
            transform.m34 = -1.0 / axsPerspective
        }
        view.layer.transform = CATransform3DRotate(transform, angle, x, y, z)
    }

    private func translate(_ view: UIView, x: CGFloat, y: CGFloat, z: CGFloat = 0.0) {
        view.layer.transform = CATransform3DTranslate(view.layer.transform, x, y, z)
    }

    private func card(_ view: SBIconListView, offset: CGFloat, horizontal: Bool) {
        let p = progress(view, offset)
        movePositionX(view, by: offset)
        if abs(p) >= 0.5 {
            view.alpha = 0.0
        }
        if horizontal {
            rotate(view, angle: p * -CGFloat.pi, x: 0.0, y: 1.0, z: 0.0, perspective: true)
        } else {
            rotate(view, angle: p * CGFloat.pi, x: 1.0, y: 0.0, z: 0.0, perspective: true)
        }
    }

    private func chomp(_ view: SBIconListView, offset: CGFloat) {
        let p = progress(view, offset)
        let height = view.bounds.height
        let amount = abs(p) * UIScreen.main.bounds.height * 0.5
        for subview in view.subviews {
            let dy = subview.frame.midY < height * 0.5 ? -amount : amount
            translate(subview, x: 0.0, y: dy)
        }
    }

    private func cubeInside(_ view: SBIconListView, offset: CGFloat) {
        let p = progress(view, offset)
        movePositionX(view, by: offset)
        let halfWidth = view.bounds.width * 0.5
        let angle = p * CGFloat.pi * 0.5
        let inset = cos(angle) * halfWidth - halfWidth
        let dx = (p <= 0.0 ? inset : -inset) - offset
        view.axs_translate(x: dx, y: 0.0, z: sin(abs(angle)) * halfWidth)
        rotate(view, angle: angle, x: 0.0, y: 1.0, z: 0.0, perspective: true)
    }

    private func cubeOutside(_ view: SBIconListView, offset: CGFloat) {
        let p = progress(view, offset)
        movePositionX(view, by: offset)
        let halfWidth = view.bounds.width * 0.5
        let angle = p * -CGFloat.pi * 0.5
        let inset = cos(angle) * halfWidth - halfWidth
        let dx = (p <= 0.0 ? inset : -inset) - offset
        view.axs_translate(x: dx, y: 0.0, z: -(halfWidth * sin(abs(angle))))
        rotate(view, angle: angle, x: 0.0, y: 1.0, z: 0.0, perspective: true)

        var alpha: CGFloat = 1.0
        let check = abs(atan((axsPerspective + halfWidth * sin(abs(angle))) / dx))
        if check < abs(angle) {
            alpha = 1.0 - (abs(angle) - check) / (CGFloat.pi * 0.5 - check)
        }
        view.alpha = alpha
    }

    private func doubleHelix(_ view: SBIconListView, offset: CGFloat) {
        let width = view.bounds.width
        let height = view.bounds.height
        let columns = view.iconColumnsForCurrentOrientation()
        guard columns != 0, abs(7.5 - CGFloat(columns)) > 0.001 else {
            return
        }
        let p = offset / width
        let amount = min(1.0, max(-1.0, abs(p) * 5.0))
        let denominator = abs(p) + 0.0001
        let centerX = width * 0.5
        let centerY = height * 0.5 + 7.0
        for (index, icon) in AxsAppiconDanceIconViews(view).enumerated() {
            let center = icon.center
            let columnOffset = (1.0 / CGFloat(columns)) * (centerX - center.x)
            let phase = ((centerY - center.y - columnOffset) * 8.0 / 1.33) / height
            let swing = (p / denominator) * (width / (7.5 - CGFloat(columns)))
            let targetX = CGFloat(index + 1) * 0.1
                + centerX - swing * sin(p * 4.0 * CGFloat.pi + phase)
            let targetY = CGFloat(index + 1) * 0.1 + center.y + columnOffset
            icon.axs_translate(x: amount * (targetX - center.x),
                               y: amount * (targetY - center.y),
                               z: 0.0)
            let angle = amount * (p * 4.0 * CGFloat.pi
                + ((p * 0.5) / denominator) * CGFloat.pi + phase)
            self.rotate(icon, angle: angle, x: 0.0, y: 1.0, z: 0.0, perspective: true)
        }
    }

    private func hinge(_ view: SBIconListView, offset: CGFloat) {
        let p = progress(view, offset)
        movePositionX(view, by: offset)
        let pivot = p <= 0.0 ? view.bounds.width * 0.5 : -(view.bounds.width * 0.5)
        translate(view, x: pivot, y: 0.0)
        rotate(view, angle: p * CGFloat.pi, x: 0.0, y: 1.0, z: 0.0, perspective: true)
        translate(view, x: -pivot, y: 0.0)
    }

    private func horizontalAntLines(_ view: SBIconListView, offset: CGFloat) {
        let p = progress(view, offset)
        translate(view, x: offset, y: 0.0)
        view.alpha = 1.0 - abs(p)
        var lastY: CGFloat = 0.0
        var direction: CGFloat = 1.0
        for subview in view.subviews {
            if lastY < subview.frame.origin.y {
                direction = -direction
                lastY = subview.frame.origin.y
            }
            translate(subview, x: offset * direction, y: 0.0)
        }
    }

    private func hyperspace(_ view: SBIconListView, offset: CGFloat) {
        let width = view.bounds.width
        let height = view.bounds.height
        let p = offset / width
        let amount = min(1.0, abs(p) * 5.0)
        let fade = max(0.0, min(1.0, (abs(p) - 0.2) / 0.7))
        let sign: CGFloat = offset > 0.0 ? 1.0 : -1.0
        let centerX = width * 0.5
        let centerY = height * 0.5 + 7.0
        for icon in AxsAppiconDanceIconViews(view) {
            let midX = icon.frame.midX
            let midY = icon.frame.midY
            let angle = atan2(centerY - midY, centerX - midX)
            if abs(angle) == CGFloat.pi * 0.5 {
                let signY: CGFloat = centerX > midY ? -1.0 : 1.0
                self.rotate(icon, angle: amount * (CGFloat.pi * 5.0 / 12.0) * signY,
                            x: 1.0, y: 0.0, z: 1.0, perspective: true)
                self.translate(icon, x: sign * fade * -500.0 * signY, y: 0.0)
            } else {
                self.rotate(icon, angle: amount * angle,
                            x: 0.0, y: 0.0, z: 1.0, perspective: false)
            }
            let signX: CGFloat = midX > centerX ? -1.0 : 1.0
            self.rotate(icon, angle: amount * (CGFloat.pi * 5.0 / 12.0) * signX,
                        x: 0.0, y: 1.0, z: 0.0, perspective: true)
            self.translate(icon, x: sign * fade * 500.0 * signX, y: 0.0)
            icon.alpha = 1.0 - fade
        }
        translate(view, x: offset, y: 0.0)
    }

    private func iconCollection(_ view: SBIconListView, offset: CGFloat) {
        let p = progress(view, offset)
        let centerX = view.bounds.width * 0.5
        let centerY = view.bounds.height * 0.5
        for icon in AxsAppiconDanceIconViews(view) {
            let midX = icon.frame.midX
            let midY = icon.frame.midY
            let distance = hypot(midX - centerX, midY - centerY)
            let angle = atan2(centerX - midX, centerY - midY)
            let amount = midY > centerY ? -(abs(p) * distance) : abs(p) * distance
            self.translate(icon, x: amount * sin(angle), y: amount * cos(angle))
        }
    }

    private func pageFlip(_ view: SBIconListView, offset: CGFloat) {
        let p = progress(view, offset)
        view.alpha = 1.0 - abs(p)
        rotate(view, angle: p * CGFloat.pi, x: 0.0, y: 1.0, z: 0.0, perspective: true)
    }

    private func pageTwist(_ view: SBIconListView, offset: CGFloat) {
        let p = progress(view, offset)
        view.alpha = 1.0 - abs(p)
        rotate(view, angle: p * CGFloat.pi * -0.6666666666666666,
               x: 1.0, y: 0.0, z: 0.0, perspective: true)
    }

    private func psychospiral(_ view: SBIconListView, offset: CGFloat) {
        let width = view.bounds.width
        let height = view.bounds.height
        let count = view.subviews.count
        guard count != 0 else {
            return
        }
        let p = offset / width
        let amount = min(1.0, abs(p) * 5.0)
        let fade = max(0.0, min(1.0, (abs(p) - 0.2) / 0.6))
        let sign: CGFloat = offset > 0.0 ? 1.0 : -1.0
        let centerX = width * 0.5
        let centerY = height * 0.5 + 7.0
        let angleStep = (CGFloat.pi * 7.0 / 2.0) / CGFloat(count)
        let radiusStep = centerY / CGFloat(count)
        for (index, icon) in AxsAppiconDanceIconViews(view).enumerated() {
            let baseAngle = angleStep * CGFloat(index)
            let angle = baseAngle + fade * (CGFloat.pi * 7.0 / 2.0 - baseAngle)
            let baseRadius = radiusStep * CGFloat(index)
            let radius = baseRadius + fade * (centerY - baseRadius) + 45.0
            let midX = icon.frame.midX
            let midY = icon.frame.midY
            self.translate(icon,
                           x: amount * ((centerX + sign * cos(angle) * radius) - midX),
                           y: amount * ((centerY + sign * sin(angle) * radius) - midY))
            self.rotate(icon, angle: angle * amount,
                        x: 0.0, y: 0.0, z: 1.0, perspective: false)
            let scale = min(1.0, 1.0 - amount * (1.0 - radius / (centerY + 50.0)))
            icon.axs_scale(scale * scale)
        }
        translate(view, x: offset, y: 0.0)
    }

    private func scatter(_ view: SBIconListView, offset: CGFloat) {
        let p = progress(view, offset)
        let height = view.bounds.height
        for (index, icon) in AxsAppiconDanceIconViews(view).enumerated() {
            let dy = index % 2 == 0
                ? height * abs(p) * -0.5
                : abs(p) * height * 0.5
            self.translate(icon, x: 0.0, y: dy)
        }
    }

    private func spin(_ view: SBIconListView, offset: CGFloat) {
        let angle = progress(view, offset) * CGFloat.pi
        for subview in view.subviews {
            rotate(subview, angle: angle + angle, x: 0.0, y: 0.0, z: 1.0,
                   perspective: false)
        }
    }

    private func suck(_ view: SBIconListView, offset: CGFloat) {
        let width = view.bounds.width
        let height = view.bounds.height
        let p = offset / width
        let side: CGFloat = p > 0.0 ? 1.0 : 0.0
        let scale = sqrt(max(0.0, 1.0 - abs(p)))
        for subview in view.subviews {
            let midX = subview.frame.midX
            let midY = subview.frame.midY
            let angle = atan2(midY, midX + side * (UIScreen.main.bounds.width - midX * 2.0))
            translate(subview,
                      x: abs(p) * (side * width - midX),
                      y: abs(p) * ((height + 7.0 + height * 0.5) - midY))
            rotate(subview, angle: p * angle, x: 0.0, y: 0.0, z: 1.0,
                   perspective: false)
            subview.axs_scale(scale)
        }
    }

    private func verticalAntLines(_ view: SBIconListView, offset: CGFloat) {
        let p = progress(view, offset)
        let height = view.bounds.height
        translate(view, x: offset, y: 0.0)
        view.alpha = 1.0 - abs(p)
        var lastX: CGFloat = 0.0
        var direction: CGFloat = 1.0
        for subview in view.subviews {
            if subview.frame.origin.x < lastX {
                direction = -1.0
            } else {
                direction = -direction
            }
            lastX = subview.frame.origin.x
            translate(subview, x: 0.0, y: p * direction * height)
        }
    }

    private func vortex(_ view: SBIconListView, offset: CGFloat) {
        let width = view.bounds.width
        let height = view.bounds.height
        let count = view.subviews.count
        guard count != 0 else {
            return
        }
        var radius = width * 0.5 * 0.6
        if height < radius {
            radius = height * 0.6 * 0.5
        }
        let p = offset / width
        let amount = min(1.0, abs(p) * 3.0)
        let fade = max(0.0, min(1.0, abs(p) * 3.0 - 1.0))
        let centerX = width * 0.5
        let centerY = height * 0.5 + 7.0
        for (index, subview) in view.subviews.enumerated() {
            let angle = fade * (CGFloat.pi / 3.0)
                + (CGFloat.pi * 2.0 / CGFloat(count)) * CGFloat(index)
                - CGFloat.pi / 6.0
            let midX = subview.frame.midX
            let midY = subview.frame.midY
            translate(subview,
                      x: amount * ((centerX + radius * cos(angle)) - midX),
                      y: amount * ((centerY - radius * sin(angle)) - midY))
            rotate(subview, angle: (angle + CGFloat.pi * 0.5) * -amount,
                   x: 0.0, y: 0.0, z: 1.0, perspective: false)
        }
        view.alpha = 1.0 - fade
        translate(view, x: offset, y: 0.0)
    }

    private func wheel(_ view: SBIconListView, offset: CGFloat) {
        let width = view.bounds.width
        movePositionX(view, by: offset)
        let screenHeight = UIScreen.main.bounds.height
        for subview in view.subviews {
            let midX = subview.frame.midX
            let midY = subview.frame.midY
            let distanceX = offset >= 0.0 ? width - midX : midX
            let dx = width * 0.5 - midX
            let dy = screenHeight - midY
            translate(subview, x: dx, y: dy)
            let angle = (-offset / width)
                * (distanceX / width + distanceX / width + 1.0)
                * CGFloat.pi * 0.5
            rotate(subview, angle: angle, x: 0.0, y: 0.0, z: 1.0, perspective: false)
            translate(subview, x: -dx, y: -dy)
        }
    }
}
