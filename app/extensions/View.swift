
/* ################################################################## */
/* ### Copyright © 2026—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SwiftUI

enum Flexibility {

    case none
    case size(CGFloat)
    case infinity

}

extension View {

    @ViewBuilder func flexibility(_ value: Flexibility = .none) -> some View {
        switch value {
            case .size(let size): self.frame(width: size)
            case .infinity      : self.frame(maxWidth: .infinity)
            case .none          : self
        }
    }

    @ViewBuilder func ignoresSafeArea(isIgnore: Bool = true, _ regions: SafeAreaRegions = .all, edges: Edge.Set = .all) -> some View {
        if (isIgnore)
             { self.ignoresSafeArea(regions, edges: edges) }
        else { self }
    }

    @ViewBuilder func onPressEnter(_ action: @escaping () -> Void) -> some View {
        self.onKeyPress(phases: .down) { press in
            if (press.key == .return) { action() }
            return .ignored
        }
    }

    @ViewBuilder func onPressEnterOrSpace(_ action: @escaping () -> Void) -> some View {
        self.onKeyPress(phases: .down) { press in
            if (press.key == .return || press.key == .space) { action() }
            return .ignored
        }
    }

    @ViewBuilder func onAppBecomeBackground(_ action: @escaping () -> Void) -> some View {
        self.onReceive(
            NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification),
            perform: { _ in
                action()
            }
        )
    }

    @ViewBuilder func onAppBecomeForeground(_ action: @escaping () -> Void) -> some View {
        self.onReceive(
            NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification),
            perform: { _ in
                action()
            }
        )
    }

}



/* ################################# */
/* ### windowChamelionBackground ### */
/* ################################# */

extension View {

    @ViewBuilder func windowChamelionBackground(
        windowID          : String? = nil,
        isIgnoreSafeArea  : Bool = true,
        backgroundTint    : Color = .NS[.windowBackgroundColor],
        backgroundTintDark: Color = .NS[.windowBackgroundColor],
        opacity           : Double = 0.7,
        opacityDark       : Double = 0.7,
        material          : Material = .ultraThinMaterial
    ) -> some View {
        self.ignoresSafeArea(isIgnore: isIgnoreSafeArea)
            .background(
                ChamelionBackground(
                    backgroundTint             : backgroundTint    .opacity(opacity),
                    backgroundTintDark         : backgroundTintDark.opacity(opacityDark),
                    backgroundColorFallback    : backgroundTint,
                    backgroundColorDarkFallback: backgroundTintDark,
                    material                   : material
                )
            )
            .onAppear {
                if let windowID = windowID, let window = NSWindow.get(windowID) {
                    window.backgroundColor = .clear
                    window.alphaValue = 1.0
                }
            }
    }

}

struct ChamelionBackground: View {

    @Environment(\.colorScheme) private var colorScheme

    let backgroundTint: Color
    let backgroundTintDark: Color
    let backgroundColorFallback: Color
    let backgroundColorDarkFallback: Color
    let material: Material

    public var body: some View {
        if #available(macOS 12.0, *) {
            if (self.colorScheme == .dark)
                 { Rectangle().fill(self.material).overlay { self.backgroundTintDark } }
            else { Rectangle().fill(self.material).overlay { self.backgroundTint     } }
        } else {
            if (self.colorScheme == .dark)
                 { self.backgroundColorDarkFallback }
            else { self.backgroundColorFallback     }
        }
    }

}
