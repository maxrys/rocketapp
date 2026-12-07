
/* ################################################################## */
/* ### Copyright © 2024—2026 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import os
import SwiftUI
import SpriteKit

final class VMAppSprite: AppSprite {

    internal override var isDraggable: Bool { false }

    private var onClick: (CellAddressValue) -> Void = { _ in }

    public convenience init(
        gridInfo: GridInfo? = nil,
        dataHash: Int = 0,
        image: NSImage,
        title: String,
        address: CellAddressValue,
        size: CGSize,
        onClick: @escaping (CellAddressValue) -> Void
    ) {
        self.init(texture: SKTexture(image: image))
        self.name = Self.SPRITE_NAME
        self.gridInfo = gridInfo
        self.dataHash = dataHash
        self.address = address
        self.size = size
        self.onClick = onClick
        self.cursor = .pointingHand
        self.title = Self.TitleComposition(
            title: title,
            bckground: (self.gridInfo?.background ?? ThisApp.WINDOW_BACKGROUND_DEFAULT).limitedOpacity(min: 1.0),
            parentSize: self.size,
            parents: self)
        self.title.touchPanel.cursor = .pointingHand
        self.addChild(self.title.composition)
    }

    internal override func onClick(sprite: LiveSprite) {
        if (sprite.name == Self.SPRITE_NAME          ) { self.onClick(self.address) }
        if (sprite.name == Self.SPRITE_NAME_FOR_TITLE) { self.onClick(self.address) }
    }

    internal override func onMouseHover(sprite: LiveSprite) {
        super.onMouseHover(sprite: sprite)
        if (sprite.name == Self.SPRITE_NAME) {
            self.zPosition = 1
            if let info = self.gridInfo {
                if (info.isShowIconTitle) {
                    self.title.composition.isHidden = false
                }
                if (info.iconOnHoverZoom > 1.0) {
                    self.removeAction(forKey: Self.ACTION_NAME_FOR_ON_HOVER)
                    self.run(
                        .scale(to: info.iconOnHoverZoom.double, duration: Self.HOVER_ZOOM_DURATION),
                        withKey: Self.ACTION_NAME_FOR_ON_HOVER
                    )
                }
            }
        }
    }

    internal override func onMouseLeave(sprite: LiveSprite) {
        super.onMouseLeave(sprite: sprite)
        if (sprite.name == Self.SPRITE_NAME) {
            self.zPosition = 0
            if let info = self.gridInfo {
                if (info.isShowIconTitle) {
                    self.title.composition.isHidden = true
                }
                if (info.iconOnHoverZoom > 1.0) {
                    self.removeAction(forKey: Self.ACTION_NAME_FOR_ON_HOVER)
                    self.run(
                        .scale(to: 1.0, duration: Self.HOVER_ZOOM_DURATION),
                        withKey: Self.ACTION_NAME_FOR_ON_HOVER
                    )
                }
            }
        }
    }

}



/* ############################################################# */
/* ########################## PREVIEW ########################## */
/* ############################################################# */

struct VMAppSprite_Previews: PreviewProvider {

    static private let SCENE_SIZE = CGSize(width: 200, height: 300)

    private final class PreviewScene: LiveScene {

        override init() {
            super.init(size: SCENE_SIZE)
            self.anchorPoint = .zero
            self.scaleMode = .fill
            self.backgroundColor = .gray
        }

        public required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        internal override func didMove(to view: SKView) {
            guard children.isEmpty else { return }
            view.window?.acceptsMouseMovedEvents = true

            let appSprite1 = VMAppSprite(
                image: ThisApp.MOCK_APP_VALUE.resolvedIcon,
                title: "Test App",
                address: CellAddressValue(rowNum: 0, colNum: 0, sector: 0),
                size: CGSize(width: 100, height: 100),
                onClick: self.onClickApp
            )
            appSprite1.position = CGPoint(x: 100, y: 200)
            self.addChild(appSprite1)

            let appSprite2 = VMAppSprite(
                image: ThisApp.MOCK_APP_VALUE.resolvedIcon,
                title: "Test App",
                address: CellAddressValue(rowNum: 1, colNum: 0, sector: 0),
                size: CGSize(width: 100, height: 100),
                onClick: self.onClickApp
            )
            appSprite2.position = CGPoint(x: 100, y: 100)
            self.addChild(appSprite2)

            self.children.compactMap { node in node as? WithOnChangeBackground }.forEach { sprite in
                sprite.onChangeBackground(
                    ThisApp.WINDOW_BACKGROUND_DEFAULT
                )
            }
        }

        private func onClickApp(address: CellAddressValue) {
            Logger.customLog("onClickApp on \(address.encode)")
        }

    }

    static public var previews: some View {
        SpriteView(
            scene: PreviewScene(),
            options: [.allowsTransparency]
        ).frame(width: SCENE_SIZE.width, height: SCENE_SIZE.height)
    }

}
