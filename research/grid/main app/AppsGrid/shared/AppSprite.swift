
/* ################################################################## */
/* ### Copyright © 2024—2026 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import os
import SwiftUI
import SpriteKit

class AppSprite:
        LiveRootSprite,
        WithOnChangeCellSpacing,
        WithOnChangeCellSize,
        WithOnChangeBackground {

    typealias TitleCompositionType = (
        composition: SKNode,
        label: SKLabelNode,
        background: SKSpriteNode,
        shadow: SKSpriteNode,
        touchPanel: LiveSprite
    )

    internal static let SPRITE_NAME = "app"
    internal static let ACTION_NAME_FOR_ON_HOVER = "appOnHover"
    internal static let SPRITE_NAME_FOR_TITLE = "title"
    internal static let TEXTURE_FOR_TITLE_BACKGROUND = SKTexture(image: NSImage(named: "title-background")!)
    internal static let TEXTURE_FOR_TITLE_SHADOW = SKTexture(image: NSImage(named: "title-shadow")!)
    internal static let TEXTURE_FOR_TITLE_SIZE = CGSize(width: 265, height: 114)
    internal static let HOVER_ZOOM_DURATION: CGFloat = 0.15

    internal var dataHash: Int = 0
    internal var title: TitleCompositionType!

    internal static func TitleComposition(
        title: String,
        bckground: ColorHSBValue,
        font: NSFont = .systemFont(ofSize: 13, weight: .regular),
        parentSize: CGSize? = nil,
        parents: LiveSprite...
    ) -> TitleCompositionType {

        let labelSprite = Self.TitleLabelSprite(text: title, font: font, bckground: bckground)
        let backgroundSprite = Self.TitleBackgroundSprite(minWidth: labelSprite.frame.width, bckground: bckground)
        let shadowSprite = Self.TitleShadowSprite(minWidth: labelSprite.frame.width, bckground: bckground)
        let touchPanelSprite = Self.TouchPanelSprite(size: backgroundSprite.size, parents: parents)

        let composition = SKNode()
        composition.addChild(shadowSprite)
        composition.addChild(backgroundSprite)
        composition.addChild(labelSprite)
        composition.addChild(touchPanelSprite)
        composition.isHidden = true
        composition.position = CGPoint(x: 0, y: parentSize.ifNil(
            defaultValue: 0, { size in
                -size.height * 0.4
            })
        )

        return (
            composition: composition,
            label: labelSprite,
            background: backgroundSprite,
            shadow: shadowSprite,
            touchPanel: touchPanelSprite
        )
    }

    fileprivate static func TouchPanelSprite(size: CGSize, parents: [LiveSprite]) -> LiveSprite {
        let sprite = LiveSprite(color: .clear, parents: parents)
        sprite.size = size
        sprite.name = Self.SPRITE_NAME_FOR_TITLE
        sprite.zPosition = 3
        return sprite
    }

    fileprivate static func TitleLabelSprite(
        text: String,
        maxLength: Int = 30,
        font: NSFont,
        bckground: ColorHSBValue
    ) -> SKLabelNode {
        let sprite = SKLabelNode(
            text: text.count > maxLength ?
                  text.prefix(maxLength) + "..." :
                  text
        )
        sprite.fontName = font.fontName
        sprite.fontSize = font.pointSize
        sprite.fontColor = .white
        sprite.color = bckground.isTinted ? .white : .black
        sprite.colorBlendFactor = 1.0
        sprite.horizontalAlignmentMode = .center
        sprite.verticalAlignmentMode = .baseline
        sprite.position = CGPoint(x: 0, y: font.pointSize * -0.4)
        sprite.zPosition = 2
        return sprite
    }

    fileprivate static func TitleBackgroundSprite(
        minWidth: CGFloat,
        bckground: ColorHSBValue
    ) -> SKSpriteNode {
        let rawSprite = SKSpriteNode(texture: Self.TEXTURE_FOR_TITLE_BACKGROUND)
        let rawSpriteSize = rawSprite.size
        let capWidth = rawSpriteSize.height / 2
        rawSprite.centerRect = CGRect( /* 9-slice mechanism */
            x: capWidth / rawSpriteSize.width, y: 0,
            width: (rawSpriteSize.width - 2 * capWidth) / rawSpriteSize.width,
            height: 1
        )
        rawSprite.size = CGSize(
            width: minWidth * 2 + Self.TEXTURE_FOR_TITLE_SIZE.height,
            height: Self.TEXTURE_FOR_TITLE_SIZE.height
        )
        let sprite = rawSprite.renderedTexture().ifNil(
            defaultValue: rawSprite
        ) { texture in
            SKSpriteNode(texture: texture)
        }
        sprite.size = sprite.size * 0.5
        sprite.color = bckground.skColor
        sprite.colorBlendFactor = 1.0
        sprite.zPosition = 1
        return sprite
    }

    fileprivate static func TitleShadowSprite(
        minWidth: CGFloat,
        bckground: ColorHSBValue
    ) -> SKSpriteNode {
        let rawSprite = SKSpriteNode(texture: Self.TEXTURE_FOR_TITLE_SHADOW)
        let rawSpriteSize = rawSprite.size
        let capWidth = rawSpriteSize.height / 2
        rawSprite.centerRect = CGRect( /* 9-slice mechanism */
            x: capWidth / rawSpriteSize.width, y: 0,
            width: (rawSpriteSize.width - 2 * capWidth) / rawSpriteSize.width,
            height: 1
        )
        rawSprite.size = CGSize(
            width: minWidth * 2 + Self.TEXTURE_FOR_TITLE_SIZE.height,
            height: Self.TEXTURE_FOR_TITLE_SIZE.height
        )
        let sprite = rawSprite.renderedTexture().ifNil(
            defaultValue: rawSprite
        ) { texture in
            SKSpriteNode(texture: texture)
        }
        sprite.size = sprite.size * 0.5
        sprite.color = bckground.isTinted ? .white : .black
        sprite.colorBlendFactor = 1.0
        sprite.zPosition = 0
        return sprite
    }

    internal func onChangeCellSize(_ value: UInt) {
        if let info = self.gridInfo {
            self.position = info.addressToPoint(self.address)
            self.size = info.addressToSizeForAppSprite(self.address)
            self.title.composition.position = CGPoint(
                x: 0, y: -self.size.height * 0.4
            )
        }
    }

    internal func onChangeCellSpacing(_ value: UInt) {
        if let info = self.gridInfo {
            self.position = info.addressToPoint(self.address)
        }
    }

    internal func onChangeBackground(_ value: ColorHSBValue) {
        self.title.label     .color = value.isTinted ? .white : .black
        self.title.background.color = value.limitedOpacity(min: 1.0).skColor
        self.title.shadow    .color = value.isTinted ? .white : .black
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

struct AppSprite_Title_Previews: PreviewProvider {

    static private let SCENE_SIZE = CGSize(width: 300, height: 200)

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

            let (title1, _, _, _, _) = AppSprite.TitleComposition(
                title: "Some Title",
                bckground: ColorHSBValue(0.5, 0.5, 0.9, 1.0))
            title1.position = CGPoint(
                x: self.frame.width  / 2,
                y: self.frame.height / 2 + 20)
            title1.isHidden = false
            self.addChild(title1)

            let (title2, _, _, _, _) = AppSprite.TitleComposition(
                title: "Some Long Long Long Long Long Long Title",
                bckground: ColorHSBValue(0.5, 0.5, 0.3, 1.0))
            title2.position = CGPoint(
                x: self.frame.width  / 2,
                y: self.frame.height / 2 - 20)
            title2.isHidden = false
            self.addChild(title2)
        }

    }

    static public var previews: some View {
        SpriteView(
            scene: PreviewScene(),
            options: [.allowsTransparency]
        ).frame(width: SCENE_SIZE.width, height: SCENE_SIZE.height)
    }

}
