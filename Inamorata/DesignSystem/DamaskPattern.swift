import SwiftUI

/// Marka ikonundaki damask dokusunun koddan üretilmiş hâli.
/// Düşük opaklıkta zemin dokusu olarak kullanılır.
struct DamaskPattern: View {
    var color: Color = .white
    var opacity: Double = 0.05
    var spacing: CGFloat = 74

    var body: some View {
        Canvas { context, size in
            var row = 0
            var y: CGFloat = -spacing / 2

            while y < size.height + spacing {
                var x: CGFloat = row.isMultiple(of: 2) ? -spacing / 2 : 0

                while x < size.width + spacing {
                    drawMotif(
                        in: &context,
                        rect: CGRect(x: x, y: y, width: spacing, height: spacing)
                    )
                    x += spacing
                }

                y += spacing
                row += 1
            }
        }
        .opacity(opacity)
        .allowsHitTesting(false)
    }

    private func drawMotif(in context: inout GraphicsContext, rect: CGRect) {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let unit = rect.width * 0.15
        let color = GraphicsContext.Shading.color(color)

        for angle in stride(from: 0.0, to: Double.pi * 2, by: Double.pi / 2) {
            let petalCenter = CGPoint(
                x: center.x + cos(angle) * unit * 1.15,
                y: center.y + sin(angle) * unit * 1.15
            )
            let petal = CGRect(
                x: petalCenter.x - unit * 0.72,
                y: petalCenter.y - unit * 0.72,
                width: unit * 1.44,
                height: unit * 1.44
            )
            context.fill(Path(ellipseIn: petal), with: color)
        }

        var diamond = Path()
        diamond.move(to: CGPoint(x: center.x, y: center.y - unit * 0.78))
        diamond.addLine(to: CGPoint(x: center.x + unit * 0.78, y: center.y))
        diamond.addLine(to: CGPoint(x: center.x, y: center.y + unit * 0.78))
        diamond.addLine(to: CGPoint(x: center.x - unit * 0.78, y: center.y))
        diamond.closeSubpath()
        context.fill(diamond, with: color)

        let ring = CGRect(
            x: center.x - unit * 2.1,
            y: center.y - unit * 2.1,
            width: unit * 4.2,
            height: unit * 4.2
        )
        context.stroke(Path(ellipseIn: ring), with: color, lineWidth: 0.6)
    }
}

#Preview {
    ZStack {
        Theme.background
        DamaskPattern(opacity: 0.18)
    }
    .ignoresSafeArea()
}
