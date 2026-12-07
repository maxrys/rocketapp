
/* ############################################################# */
/* ### Copyright © 2026 Maxim Rysevets. All rights reserved. ### */
/* ############################################################# */

import os
import SwiftUI
import SwiftData

@Observable final class AppState {

    enum FoundProfileKind: String {
        case userDefault = "UserDefault"
        case embedded    = "Embedded"
        case first       = "First"
        case newEmbedded = "New Embedded"
        case new         = "New"
        case existing    = "Existing"
    }

    public private(set) var currentProfile: ProfileValue!

    private var profiles: [
        ProfileID: ProfileValue
    ] = [:]

    internal var cells = CellsDataSource()

    @ObservationIgnored public var cellsIsEmpty: Bool {
        self.cells.isEmpty
    }

    static let shared = AppState()

    private init() {
        self.profiles[ThisApp.EMBEDDED_PROFILE_ID] = ProfileValue()
        self.currentProfile = self.profiles[ThisApp.EMBEDDED_PROFILE_ID]
    }

    func cellsReload() {
     // TaskAppsLoad.run(
     //     profileID: self.currentProfile.ID
     // )
    }

    func profileSelect(_ ID: ProfileID) -> ProfileValue? {
        self.profiles[ID]
    }

    func profileInsert(_ profile: ProfileValue, kind: FoundProfileKind) -> Bool {
     // if (profile.modelInsert()) {
     //     self.profiles[profile.ID] = profile
     //     Logger.customLog("Profile (ID: \(profile.ID) | kind: \(kind)) has been inserted.")
     //     return true
     // }
        return false
    }

    func profileDelete(_ ID: ProfileID) -> ProfileID? {
     // if (ProfileValue.modelDelete(ID)) {
     //     self.profiles[ID] = nil
     //     Logger.customLog("Profile (ID: \(ID)) has been deleted.")
     //     self.profileFindAndActivate()
     //     return self.currentProfile.ID
     // }
        return nil
    }

    func cellValueSelect(_ cellID: CellIDValue) -> CellValue? {
        self.cells[cellID]
    }

    func cellValueInsert(_ cellID: CellIDValue, _ cellValue: CellValue) {
        switch cellValue {
            case .main, .mini:
                self.cells[cellID] = cellValue
             // Task {
             //     _ = cellValue.modelInsert(cellID, self.currentProfile.ID)
             // }
        }
    }

    func cellValueDelete(_ cellID: CellIDValue) {
        self.cells[cellID] = nil
     // Task {
     //     _ = CellValue.modelDelete(cellID, self.currentProfile.ID)
     // }
    }

    func appValueSelect(_ cellID: CellIDValue, from keyPath: CellValuePath? = nil) -> AppValue? {
        switch self.cellValueSelect(cellID) {
            case .none:
                return nil
            case .main(let appValue):
                return appValue
            case .mini(let miniGrid):
                if let keyPath, let appValue = miniGrid[keyPath: keyPath] {
                    return appValue
                } else {
                    return nil
                }
        }
    }

    func appValueInsert(_ cellID: CellIDValue, _ appValue: AppValue, to keyPath: CellValuePath? = nil) {
        if let keyPath {
            switch self.cellValueSelect(cellID) {
                case .none, .main:
                    self.cellValueInsert(
                        cellID, .mini(
                            .init(keyPath: keyPath, value: appValue)
                        )
                    )
                case .mini(var miniGrid):
                    miniGrid[keyPath: keyPath] = appValue
                    self.cellValueInsert(
                        cellID, .mini(miniGrid)
                    )
            }
        } else {
            self.cellValueInsert(
                cellID, .main(appValue)
            )
        }
    }

    func appValueDelete(_ cellID: CellIDValue, from keyPath: CellValuePath? = nil) {
        if let keyPath {
            if case .mini(var miniGrid) = self.cellValueSelect(cellID) {
                miniGrid[keyPath: keyPath] = nil
                if (miniGrid.isEmpty)
                     { self.cellValueDelete(cellID) }
                else { self.cellValueInsert(cellID, .mini(miniGrid)) }
            }
        } else {
            self.cellValueDelete(cellID)
        }
    }

}
