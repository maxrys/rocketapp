
/* ############################################################# */
/* ### Copyright © 2026 Maxim Rysevets. All rights reserved. ### */
/* ############################################################# */

import os
import SwiftUI
import SwiftData

@Observable final class AppState {

    enum FoundProfileKind: String {
        case userDefault = "UserDefault"
        case first       = "First"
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

    @ObservationIgnored var profileNewID: ProfileID {
        self.profiles.reduce(into: ProfileID(0)) { (result, item) in
            result = max(result, item.value.ID)
        } + 1
    }

    @ObservationIgnored var profilesList: [ProfileID: ProfileTitle] {
        self.profiles.reduce(into: [ProfileID: ProfileTitle]()) { (result, item) in
            if (item.value.title.isEmpty != true) { result[item.value.ID] =     "\(item.value.title)" }
            if (item.value.title.isEmpty == true) { result[item.value.ID] = "ID: \(item.value.ID)" }
        }
    }

    static let shared = AppState()

    private init() {
        self.profiles = ProfileValue.modelSelectAll()
        self.profileFindAndActivate(
            isOnInit: true
        )
    }

    private func profileFindAndActivate(isOnInit: Bool = false) {
        /* load the last used profile */
        if let ID = UserDefaults.standard.object(forKey: "profileID") as? ProfileID {
            if let profile = self.profiles[ID] {
                if (self.profileSetCurrent(profile.ID, isOnInit: isOnInit, isRegisterToDefaults: false, kind: .userDefault)) {
                    return
                }
            }
        }
        /* load first profile */
        if let profile = self.profiles.sorted(order: .valueAscending).first?.value {
            if (self.profileSetCurrent(profile.ID, isOnInit: isOnInit, kind: .first)) {
                return
            }
        }
        /* seed and load new profile */
        let newProfile = ProfileValue.generateNewProfile(ID: 1)
        if (self.profileInsert(newProfile, kind: .new)) {
            if (self.profileSetCurrent(newProfile.ID, isOnInit: isOnInit, kind: .new)) {
                return
            }
        }
        /* else */
        let alert = NSAlert()
        alert.messageText = "The application will be force closed."
        alert.informativeText = "Unable to set profile!"
        alert.alertStyle = .critical
        alert.addButton(withTitle: "ОК")
        alert.runModal()
        NSApp.terminate(nil)
    }

    func profileSetCurrent(
        _ ID: ProfileID,
        isOnInit: Bool = false,
        isRegisterToDefaults: Bool = true,
        isReloadCells: Bool = true,
        kind: FoundProfileKind
    ) -> Bool {
        if let profile = self.profiles[ID] {
            self.currentProfile = profile
            Logger.customLog("Profile (ID: \(ID) | kind: \(kind)) has been selected.")
            if (isRegisterToDefaults) {
                UserDefaults.standard.set(ID, forKey: "profileID")
                Logger.customLog("Profile (ID: \(ID) | kind: \(kind)) has been added to UserDefaults.")
            }
            let isEmptyOnInit = isOnInit && CellValue.modelSelectCount(
                profileID: profile.ID
            ) == 0
            if (isReloadCells && !isEmptyOnInit) {
                self.cellsReload()
            }
            return true
        } else {
            return false
        }
    }

    func cellsReload() {
        TaskAppsLoad.run(
            profileID: self.currentProfile.ID
        )
    }

    func profilesCount() -> Int {
        self.profiles.count
    }

    func profileSelect(_ ID: ProfileID) -> ProfileValue? {
        self.profiles[ID]
    }

    func profileInsert(_ profile: ProfileValue, kind: FoundProfileKind) -> Bool {
        if (profile.modelInsert()) {
            self.profiles[profile.ID] = profile
            Logger.customLog("Profile (ID: \(profile.ID) | kind: \(kind)) has been inserted.")
            return true
        }
        return false
    }

    func profileDelete(_ ID: ProfileID) -> ProfileID? {
        if (ProfileValue.modelDelete(ID)) {
            self.profiles[ID] = nil
            Logger.customLog("Profile (ID: \(ID)) has been deleted.")
            self.profileFindAndActivate()
            return self.currentProfile.ID
        }
        return nil
    }

    func cellValueSelect(_ cellID: CellIDValue) -> CellValue? {
        self.cells[cellID]
    }

    func cellValueInsert(_ cellID: CellIDValue, _ cellValue: CellValue) {
        switch cellValue {
            case .main, .mini:
                self.cells[cellID] = cellValue
                Task {
                    _ = cellValue.modelInsert(cellID, self.currentProfile.ID)
                }
        }
    }

    func cellValueDelete(_ cellID: CellIDValue) {
        self.cells[cellID] = nil
        Task {
            _ = CellValue.modelDelete(cellID, self.currentProfile.ID)
        }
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
