
/* ################################################################## */
/* ### Copyright © 2024—2026 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import os
import SwiftUI
import SpriteKit

@MainActor struct VMGrid: View {

    internal let scene: VMGridScene
    private let gridInfo: GridInfo
    private var cameraFrame: ValueState<CGRect>

    public init(
        info: GridInfo,
        cameraFrame: ValueState<CGRect>
    ) {
        self.gridInfo = info
        self.cameraFrame = cameraFrame
        self.scene = .init(
            info: info
        )
    }

    public var body: some View {
        SpriteView(
            scene: self.scene,
            options: [
                .allowsTransparency
            ]
        )
        .frame(
            width : self.cameraFrame.value.width,
            height: self.cameraFrame.value.height
        )
        .onChange(of: self.cameraFrame.value) { _, _ in
            self.scene.camera?.position = CGPoint(
                x: self.cameraFrame.value.minX + (self.cameraFrame.value.width  / 2.0),
                y: self.cameraFrame.value.minY + (self.cameraFrame.value.height / 2.0)
            )
        }
    }

}
