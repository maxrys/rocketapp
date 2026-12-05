
/* ################################################################## */
/* ### Copyright © 2024—2026 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SpriteKit

class LiveRootSprite: LiveSprite {

    enum InteractionShape {
        case rectangle
        case circle
    }

    internal var isDraggable: Bool { false }
    internal var isDroppable: Bool { false }
    internal var acceptTypes: [SKSpriteNode.Type] { [] }
    internal var gridInfo: GridInfo?
    internal var interactionShape: InteractionShape = .rectangle

    internal func onMouseHover(sprite: LiveSprite) {}
    internal func onMouseLeave(sprite: LiveSprite) {}
    internal func onClick(sprite: LiveSprite) {}
    internal func onDrop(to: LiveRootSprite) {}

}

protocol WithOnChangeCellSize        { func onChangeCellSize       (_ value: UInt) }
protocol WithOnChangeCellSpacing     { func onChangeCellSpacing    (_ value: UInt) }
protocol WithOnChangeIconOnHoverZoom { func onChangeIconOnHoverZoom(_ value: Decimal) }
protocol WithOnChangeIsShowIconTitle { func onChangeIsShowIconTitle(_ value: Bool) }
protocol WithOnChangeBackground      { func onChangeBackground     (_ value: ColorHSBValue) }
