
/* ################################################################## */
/* ### Copyright © 2026—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SwiftUI

@Observable final class ProfileValue: Equatable, Comparable {

    public func getBinding<T>(_ propertyName: WritableKeyPath<ProfileValue, T>) -> Binding<T> {
        var instance = self; return Binding(
            get: {             instance[keyPath: propertyName]            },
            set: { newValue in instance[keyPath: propertyName] = newValue }
        )
    }

    public let ID: ProfileID
    public var title: ProfileTitle           { didSet { if (oldValue != title)                 { self.modelUpdate() } } }
    public var cellSize: UInt                { didSet { if (oldValue != cellSize)              { self.modelUpdate() } } }
    public var cellSpacing: UInt             { didSet { if (oldValue != cellSpacing)           { self.modelUpdate() } } }
    public var iconOnHoverZoom: Decimal      { didSet { if (oldValue != iconOnHoverZoom)       { self.modelUpdate() } } }
    public var isShowIconTitle: Bool         { didSet { if (oldValue != isShowIconTitle)       { self.modelUpdate() } } }
    public var isHideOnMisclick: Bool        { didSet { if (oldValue != isHideOnMisclick)      { self.modelUpdate() } } }
    public var isStickyGrid: Bool            { didSet { if (oldValue != isStickyGrid)          { self.modelUpdate() } } }
    public var isShowWinTitleButtons: Bool   { didSet { if (oldValue != isShowWinTitleButtons) { self.modelUpdate() } } }
    public var background: ColorHSBValue     { didSet { if (oldValue != background)            { self.modelUpdate() } } }
    public var backgroundDark: ColorHSBValue { didSet { if (oldValue != backgroundDark)        { self.modelUpdate() } } }
    public var winFrameViewMode: CGRect      { didSet { if (oldValue != winFrameViewMode)      { self.modelUpdate() } } }
    public var winFrameEditMode: CGRect      { didSet { if (oldValue != winFrameEditMode)      { self.modelUpdate() } } }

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
        background: ColorHSBValue,
        backgroundDark: ColorHSBValue,
        winFrameViewMode: CGRect,
        winFrameEditMode: CGRect
    ) {
        self.ID = ID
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

    init?(ID: ProfileID) {
        guard let modelProfile = ModelProfile.select(ID: ID) else { return nil }
        self.ID                    = modelProfile.id
        self.title                 = modelProfile.title
        self.cellSize              = modelProfile.cellSize
        self.cellSpacing           = modelProfile.cellSpacing
        self.iconOnHoverZoom       = modelProfile.iconOnHoverZoom
        self.isShowIconTitle       = modelProfile.isShowIconTitle
        self.isHideOnMisclick      = modelProfile.isHideOnMisclick
        self.isStickyGrid          = modelProfile.isStickyGrid
        self.isShowWinTitleButtons = modelProfile.isShowWinTitleButtons
        self.background            = ColorHSBValue(decode: modelProfile.background)       ?? ThisApp.WINDOW_BACKGROUND_DEFAULT
        self.backgroundDark        = ColorHSBValue(decode: modelProfile.backgroundDark)   ?? ThisApp.WINDOW_BACKGROUND_DARK_DEFAULT
        self.winFrameViewMode      = CGRect       (decode: modelProfile.winFrameViewMode) ?? ThisApp.WINDOW_FRAME_VIEW_MODE_DEFAULT
        self.winFrameEditMode      = CGRect       (decode: modelProfile.winFrameEditMode) ?? ThisApp.WINDOW_FRAME_EDIT_MODE_DEFAULT
    }

    static func clone(newID: ProfileID, newTitle: String? = nil, profile: ProfileValue) -> Self {
        Self(
            ID                   : newID,
            title                : newTitle ?? profile.title,
            cellSize             : profile.cellSize,
            cellSpacing          : profile.cellSpacing,
            iconOnHoverZoom      : profile.iconOnHoverZoom,
            isShowIconTitle      : profile.isShowIconTitle,
            isHideOnMisclick     : profile.isHideOnMisclick,
            isStickyGrid         : profile.isStickyGrid,
            isShowWinTitleButtons: profile.isShowWinTitleButtons,
            background           : profile.background,
            backgroundDark       : profile.backgroundDark,
            winFrameViewMode     : profile.winFrameViewMode,
            winFrameEditMode     : profile.winFrameEditMode
        )
    }

    static func generateNewProfile(ID: ProfileID, title: String? = nil) -> Self {
        var winFrameViewMode = ThisApp.WINDOW_FRAME_VIEW_MODE_DEFAULT
        var winFrameEditMode = ThisApp.WINDOW_FRAME_EDIT_MODE_DEFAULT

        if let screenFrame = NSWindow.get(ThisApp.WINDOW_MAIN_ID)?.screen?.visibleFrame ?? NSScreen.main?.visibleFrame {
            winFrameViewMode.origin = CGPoint(
                x: screenFrame.midX - winFrameViewMode.width  / 2,
                y: screenFrame.midY - winFrameViewMode.height / 2
            )
            winFrameEditMode.origin = CGPoint(
                x: screenFrame.midX - winFrameEditMode.width  / 2,
                y: screenFrame.midY - winFrameEditMode.height / 2
            )
        }

        return Self(
            ID                   : ID,
            title                : title ?? NSLocalizedString(ThisApp.TITLE_DEFAULT, comment: ""),
            cellSize             : ThisApp.CELL_SIZE_DEFAULT,
            cellSpacing          : ThisApp.CELL_SPACING_DEFAULT,
            iconOnHoverZoom      : ThisApp.HOVER_ZOOM_DEFAULT,
            isShowIconTitle      : ThisApp.IS_SHOW_ICON_TITLE_DEFAULT,
            isHideOnMisclick     : ThisApp.IS_HIDE_ON_MISCLICK_DEFAULT,
            isStickyGrid         : ThisApp.IS_STICKY_GRID_DEFAULT,
            isShowWinTitleButtons: ThisApp.IS_SHOW_WINDOW_TITLE_BUTTONS_DEFAULT,
            background           : ThisApp.WINDOW_BACKGROUND_DEFAULT,
            backgroundDark       : ThisApp.WINDOW_BACKGROUND_DARK_DEFAULT,
            winFrameViewMode     : winFrameViewMode,
            winFrameEditMode     : winFrameEditMode
        )
    }

    static func == (lhs: ProfileValue, rhs: ProfileValue) -> Bool {
        lhs.ID                    == rhs.ID                    &&
        lhs.title                 == rhs.title                 &&
        lhs.cellSize              == rhs.cellSize              &&
        lhs.cellSpacing           == rhs.cellSpacing           &&
        lhs.iconOnHoverZoom       == rhs.iconOnHoverZoom       &&
        lhs.isShowIconTitle       == rhs.isShowIconTitle       &&
        lhs.isHideOnMisclick      == rhs.isHideOnMisclick      &&
        lhs.isStickyGrid          == rhs.isStickyGrid          &&
        lhs.isShowWinTitleButtons == rhs.isShowWinTitleButtons &&
        lhs.background            == rhs.background            &&
        lhs.backgroundDark        == rhs.backgroundDark        &&
        lhs.winFrameViewMode      == rhs.winFrameViewMode      &&
        lhs.winFrameEditMode      == rhs.winFrameEditMode
    }

    static func < (lhs: ProfileValue, rhs: ProfileValue) -> Bool {
        lhs.title < rhs.title
    }

    @discardableResult func modelUpdate() -> Bool {
        ModelProfile.update(
            ModelProfile(
                ID                   : self.ID,
                title                : self.title,
                cellSize             : self.cellSize,
                cellSpacing          : self.cellSpacing,
                iconOnHoverZoom      : self.iconOnHoverZoom,
                isShowIconTitle      : self.isShowIconTitle,
                isHideOnMisclick     : self.isHideOnMisclick,
                isStickyGrid         : self.isStickyGrid,
                isShowWinTitleButtons: self.isShowWinTitleButtons,
                background           : self.background      .encode() ?? ThisApp.WINDOW_BACKGROUND_DEFAULT     .encode()!,
                backgroundDark       : self.backgroundDark  .encode() ?? ThisApp.WINDOW_BACKGROUND_DARK_DEFAULT.encode()!,
                winFrameViewMode     : self.winFrameViewMode.encode(),
                winFrameEditMode     : self.winFrameEditMode.encode()
            ), autoInsert: true
        )
    }

    @discardableResult func modelInsert() -> Bool {
        ModelProfile.insert(
            ModelProfile(
                ID                   : self.ID,
                title                : self.title,
                cellSize             : self.cellSize,
                cellSpacing          : self.cellSpacing,
                iconOnHoverZoom      : self.iconOnHoverZoom,
                isShowIconTitle      : self.isShowIconTitle,
                isHideOnMisclick     : self.isHideOnMisclick,
                isStickyGrid         : self.isStickyGrid,
                isShowWinTitleButtons: self.isShowWinTitleButtons,
                background           : self.background      .encode() ?? ThisApp.WINDOW_BACKGROUND_DEFAULT     .encode()!,
                backgroundDark       : self.backgroundDark  .encode() ?? ThisApp.WINDOW_BACKGROUND_DARK_DEFAULT.encode()!,
                winFrameViewMode     : self.winFrameViewMode.encode(),
                winFrameEditMode     : self.winFrameEditMode.encode()
            )
        )
    }

    static func modelSelectAll() -> [ProfileID: ProfileValue] {
        var result: [ProfileID: ProfileValue] = [:]
        for (modelProfileID, modelProfile) in ModelProfile.selectAll() {
            result[modelProfileID] = ProfileValue(
                ID                   : modelProfileID,
                title                : modelProfile.title,
                cellSize             : modelProfile.cellSize,
                cellSpacing          : modelProfile.cellSpacing,
                iconOnHoverZoom      : modelProfile.iconOnHoverZoom,
                isShowIconTitle      : modelProfile.isShowIconTitle,
                isHideOnMisclick     : modelProfile.isHideOnMisclick,
                isStickyGrid         : modelProfile.isStickyGrid,
                isShowWinTitleButtons: modelProfile.isShowWinTitleButtons,
                background           : ColorHSBValue(decode: modelProfile.background      ) ?? ThisApp.WINDOW_BACKGROUND_DEFAULT,
                backgroundDark       : ColorHSBValue(decode: modelProfile.backgroundDark  ) ?? ThisApp.WINDOW_BACKGROUND_DARK_DEFAULT,
                winFrameViewMode     : CGRect       (decode: modelProfile.winFrameViewMode) ?? ThisApp.WINDOW_FRAME_VIEW_MODE_DEFAULT,
                winFrameEditMode     : CGRect       (decode: modelProfile.winFrameEditMode) ?? ThisApp.WINDOW_FRAME_EDIT_MODE_DEFAULT
            )
        }
        return result
    }

    @discardableResult static func modelDelete(_ ID: ProfileID) -> Bool {
        ModelProfile.delete(ID: ID)
    }

}
