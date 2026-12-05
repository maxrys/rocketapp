
/* ################################################################## */
/* ### Copyright © 2024—2026 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import os
import SwiftUI

struct TaskDummy {

    public static func run() {

        let state = ProcessState.shared
        state.isCencellable = false

        guard !state.inProgress else {
            return
        }

        ProcessState.shared.task = Task.detached {

            let process: () async -> Void = {
                if (Task.isCancelled) {
                    return
                }
                let count = 10
                for index in 0 ..< count {
                    let progress = index.progress(
                        max: count - 1
                    )
                    try? await Task.sleep(
                        nanoseconds: 500_000_000
                    )
                    await MainActor.run {
                        state.progress = progress
                    }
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

        }
    }

}
