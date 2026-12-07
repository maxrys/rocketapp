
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

    @ObservationIgnored var profileNewID: ProfileID {
        self.profiles.isEmpty ?
            ThisApp.EMBEDDED_PROFILE_ID + 1 :
            self.profiles.reduce(into: ProfileID()) { (result, item) in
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
        self.profileFindAndActivate()
    }

    private func profileFindAndActivate() {
        /* load the last used profile */
        if let ID = UserDefaults.standard.object(forKey: "profileID") as? ProfileID {
            if let profile = self.profiles[ID] {
                if (self.profileSetCurrent(profile.ID, isRegisterToDefaults: false, kind: .userDefault)) {
                    return
                }
            }
        }
        /* load embedded profile */
        if let profile = self.profiles[ThisApp.EMBEDDED_PROFILE_ID] {
            if (self.profileSetCurrent(profile.ID, kind: .embedded)) {
                return
            }
        }
        /* load first profile */
        if let profile = self.profiles.sorted(order: .valueAscending).first?.value {
            if (self.profileSetCurrent(profile.ID, kind: .first)) {
                return
            }
        }
        /* seed and load embedded profile */
        if (self.profileInsert(ProfileValue.embeddedProfile, kind: .newEmbedded)) {
            if (self.profileSetCurrent(ProfileValue.embeddedProfile.ID, kind: .newEmbedded)) {
                return
            }
        }
        /* else */
        fatalError("Unable to set profile!")
    }

    func profileSetCurrent(
        _ ID: ProfileID,
        isRegisterToDefaults: Bool = true,
        isUpdateCells: Bool = true,
        kind: FoundProfileKind
    ) -> Bool {
        if let profile = self.profiles[ID] {
            self.currentProfile = profile
            Logger.customLog("Profile (ID: \(ID) | kind: \(kind)) has been selected.")
            if (isRegisterToDefaults) {
                UserDefaults.standard.set(ID, forKey: "profileID")
                Logger.customLog("Profile (ID: \(ID) | kind: \(kind)) has been added to UserDefaults.")
            }
            if (isUpdateCells) {
                self.cellsReload()
            }
            return true
        }
        return false
    }

    func cellsReload() {
        TaskAppsLoad.run(
            profileID: self.currentProfile.ID
        )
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

    func onDrag(_ cellID: CellIDValue, from keyPathFrom: CellValuePath? = nil) -> NSItemProvider {
        NSItemProvider(
            object: AppDragValue(
                cellID: cellID,
                keyPath: keyPathFrom
            )
        )
    }

    func onDrop(_ cellID: CellIDValue, _ providers: [NSItemProvider], to keyPathTo: CellValuePath? = nil) -> Bool {
        if let provider = providers.first {
            provider.loadItem(forTypeIdentifier: "public.item", options: nil) { (item, error) in
                if let error = error {
                    Logger.customLog("onDropApp error: \(error.localizedDescription)")
                    return
                }
                Task { @MainActor in
                    if let appURL = item as? URL {
                        if let appValue = AppValue(appURL) {
                            self.appValueInsert(cellID, appValue, to: keyPathTo)
                        }
                    }
                }
            }
            provider.loadObject(ofClass: AppDragValue.self) { object, error in
                if let error = error {
                    Logger.customLog("onDropApp error: \(error.localizedDescription)")
                    return
                }
                Task { @MainActor in
                    if let appDragValue = object as? AppDragValue {
                        if let cellValueFrom = self.cellValueSelect(appDragValue.cellID) {
                            switch appDragValue.from {
                                case .`mini_#1`, .`mini_#2`, .`mini_#3`, .`mini_#4`:
                                    if case .mini(var miniGridFrom) = cellValueFrom {
                                        if let keyPathFrom = appDragValue.keyPathFrom {
                                            if let appValueFrom = miniGridFrom[keyPath: keyPathFrom] {
                                                miniGridFrom[keyPath: keyPathFrom] = nil
                                                if (miniGridFrom.isEmpty)
                                                     { self.cellValueDelete(appDragValue.cellID) }
                                                else { self.cellValueInsert(appDragValue.cellID, .mini(miniGridFrom)) }
                                                self.appValueInsert(cellID, appValueFrom, to: keyPathTo)
                                            }
                                        }
                                    }
                                case .`main_#0`:
                                    if case .main(let appValueFrom) = cellValueFrom {
                                        self.cellValueDelete(appDragValue.cellID)
                                        self.appValueInsert(cellID, appValueFrom, to: keyPathTo)
                                    }
                            }
                        }
                    }
                }
            }
            return true
        }
        return false
    }


}
