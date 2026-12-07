
/* ############################################################# */
/* ### Copyright © 2026 Maxim Rysevets. All rights reserved. ### */
/* ############################################################# */

import CoreGraphics

extension CGRect {

    init(minX: CGFloat, minY: CGFloat, maxX: CGFloat, maxY: CGFloat) {
        self.init(
            x: minX,
            y: minY,
            width : maxX - minX,
            height: maxY - minY
        )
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
