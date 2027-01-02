
/* ################################################################## */
/* ### Copyright © 2026—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import os
import SwiftUI

struct TaskAppsLoad {

    public static func run(profileID: ProfileID) {

        let state = ProcessState.shared
        state.isCencellable = false

        if (state.inProgress) {
            state.task?.cancel()
        }

        ProcessState.shared.task = Task {

            let process: @MainActor () async -> Void = {

                let data: CellsDataSource = CellValue.modelSelect(
                    profileID: profileID
                )

                await MainActor.run {
                    AppState.shared.cells = [:]
                }

                for (index, cellID_cellValue_pair) in data.enumerated() {

                    let (cellID, cellValue) = cellID_cellValue_pair
                    let progress = index.progress(
                        begin: 0,
                        end: data.count - 1
                    )

                    await MainActor.run {

                        AppState.shared.cells[cellID] = cellValue

                        switch cellValue {
                            case .main(let appValue):
                                state.report.insert(
                                    "#\(cellID.rowNum):\(cellID.colNum): \(appValue.name)", at: 0
                                )
                            case .mini(let miniGrid):
                                var names: [String] = []
                                if let appValue = miniGrid.cell1 { names.append(appValue.name) }
                                if let appValue = miniGrid.cell2 { names.append(appValue.name) }
                                if let appValue = miniGrid.cell3 { names.append(appValue.name) }
                                if let appValue = miniGrid.cell4 { names.append(appValue.name) }
                                state.report.insert(
                                    "#\(cellID.rowNum):\(cellID.colNum): \(names.joined(separator: ","))", at: 0
                                )
                        }

                        state.progress = progress
                    }

                    Logger.customLog(
                        "TaskAppsLoad (\(index + 1) from \(data.count) | " +
                        "\(Int(progress * 100))%%) " +
                        "for cell with ID = \"\(cellID)\" was done"
                    )

                }
            }

            await MainActor.run {
                state.inProgress = true
                state.progress = 0
                state.report.removeAll()
            }

            await process()

            await MainActor.run {
                state.inProgress = false
                state.report.removeAll()
            }

            NotificationCenter.default.post(
                name: NSNotification.Name("onFinishCellsReload"),
                object: nil
            )

        }
    }

}
