
/* ############################################################# */
/* ### Copyright © 2026 Maxim Rysevets. All rights reserved. ### */
/* ############################################################# */

import SwiftUI

struct MainScene: View, BackgroundColorProtocol {

    @Environment(\.colorScheme)          internal var colorScheme
    @Environment(\.windowBackground)     internal var background
    @Environment(\.windowBackgroundDark) internal var backgroundDark
    @Environment(\.appState)             internal var appState
    @Environment(\.processState)         internal var processState
    @Environment(\.isEditMode)           internal var isEditMode

    @State private var isHovering = false
    @State private var mainViewSize: CGSize = .zero

    private var gridInfo: GridInfo

    init(gridInfo: GridInfo) {
        self.gridInfo = gridInfo
    }

    public var body: some View {
        VStack(spacing: 0) {

            if (self.isEditMode.value) {
                ControlPanel()
                    .zIndex(1)
            }
            if (self.appState.cellsIsEmpty && self.isEditMode.value == false) {
                self.NoOneAppView()
            } else {
                AppGrid(
                    gridInfo: self.gridInfo,
                    mainViewSize: self.$mainViewSize
                )
                .onTapGesture {
                    if (self.isEditMode.value == false) {
                        if (self.appState.currentProfile.isHideOnMisclick) {
                            NSWindow.hideWithAnimation(ThisApp.WINDOW_MAIN_ID)
                        }
                    }
                }
            }

        }
        .frame(
            minWidth:
                self.isEditMode.value ?
                    ThisApp.WINDOW_FRAME_EDIT_MODE_MIN.width :
                    (self.appState.cellsIsEmpty ?
                        ThisApp.WINDOW_FRAME_VIEW_MODE_WHEN_NO_APPS_MIN.width :
                        ThisApp.WINDOW_FRAME_VIEW_MODE_MIN.width
                    ),
            maxWidth : .infinity,
            minHeight:
                self.isEditMode.value ?
                    ThisApp.WINDOW_FRAME_EDIT_MODE_MIN.height :
                    (self.appState.cellsIsEmpty ?
                        ThisApp.WINDOW_FRAME_VIEW_MODE_WHEN_NO_APPS_MIN.height :
                        ThisApp.WINDOW_FRAME_VIEW_MODE_MIN.height
                    ),
            maxHeight: .infinity
        )
        .onGeometryChange(for: CGSize.self) { geometryProxy in geometryProxy.size } action: { size in
            self.mainViewSize = size
        }
        .background {
            self.backgroundCurrent().color
        }
        .overlay(alignment: .topTrailing) {
            if (self.isEditMode.value == false) {
                self.ButtonOpenSettingsView()
                    .padding(15)
                    .opacity(self.isHovering ? 1 : 0)
            }
        }
        .overlay {
            if (self.processState.inProgress) {
                ProcessPanel()
            }
        }
        .onHover { isHovering in
            self.isHovering = isHovering
        }
    }

    @ViewBuilder fileprivate func NoOneAppView() -> some View {
        СhameleonView(radius: 30, minOpacity: 0.7, shadowRadius: 0, isFlat: true) {
            VStack(spacing: 15) {
                Text(ThisApp.MESSAGE_NO_APPLICATIONS)
                    .font(.system(size: 15, weight: .bold))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: true)
                Button { self.isEditMode.value = true } label: {
                    СhameleonView(shadowRadius: 3) {
                        Text(ThisApp.MESSAGE_OPEN_SETTINGS)
                            .font(.system(size: 14))
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: true)
                            .padding(.horizontal, 30)
                            .padding(.vertical  , 10)
                    }
                }
                .buttonStyle(.plain)
                .pointerStyle(.link)
            }.padding(20)
        }.padding(20)
    }

    @ViewBuilder private func ButtonOpenSettingsView() -> some View {
        ButtonRound(
            label     : { Image(systemName: "gearshape.circle") },
            foreground: { self.backgroundCurrentAccent(minOpacity: 0.5).color },
            background: { Color.clear },
        ) { self.isEditMode.value = true }
    }

}



/* ############################################################# */
/* ########################## PREVIEW ########################## */
/* ############################################################# */

#Preview {
    let gridInfo = GridInfo(
        onClickApp          : {   _ in },
        onClickAppInsert    : {   _ in },
        onClickAppDelete    : {   _ in },
        onAppDrop           : { _,_ in },
        onAppDropFromOutside: { _,_ in }
    )
    Previewer {
        MainScene(gridInfo: gridInfo)
            .NoOneAppView()
            .environment(\.isEditMode, ValueState(false))
    }
}
