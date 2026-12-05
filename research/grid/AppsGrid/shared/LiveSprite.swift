
/* ################################################################## */
/* ### Copyright © 2024—2026 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SpriteKit

class LiveSprite: SKSpriteNode {

    enum InteractionShape {
        case rectangle
        case circle
    }

    struct Chain {

        private var references: [WeakValue<LiveSprite>] = []

        public private(set) var nodes: [LiveSprite] {
            get { self.references.compactMap(\.value) }
            set { self.references = newValue.map(WeakValue<LiveSprite>.init) }
        }

        public var root: LiveSprite? {
            self.references.first?.value
        }

        public init(_ parents: [LiveSprite], _ main: LiveSprite) {
            self.nodes = parents + [main]
        }

        public init(_ main: LiveSprite) {
            self.nodes = [main]
        }

    }

    internal lazy var chain = Chain(self)
    internal var address = CellAddressValue(raw: 0)
    internal var cursor: NSCursor = .arrow
    internal var interactionShape: InteractionShape = .rectangle

    public init(texture: SKTexture?, parents: [LiveSprite] = []) {
        super.init(texture: texture, color: .clear, size: .zero)
        if (!parents.isEmpty)
             { self.chain = Chain(parents, self) }
        else { self.chain = Chain(self) }
    }

    public init(color: NSColor, parents: [LiveSprite] = []) {
        super.init(texture: nil, color: color, size: .zero)
        if (!parents.isEmpty)
             { self.chain = Chain(parents, self) }
        else { self.chain = Chain(self) }
    }

    public required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}
