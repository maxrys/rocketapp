
/* ################################################################## */
/* ### Copyright © 2024—2026 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import os
import SwiftUI

struct TaskAppsAddDefault {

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

                    let (bundleID, cellAddress) = bundleID_cellAddress_pair
                    let progress = index.progress(
                        max: count - 1
                    )

                    guard
                        let embeddedApp = embeddedApps[bundleID],
                        let appValue = AppValue(embeddedApp)
                    else {
                        continue
                    }

                    let sector = cellAddress.sector
                    let cellID = CellIDValue(
                        rowNum: CellIDValue.Index(cellAddress.rowNum),
                        colNum: CellIDValue.Index(cellAddress.colNum)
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
                        "TaskAppsAddDefault (\(index + 1) from \(count) | " +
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
