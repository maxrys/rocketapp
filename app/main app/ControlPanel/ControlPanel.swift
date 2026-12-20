
/* ################################################################## */
/* ### Copyright © 2026—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SwiftUI

struct ControlPanel: View {

    @Environment(\.appState)   private var appState
    @Environment(\.isEditMode) private var isEditMode

    public var body: some View {
        ProfilePanel()
            .padding(.horizontal, 15)
            .padding(.vertical  , 12)
            .frame(maxWidth: .infinity)
            .windowChamelionBackground(
                backgroundTint    : Color.ctrlPanel.background,
                backgroundTintDark: Color.ctrlPanel.background,
                opacity    : 0.7,
                opacityDark: 0.4
            )
            .overlay(alignment: .leading) {
                self.WindowButtons()
            }
            .overlay(alignment: .trailing) {
                self.ButtonCloseSettingsView()
                    .offset(x: -12)
            }
            .overlay(alignment: .bottom) {
                ShadowLine()
                    .offset(y: 5)
            }
    }

    @ViewBuilder private func WindowButtons() -> some View {
        if (self.appState.currentProfile.isShowWinTitleButtons) {
            VStack(spacing: 5) {
                WindowButton(kind: .close      , onClick: { NSWindow.get(ThisApp.WINDOW_MAIN_ID)?.hide() } )
                WindowButton(kind: .miniaturize, onClick: { NSWindow.get(ThisApp.WINDOW_MAIN_ID)?.miniaturize() } )
                WindowButton(kind: .zoom       , onClick: { NSWindow.get(ThisApp.WINDOW_MAIN_ID)?.zoom() } )
            }.padding(7)
        }
    }

    @ViewBuilder private func ButtonCloseSettingsView() -> some View {
        ButtonRound(
            label     : { Image(systemName: "checkmark.circle") },
            foreground: { Color.ctrlPanel.buttonText },
            background: { Color.ctrlPanel.buttonBackground }
        ) { self.isEditMode.value = false }
    }

}



/* ############################################################# */
/* ########################## PREVIEW ########################## */
/* ############################################################# */

#Preview {
    Previewer {
        ControlPanel()
            .frame(width: 600, height: 100, alignment: .top)
            .environment(\.isEditMode, ValueState<Bool>(true))
    }
}
