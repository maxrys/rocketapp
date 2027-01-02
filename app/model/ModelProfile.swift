
/* ################################################################## */
/* ### Copyright © 2026—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import os
import AppKit
import SwiftData

@Model final class ModelProfile {

    typealias SELF = ModelProfile

    static let modelTitle = "Profile"

    @Attribute(.unique)
    public var id: ProfileID
    public var title: ProfileTitle
    public var cellSize: UInt = ThisApp.CELL_SIZE_DEFAULT
    public var cellSpacing: UInt = ThisApp.CELL_SPACING_DEFAULT
    public var iconOnHoverZoom: Decimal
    public var isShowIconTitle: Bool
    public var isHideOnMisclick: Bool
    public var isStickyGrid: Bool
    public var isShowWinTitleButtons: Bool
    public var background: String
    public var backgroundDark: String
    public var winFrameViewMode: String = ThisApp.WINDOW_FRAME_VIEW_MODE_DEFAULT.encode()
    public var winFrameEditMode: String = ThisApp.WINDOW_FRAME_EDIT_MODE_DEFAULT.encode()

    init(
        ID: ProfileID,
        title: ProfileTitle,
        cellSize: UInt,
        cellSpacing: UInt,
        iconOnHoverZoom: Decimal,
        isShowIconTitle: Bool,
        isHideOnMisclick: Bool,
        isStickyGrid: Bool,
        isShowWinTitleButtons: Bool,
        background: String,
        backgroundDark: String,
        winFrameViewMode: String,
        winFrameEditMode: String
    ) {
        self.id = ID
        self.title = title
        self.cellSize = cellSize
        self.cellSpacing = cellSpacing
        self.iconOnHoverZoom = iconOnHoverZoom
        self.isShowIconTitle = isShowIconTitle
        self.isHideOnMisclick = isHideOnMisclick
        self.isStickyGrid = isStickyGrid
        self.isShowWinTitleButtons = isShowWinTitleButtons
        self.background = background
        self.backgroundDark = backgroundDark
        self.winFrameViewMode = winFrameViewMode
        self.winFrameEditMode = winFrameEditMode
    }

    private static func predicate(ID: ProfileID) -> Predicate<SELF> {
        #Predicate<SELF> { item in
            item.id == ID
        }
    }

    @MainActor static func select(ID: ProfileID) -> SELF? {
        do {
            let modelContext = ModelContainer.shared.mainContext
            let fetchRequest = FetchDescriptor<SELF>(predicate: self.predicate(ID: ID))
            return try modelContext.fetch(fetchRequest).first
        } catch {
            Logger.customLog("Select \(SELF.modelTitle) error: \(error.localizedDescription)")
        }
        return nil
    }

    @MainActor static func selectAll() -> [ProfileID: SELF] {
        var result: [ProfileID: SELF] = [:]
        let modelContext = ModelContainer.shared.mainContext
        let fetchRequest = FetchDescriptor<SELF>()
        if let items = try? modelContext.fetch(fetchRequest) {
            items.forEach { item in
                result[item.id] = item
            }
        }
        return result
    }

    @MainActor @discardableResult static func insert(_ item: SELF) -> Bool {
        do {
            let modelContext = ModelContainer.shared.mainContext
            let fetchRequest = FetchDescriptor<SELF>(predicate: self.predicate(ID: item.id))
            if try modelContext.fetch(fetchRequest).isEmpty {
                modelContext.insert(item)
                try modelContext.save()
                return true
            }
        } catch {
            Logger.customLog("Insert \(SELF.modelTitle) error: \(error.localizedDescription)")
        }
        return false
    }

    @MainActor @discardableResult static func update(_ item: SELF, autoInsert: Bool = false) -> Bool {
        do {
            let modelContext = ModelContainer.shared.mainContext
            let fetchRequest = FetchDescriptor<SELF>(predicate: self.predicate(ID: item.id))
            if let itemToUpdate = try modelContext.fetch(fetchRequest).first {
                itemToUpdate.title                 = item.title
                itemToUpdate.cellSize              = item.cellSize
                itemToUpdate.cellSpacing           = item.cellSpacing
                itemToUpdate.iconOnHoverZoom       = item.iconOnHoverZoom
                itemToUpdate.isShowIconTitle       = item.isShowIconTitle
                itemToUpdate.isHideOnMisclick      = item.isHideOnMisclick
                itemToUpdate.isStickyGrid          = item.isStickyGrid
                itemToUpdate.isShowWinTitleButtons = item.isShowWinTitleButtons
                itemToUpdate.background            = item.background
                itemToUpdate.backgroundDark        = item.backgroundDark
                itemToUpdate.winFrameViewMode      = item.winFrameViewMode
                itemToUpdate.winFrameEditMode      = item.winFrameEditMode
                try modelContext.save()
                return true
            } else if (autoInsert) {
                return SELF.insert(item)
            }
        } catch {
            Logger.customLog("Update \(SELF.modelTitle) error: \(error.localizedDescription)")
        }
        return false
    }

    @MainActor @discardableResult static func delete(ID: ProfileID) -> Bool {
        do {
            let modelContext = ModelContainer.shared.mainContext
            try modelContext.delete(
                model: SELF.self,
                where: self.predicate(
                    ID: ID
                )
            )
            /* cascade */
            ModelCell.delete(
                profileID: ID
            )
            return true
        } catch {
            Logger.customLog("Delete \(SELF.modelTitle) error: \(error.localizedDescription)")
        }
        return false
    }

}
