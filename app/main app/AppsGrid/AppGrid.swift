
/* ################################################################## */
/* ### Copyright © 2026—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SwiftUI

struct AppGrid: View, BackgroundColorProtocol {

    enum FocusedScene: Hashable {
        case vmGrid
        case emGrid
    }

    static var CAMERA_FRAME_DEFAULT = CGRect(
        minX: 0,
        minY: 0,
        maxX: 1,
        maxY: 1
    )

    @Environment(\.colorScheme)          internal var colorScheme
    @Environment(\.windowBackground)     internal var background
    @Environment(\.windowBackgroundDark) internal var backgroundDark
    @Environment(\.appState)             internal var appState
    @Environment(\.isEditMode)           internal var isEditMode

    @FocusState private var focusedScene: FocusedScene?

    @State private var scrollPosition: ScrollPosition = ScrollPosition()
    @State private var cameraFrame = ValueState<CGRect>(Self.CAMERA_FRAME_DEFAULT)
    @State private var isIdle: Bool = true
    @State private var vmGrid: VMGrid!
    @State private var emGrid: EMGrid!
    @State private var hasAppeared = false

    @Binding private var parentSize: CGSize

    private var gridInfo: GridInfo

    init(
        gridInfo: GridInfo,
        mainViewSize parentSize: Binding<CGSize>
    ) {
        self.gridInfo = gridInfo
        self._parentSize = parentSize
        self._vmGrid = State(
            initialValue: .init(
                info: gridInfo,
                cameraFrame: self.cameraFrame
            )
        )
        self._emGrid = State(
            initialValue: .init(
                info: gridInfo,
                cameraFrame: self.cameraFrame
            )
        )
    }

    public var body: some View {
        ScrollView([.horizontal, .vertical], showsIndicators: true /* self.isEditMode.value */ ) {
            ZStack {
                self.vmGrid
                    .focusable()
                    .focused(self.$focusedScene, equals: .vmGrid)
                    .zIndex (self.isEditMode.value ? 0.0 : 1.0)
                    .opacity(self.isEditMode.value ? 0.0 : 1.0)
                self.emGrid
                    .focusable()
                    .focused(self.$focusedScene, equals: .emGrid)
                    .zIndex (self.isEditMode.value ? 1.0 : 0.0)
                    .opacity(self.isEditMode.value ? 1.0 : 0.0)
            }
        }
        .onTapGesture {
            self.gridInfo.onMisclick()
        }
     // .scrollBounceBehavior(.basedOnSize, axes: [.horizontal, .vertical])
        .scrollPosition(self.$scrollPosition)
        .onScrollPhaseChange { oldPhase, newPhase in
            if (newPhase != oldPhase) {
                if (newPhase == .idle && self.isIdle != true) { self.isIdle.toggle() }
                if (newPhase != .idle && self.isIdle == true) { self.isIdle.toggle() }
            }
        }
        .onChange(of: self.background    ) { _, _ in if (self.colorScheme != .dark) { self.onChangeBackground() } }
        .onChange(of: self.backgroundDark) { _, _ in if (self.colorScheme == .dark) { self.onChangeBackground() } }
        .onChange(of: self.colorScheme   ) { _, _ in                                  self.onChangeBackground()   }
        .onChange(of: self.appState.currentProfile.iconOnHoverZoom) { _, value in self.onChangeIconOnHoverZoom(value) }
        .onChange(of: self.appState.currentProfile.isShowIconTitle) { _, value in self.onChangeIsShowIconTitle(value) }
        .onChange(of: self.appState.currentProfile.cellSize) { _, value in
            self.onChangeCellSize(value)
            self.updateCameraFrame()
        }
        .onChange(of: self.appState.currentProfile.cellSpacing) { _, value in
            self.onChangeCellSpacing(value)
            self.updateCameraFrame()
        }
        .onChange(of: self.appState.cells) { oldState, newState in
            self.onChangeData(oldState, newState)
            self.updateCameraFrame()
        }
        .onChange(of: self.parentSize) { _, _ in
            self.updateCameraFrame()
        }
        .onChange(of: self.isEditMode.value) { _, isEditMode in
            if (isEditMode)
                 { self.focusedScene = .emGrid }
            else { self.focusedScene = .vmGrid }
            self.updateCameraFrame()
            self.updateScrollPosition()
        }
        .task {
            self.onFirstLaunch()
            if (self.isEditMode.value)
                 { self.focusedScene = .emGrid }
            else { self.focusedScene = .vmGrid }
            self.updateCameraFrame()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("onFinishCellsReload"))) { _ in
            self.updateScrollPosition()
        }
    }

    private func updateScrollPosition() {
        if self.isEditMode.value, let topLeadingCell = self.appState.cells.topLeadingCell {
            let topLeadingPoint = self.gridInfo.addressToPoint(
                CellAddressValue(
                    rowNum: topLeadingCell.rowNum,
                    colNum: topLeadingCell.colNum,
                    sector: 0
                )
            )
            Task {
                self.scrollPosition.scrollTo(
                    x:                                  topLeadingPoint.x - 100,
                    y: self.gridInfo.sceneSize.height - topLeadingPoint.y - 100,
                )
            }
        } else {
            Task {
                self.scrollPosition.scrollTo(
                    x: 0,
                    y: 0,
                )
            }
        }
    }

    private func updateCameraFrame() {
        if (self.isEditMode.value) {
            self.cameraFrame.value = .init(
                origin: .zero,
                size: self.gridInfo.sceneSize
            )
        } else {
            if let bound = self.appState.cells.bounds {
                let pointTopLeading = self.gridInfo.addressToPoint(
                    CellAddressValue(
                        rowNum: bound.minRow,
                        colNum: bound.minCol,
                        sector: 0
                    )
                )
                let pointBottomTrailing = self.gridInfo.addressToPoint(
                    CellAddressValue(
                        rowNum: bound.maxRow,
                        colNum: bound.maxCol,
                        sector: 0
                    )
                )
                let padding = CGFloat(
                    self.gridInfo.cellSize / 2 + self.gridInfo.gridPadding
                )
                let cameraFrame = CGRect(
                    minX: pointTopLeading    .x - padding,
                    minY: pointTopLeading    .y + padding,
                    maxX: pointBottomTrailing.x + padding,
                    maxY: pointBottomTrailing.y - padding
                )
                let flexedWidth = self.parentSize.width.flexed(
                    min: cameraFrame.width,
                    max: cameraFrame.width + 200
                )
                let flexedHeight = self.parentSize.height.flexed(
                    min: cameraFrame.height,
                    max: cameraFrame.height + 200
                )
                self.cameraFrame.value = cameraFrame.extend(
                    width : flexedWidth,
                    height: flexedHeight
                )
            } else {
                self.cameraFrame.value = Self.CAMERA_FRAME_DEFAULT
            }
        }
    }

    private func onFirstLaunch() {
        guard !self.hasAppeared else { return }
        self.hasAppeared = true
        for (cellID, cellValue) in self.appState.cells {
            self.vmGrid?.scene.renderCell(cellID, value: cellValue)
            self.emGrid?.scene.renderCell(cellID, value: cellValue)
        }
        self.onChangeBackground()
    }

    private func onChangeData(_ oldState: CellsDataSource, _ newState: CellsDataSource) {
        for cellID in oldState.differences(with: newState) {
            self.vmGrid?.scene.renderCell(cellID, value: newState[cellID])
            self.emGrid?.scene.renderCell(cellID, value: newState[cellID])
        }
    }

    private func onChangeCellSize(_ value: UInt) {
        self.gridInfo.cellSize = value
        self.vmGrid?.scene.onChangeCellSize(value)
        self.emGrid?.scene.onChangeCellSize(value)
    }

    private func onChangeCellSpacing(_ value: UInt) {
        self.gridInfo.cellSpacing = value
        self.vmGrid?.scene.onChangeCellSpacing(value)
        self.emGrid?.scene.onChangeCellSpacing(value)
    }

    private func onChangeIconOnHoverZoom(_ value: Decimal) {
        self.gridInfo.iconOnHoverZoom = value
        self.vmGrid?.scene.onChangeIconOnHoverZoom(value)
        self.emGrid?.scene.onChangeIconOnHoverZoom(value)
    }

    private func onChangeIsShowIconTitle(_ value: Bool) {
        self.gridInfo.isShowIconTitle = value
        self.vmGrid?.scene.onChangeIsShowIconTitle(value)
        self.emGrid?.scene.onChangeIsShowIconTitle(value)
    }

    private func onChangeBackground() {
        self.gridInfo.background = self.backgroundCurrent()
        self.vmGrid?.scene.onChangeBackground(self.backgroundCurrent())
        self.emGrid?.scene.onChangeBackground(self.backgroundCurrent())
    }

}
