
/* ################################################################## */
/* ### Copyright © 2026—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SwiftUI

struct WindowButton: View {

    enum Kind {
        case close
        case miniaturize
        case zoom
        case fullScreen
    }

    @State fileprivate var isHovering = false

    var image: Image {
        switch self.kind {
            case .close      : .init("Window Button Close")
            case .miniaturize: .init("Window Button Miniaturize")
            case .zoom       : .init("Window Button Zoom")
            case .fullScreen : .init("Window Button FullScreen")
        }
    }

    private let kind: Kind
    private let size: CGFloat
    private let onClick: () -> Void

    init(
        kind: Kind,
        size: CGFloat = 12,
        onClick: @escaping () -> Void
    ) {
        self.kind = kind
        self.size = size
        self.onClick = onClick
    }

    public var body: some View {
        let shape = Circle()
        Button { self.onClick() } label: {
            self.image
                .resizable()
                .frame(width: self.size, height: self.size * 2)
                .offset(y: self.isHovering ? -self.size / 2 : self.size / 2)
                .frame(width: self.size, height: self.size)
                .clipped()
                .clipShape   (              shape)
                .contentShape(              shape)
                .contentShape(.focusEffect, shape)
        }
        .buttonStyle(.plain)
        .pointerStyle(.link)
        .onHover { isHovering in
            self.isHovering = isHovering
        }
    }

}



/* ############################################################# */
/* ########################## PREVIEW ########################## */
/* ############################################################# */

@available(macOS 14.0, *) #Preview {
    Previewer(padding: 20) {
        HStack(spacing: 5) {
            WindowButton(kind: .close      , onClick: { } )
            WindowButton(kind: .miniaturize, onClick: { } )
            WindowButton(kind: .zoom       , onClick: { } )
            WindowButton(kind: .fullScreen , onClick: { } )
        }
    }
}
