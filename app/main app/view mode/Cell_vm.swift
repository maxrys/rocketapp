
/* ############################################################# */
/* ### Copyright © 2026 Maxim Rysevets. All rights reserved. ### */
/* ############################################################# */

import SwiftUI

struct Cell_viewMode: View, CellProtocol {

    @Environment(\.appState) private var appState

    internal let ID: CellIDValue
    internal let size: CGFloat
    internal var isVisible: Bool

    private var sizeCellMini: CGFloat { self.size / 2 }
    private var value: CellValue? {
        self.appState.cellValueSelect(self.ID)
    }

    init(
        ID: CellIDValue,
        size: CGFloat
    ) {
        self.ID = ID
        self.size = size
        self.isVisible = true
    }

    public var body: some View {
        ZStack {

            switch self.value {
                case .main:
                    self.MainCellView()
                case .mini:
                    Grid(alignment: .center, horizontalSpacing: 0, verticalSpacing: 0) {
                        GridRow {
                            self.MiniCellView(keyPath: \.cell1).id(1).hoverBehavior(.zIndex(to: 1))
                            self.MiniCellView(keyPath: \.cell2).id(2).hoverBehavior(.zIndex(to: 1))
                        }
                        GridRow {
                            self.MiniCellView(keyPath: \.cell3).id(3).hoverBehavior(.zIndex(to: 1))
                            self.MiniCellView(keyPath: \.cell4).id(4).hoverBehavior(.zIndex(to: 1))
                        }
                    }.scaleEffect(0.89)
                case .none:
                    Color.clear
            }

        }
        .frame(width: self.size, height: self.size)
        .hoverBehavior(.zIndex(to: 1))
    }

    @ViewBuilder private func MainCellView() -> some View {
        ZStack {
            if case .main(let appValue) = self.value {
                if let appURL = URL(string: appValue.path) {
                    Button {
                        NSWindow.hideWithAnimation(ThisApp.WINDOW_MAIN_ID)
                        NSApplication.open(appURL)
                    } label: {
                        AppIcon_viewMode(
                            name: appValue.name,
                            icon: appValue.resolvedIcon,
                            size: self.size
                        )
                    }
                    .buttonStyle(.plain)
                    .pointerStyle(.link)
                }
            }
        }.frame(
            width : self.size,
            height: self.size
        )
    }

    @ViewBuilder private func MiniCellView(keyPath: CellValuePath) -> some View {
        ZStack {
            if case .mini(let miniGrid) = self.value {
                if let appValue = miniGrid[keyPath: keyPath] {
                    if let appURL = URL(string: appValue.path) {
                        Button {
                            NSWindow.hideWithAnimation(ThisApp.WINDOW_MAIN_ID)
                            NSApplication.open(appURL)
                        } label: {
                            AppIcon_viewMode(
                                name: appValue.name,
                                icon: appValue.resolvedIcon,
                                size: self.sizeCellMini
                            )
                        }
                        .buttonStyle(.plain)
                        .pointerStyle(.link)
                    }
                }
            }
        }.frame(
            width : self.sizeCellMini,
            height: self.sizeCellMini
        )
    }

}
