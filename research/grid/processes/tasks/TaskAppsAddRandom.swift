
/* ################################################################## */
/* ### Copyright © 2024—2026 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import os
import SwiftUI

struct TaskAppsAddRandom {

    static let MINIMUM_TASK_EXECUTION_TIME: UInt64 = 2_000_000_000

    public static func run() {

        let state = ProcessState.shared
        state.isCencellable = true

        guard !state.inProgress else {
            return
        }

        ProcessState.shared.task = Task {

            let process: () async -> Void = {
                let embeddedApps = PL_embeddedApps.selectList()
                let defaultProfileApps = PL_defaultProfileApps.selectList()
                let count = defaultProfileApps.count
                for (index, bundleID_cellAddress_pair) in defaultProfileApps.enumerated() {

                    if (Task.isCancelled) {
                        return
                    }

                    let (bundleID, _) = bundleID_cellAddress_pair
                    let progress = index.progress(
                        max: count - 1
                    )

                    guard
                        let embeddedApp = embeddedApps[bundleID],
                        let appValue = AppValue(embeddedApp)
                    else {
                        continue
                    }

                    let sector: CellAddressValue.Index = (0 ... 4).randomElement() ?? 0
                    let cellID = await CellIDValue(
                        rowNum: (0 ... ThisApp.GRID_ROWS - 1).randomElement() ?? 0,
                        colNum: (0 ... ThisApp.GRID_COLS - 1).randomElement() ?? 0
                    )

                    await MainActor.run {

                        AppState.shared.appValueInsert(
                            cellID, appValue,
                            to: CellAddressValue.sectorToKeyPath(
                                sector: sector
                            )
                        )

                        state.report.insert(
                            "#\(cellID.rowNum):\(cellID.colNum):\(sector): \(appValue.name)", at: 0
                        )

                        state.progress = progress

                    }

                    Logger.customLog(
                        "TaskAppsAddRandom (\(index + 1) from \(count) | " +
                        "\(Int(progress * 100))%%) " +
                        "for cell \"\(cellID.rowNum):\(cellID.colNum):\(sector)\" was done"
                    )

                }
            }

            await MainActor.run {
                state.inProgress = true
                state.progress = 0
                state.report.removeAll()
            }

            async let processResult: Void = process()
            async let reliableDelay: Void = await Task.sleep(
                nanoseconds: Self.MINIMUM_TASK_EXECUTION_TIME
            )

            let _ = try? await (
                processResult,
                reliableDelay
            )

            await MainActor.run {
                state.inProgress = false
                state.report.removeAll()
            }

        }
    }

}
