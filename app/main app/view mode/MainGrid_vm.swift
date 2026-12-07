
/* ############################################################# */
/* ### Copyright © 2026 Maxim Rysevets. All rights reserved. ### */
/* ############################################################# */

import SwiftUI

struct MainGrid_viewMode: View {

    @Environment(\.appState) private var appState

    private let cellSize: CGFloat
    private let cellSpacing: CGFloat

    init(
        cellSize: CGFloat,
        cellSpacing: CGFloat
    ) {
        self.cellSize = cellSize
        self.cellSpacing = cellSpacing
    }

    private var gridSource: GridCustom.DataSource {
        var result = GridCustom.DataSource()
        for (cellID, _) in self.appState.cells {
            result[cellID] = Cell_viewMode(
                ID: cellID,
                size: self.cellSize
            )
        }
        return result
    }

    public var body: some View {
        GridCustom(
            data: self.gridSource,
            cellSize: self.cellSize,
            cellSpacing: self.cellSpacing,
            isSticky: self.appState.currentProfile.isStickyGrid,
            gridType: appState.currentProfile.isShowIconTitle ?
                .grid :
                .lazyVGrid
        )
    }

}



/* ############################################################# */
/* ########################## PREVIEW ########################## */
/* ############################################################# */

#Preview {
    MainGrid_viewMode(
        cellSize   : CGFloat(ThisApp.CELL_SIZE_DEFAULT),
        cellSpacing: CGFloat(ThisApp.CELL_SPACING_DEFAULT)
    ).frame(width: 300)
}
