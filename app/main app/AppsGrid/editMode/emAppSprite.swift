
/* ################################################################## */
/* ### Copyright © 2024—2026 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import os
import SwiftUI
import SpriteKit

final class EMAppSprite: AppSprite {

    private static let SPRITE_NAME_FOR_DELETE_BUTTON = "deleteButton"
    private static let TEXTURE_FOR_DELETE_BUTTON = SKTexture(image: NSImage(named: "deleteButton")!)

    internal override var isDraggable: Bool { true }

    private var deleteButtonSprite: LiveSprite!
    private var onClickDelete: (CellAddressValue) -> Void = { _ in }
    private var onDrop: (CellAddressValue, CellAddressValue) -> Void = { _,_ in }

    public convenience init(
        gridInfo: GridInfo? = nil,
        dataHash: Int = 0,
        image: NSImage,
        title: String,
        address: CellAddressValue,
        size: CGSize,
        onClickDelete: @escaping (CellAddressValue) -> Void,
        onDrop: @escaping (CellAddressValue, CellAddressValue) -> Void
    ) {
        self.init(texture: SKTexture(image: image))
        self.name = Self.SPRITE_NAME
        self.gridInfo = gridInfo
        self.dataHash = dataHash
        self.address = address
        self.size = size
        self.onClickDelete = onClickDelete
        self.onDrop = onDrop
        self.cursor = .openHand
        self.deleteButtonSprite = Self.DeleteButtonSprite(address: address, parentSize: size, parents: self)
        self.addChild(self.deleteButtonSprite!)
        self.title = Self.TitleComposition(
            title: title,
            bckground: (self.gridInfo?.background ?? ThisApp.WINDOW_BACKGROUND_DEFAULT).limitedOpacity(min: 1.0),
            parentSize: self.size,
            parents: self)
        self.title.touchPanel.cursor = .openHand
        self.addChild(self.title.composition)
    }

    fileprivate static func DeleteButtonSprite(
        address: CellAddressValue,
        parentSize: CGSize,
        parents: LiveSprite...
    ) -> LiveSprite {
        let sprite = LiveSprite(texture: Self.TEXTURE_FOR_DELETE_BUTTON, parents: parents)
        sprite.name = Self.SPRITE_NAME_FOR_DELETE_BUTTON
        sprite.position = CGPoint(x: parentSize.width * 0.4, y: parentSize.height * 0.4)
        sprite.size = CGSize(
            width : (parentSize.width  * 0.4).fixBounds(min: 20.0, max: 30.0),
            height: (parentSize.height * 0.4).fixBounds(min: 20.0, max: 30.0))
        sprite.isHidden = true
        sprite.address = address
        sprite.cursor = .pointingHand
        return sprite
    }

    internal override func onChangeCellSize(_ value: UInt) {
        super.onChangeCellSize(value)
        self.deleteButtonSprite.position = CGPoint(
            x: self.size.width  * 0.4,
            y: self.size.height * 0.4
        )
        self.deleteButtonSprite.size = CGSize(
            width : (self.size.width  * 0.4).fixBounds(min: 20.0, max: 30.0),
            height: (self.size.height * 0.4).fixBounds(min: 20.0, max: 30.0)
        )
    }

    internal override func onMouseHover(sprite: LiveSprite) {
        super.onMouseHover(sprite: sprite)
        if (sprite.name == Self.SPRITE_NAME) {
            self.deleteButtonSprite.isHidden = false
        }
    }

    internal override func onMouseLeave(sprite: LiveSprite) {
        super.onMouseLeave(sprite: sprite)
        if (sprite.name == Self.SPRITE_NAME) {
            self.deleteButtonSprite.isHidden = true
        }
    }

    internal override func onClick(sprite: LiveSprite) {
        if (sprite.name == Self.SPRITE_NAME_FOR_DELETE_BUTTON) {
            self.onClickDelete(self.address)
        }
    }

    internal override func onDrop(to: LiveRootSprite) -> Void {
        self.onDrop(self.address, to.address)
    }

}



/* ############################################################# */
/* ########################## PREVIEW ########################## */
/* ############################################################# */

struct EMAppSprite_Previews: PreviewProvider {

    static private let SCENE_SIZE = CGSize(width: 200, height: 400)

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

            let appSprite1 = EMAppSprite(
                image: ThisApp.MOCK_APP_VALUE.resolvedIcon,
                title: "Test App",
                address: CellAddressValue(rowNum: 0, colNum: 0, sector: 0),
                size: CGSize(width: 100, height: 100),
                onClickDelete: self.onClickAppDelete,
                onDrop       : self.onAppDrop
            )
            appSprite1.position = CGPoint(x: 100, y: 300)
            self.addChild(appSprite1)

            let appSprite2 = EMAppSprite(
                image: ThisApp.MOCK_APP_VALUE.resolvedIcon,
                title: "Test App",
                address: CellAddressValue(rowNum: 1, colNum: 0, sector: 0),
                size: CGSize(width: 100, height: 100),
                onClickDelete: self.onClickAppDelete,
                onDrop       : self.onAppDrop
            )
            appSprite2.position = CGPoint(x: 100, y: 200)
            self.addChild(appSprite2)

            let addButtonSprite = EMAddButtonSprite(
                address: CellAddressValue(rowNum: 2, colNum: 0, sector: 0),
                size: CGSize(width: 50, height: 50),
                onClick: { address in }
            )
            addButtonSprite.position = CGPoint(x: 100, y: 100)
            self.addChild(addButtonSprite)

            self.children.compactMap { node in node as? WithOnChangeBackground }.forEach { sprite in
                sprite.onChangeBackground(
                    ThisApp.WINDOW_BACKGROUND_DEFAULT
                )
            }
        }

        private func onClickAppDelete(address: CellAddressValue) {
            Logger.customLog("onClickAppDelete on \(address.encode)")
        }

        private func onAppDrop(fromAddress: CellAddressValue, toAddress: CellAddressValue) {
            Logger.customLog("onAppDrop from \(fromAddress.encode) to \(toAddress.encode)")
        }

    }

    static public var previews: some View {
        SpriteView(
            scene: PreviewScene(),
            options: [.allowsTransparency]
        ).frame(width: SCENE_SIZE.width, height: SCENE_SIZE.height)
    }

}
