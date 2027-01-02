
/* ################################################################## */
/* ### Copyright © 2026—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import CoreGraphics

extension CGRect {

    nonisolated static private let ENCODING_SEPARATOR = "|"

    init(minX: CGFloat, minY: CGFloat, maxX: CGFloat, maxY: CGFloat) {
        self.init(
            x: minX,
            y: minY,
            width : maxX - minX,
            height: maxY - minY
        )
    }

    init?(decode from: String) {
        let parts = from.split(separator: Self.ENCODING_SEPARATOR)
        guard parts.count == 4,
              let x = Double(parts[0]),
              let y = Double(parts[1]),
              let w = Double(parts[2]),
              let h = Double(parts[3]) else { return nil }
        self.init(x: x, y: y, width: w, height: h)
    }

    nonisolated public func encode() -> String {
        "\(self.minX  )" + Self.ENCODING_SEPARATOR +
        "\(self.minY  )" + Self.ENCODING_SEPARATOR +
        "\(self.width )" + Self.ENCODING_SEPARATOR +
        "\(self.height)"
    }

    public func extend(width: CGFloat? = nil, height: CGFloat? = nil) -> Self {
        let newWidth  = width  ?? self.width
        let newHeight = height ?? self.height
        return .init(
            x: midX - newWidth  / 2.0,
            y: midY - newHeight / 2.0,
            width : newWidth,
            height: newHeight
        )
    }

}
