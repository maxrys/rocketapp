
/* ################################################################## */
/* ### Copyright © 2026—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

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
                    .zIndex(100)
                    .gesture(WindowDragGesture())
            }

            if (self.appState.cellsIsEmpty && !self.isEditMode.value) {
                if (!self.processState.inProgress) {
                    self.NoOneAppView()
                }
            } else {
                AppGrid(
                    gridInfo: self.gridInfo,
                    mainViewSize: self.$mainViewSize
                ).padding(.top, self.isEditMode.value ? 0 : 20)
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
        .overlay(alignment: .topLeading) {
            if (!self.isEditMode.value) {
                if (!self.processState.inProgress) {
                    self.WindowTitleView()
                        .opacity(self.isHovering ? 1 : 0)
                }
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

    @ViewBuilder private func WindowTitleView() -> some View {
        HStack(alignment: .top, spacing: 10) {
            if (self.appState.currentProfile.isShowWinTitleButtons) {
                VStack(spacing: 5) {
                    WindowButton(kind: .close      , onClick: { NSWindow.get(ThisApp.WINDOW_MAIN_ID)?.hide() } )
                    WindowButton(kind: .miniaturize, onClick: { NSWindow.get(ThisApp.WINDOW_MAIN_ID)?.miniaturize() } )
                    WindowButton(kind: .zoom       , onClick: { NSWindow.get(ThisApp.WINDOW_MAIN_ID)?.zoom() } )
                }
            }
            self.WindowTitle_Title()
            self.WindowTitle_ButtonOpenSettingsView()
        }.padding(7)
    }

    @ViewBuilder private func WindowTitle_Title() -> some View {
        Capsule()
            .fill(
                ImagePaint(
                    image: Image("Window Title Background"),
                    scale: 0.5
                )
            )
            .foregroundStyle(self.backgroundCurrentAccent(minOpacity: 0.2, maxOpacity: 0.5).color)
            .frame(height: 15)
            .gesture(WindowDragGesture())
    }

    @ViewBuilder private func WindowTitle_ButtonOpenSettingsView() -> some View {
        ButtonRound(
            label     : { Image(systemName: "gearshape.circle") },
            foreground: { self.backgroundCurrentAccent(minOpacity: 0.5).color },
            background: { Color.clear },
            size      : 15
        ) { self.isEditMode.value = true }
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
        onAppDropFromOutside: { _,_ in },
        onMisclick          : {}
    )
    Previewer {
        MainScene(gridInfo: gridInfo)
            .NoOneAppView()
            .environment(\.isEditMode, ValueState(false))
    }
}
