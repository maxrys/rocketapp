
/* ################################################################## */
/* ### Copyright © 2026—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SwiftUI

struct TabCustom: View {

    @Environment(\.colorScheme) private var colorScheme

    @State private var selected: Int = 0

    private let padding    : EdgeInsets
    private let itemPadding: EdgeInsets
    private let contents: [any TabCustom_Item_Protocol]

    init(
        padding    : EdgeInsets = .init(top: 20, leading: 20, bottom: 20, trailing: 20),
        itemPadding: EdgeInsets = .init(top: 10, leading: 12, bottom: 10, trailing: 12),
        @ViewBuilderArray<TabCustom_Item_Protocol> content: () -> [any TabCustom_Item_Protocol]
    ) {
        self.padding = padding
        self.itemPadding = itemPadding
        self.contents = content()
    }

    private var colorHeadBackground: Color {
        self.colorScheme == .dark ?
            Color.tab.headBackgroundDark :
            Color.tab.headBackground
    }

    public var body: some View {
        VStack(spacing: 0) {

            /* MARK: Tab Header */

            HStack(spacing: 10) {
                ForEach(self.contents.indices, id: \.self) { index in
                    if let tabSpacer = self.contents[safe: index] as? TabCustom_Spacer { tabSpacer }
                    if let tabItem   = self.contents[safe: index] as? TabCustom_Item {
                        TabCustom_HeadTitle(
                            item: tabItem,
                            index: index,
                            padding: self.itemPadding,
                            isSelected: self.selected == index) { index in
                                self.selected = index
                            }
                    }
                }
            }
            .padding(self.padding)
            .frame(maxWidth: .infinity)
            .background(self.colorHeadBackground)
            .overlay(alignment: .bottom) {
                ShadowLine(opacityDark: 0.7)
                    .offset(y: 5)
            }

            /* MARK: Tab Body */

            VStack {
                if let tabItem = self.contents[safe: self.selected] as? TabCustom_Item {
                    tabItem.frame(maxWidth: .infinity)
                }
            }.frame(maxWidth: .infinity)

        }.frame(maxWidth: .infinity)
    }

}

fileprivate struct TabCustom_HeadTitle: View {

    @Environment(\.colorScheme) private var colorScheme

    @State fileprivate var isHovering = false

    fileprivate let item: TabCustom_Item
    fileprivate let index: Int
    fileprivate let padding: EdgeInsets
    fileprivate let isSelected: Bool
    fileprivate let onClick: (Int) -> Void

    private var colorBorder: Color {
        if (self.isHovering != true && self.colorScheme != .dark) { return .tab.headTitleBorder             }
        if (self.isHovering != true && self.colorScheme == .dark) { return .tab.headTitleBorderDark         }
        if (self.isHovering == true && self.colorScheme != .dark) { return .tab.headTitleBorderHovering     }
        if (self.isHovering == true && self.colorScheme == .dark) { return .tab.headTitleBorderHoveringDark }
        return .clear
    }

    private var colorForeground: Color {
        if (self.isSelected != true && self.colorScheme != .dark) { return .tab.headTitle             }
        if (self.isSelected != true && self.colorScheme == .dark) { return .tab.headTitleDark         }
        if (self.isSelected == true && self.colorScheme != .dark) { return .tab.headTitleSelected     }
        if (self.isSelected == true && self.colorScheme == .dark) { return .tab.headTitleSelectedDark }
        return .clear
    }

    private var colorBackground: Color {
        self.isSelected ?
            .tab.headTitleSelectedBackground :
            .tab.headTitleBackground
    }

    public var body: some View {
        Button {
            self.onClick(self.index)
        } label: {
            HVStack(axis: self.item.axis, spacing: self.item.spacing) {
                if let icon = self.item.icon, let iconSize = self.item.iconSize {
                    icon.resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(
                            width : iconSize.width,
                            height: iconSize.height
                        )
                }
                if (!self.item.title.isEmpty) {
                    Text(self.item.title)
                        .font(.system(size: 13))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
            }
            .padding(self.padding)
            .foregroundStyle(self.colorForeground)
            .background {
                RoundedRectangle(cornerRadius: 10)
                    .fill(self.colorBackground)
                    .overlay {
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(style: StrokeStyle(lineWidth: 1))
                            .foregroundStyle(self.colorBorder)
                    }
                    .contentShape(              RoundedRectangle(cornerRadius: 10))
                    .contentShape(.focusEffect, RoundedRectangle(cornerRadius: 10))
            }
        }
        .buttonStyle(.plain)
        .pointerStyle(.link)
        .onHover { isHovering in
            self.isHovering = isHovering
        }
    }

}



/* ############################################################# */
/* ########################## PREVIEW ########################## */
/* ############################################################# */

#Preview {
    Previewer {
        TabCustom {
            TabCustom_Item(title: NSLocalizedString("Title 1", comment: ""), icon: Image(systemName: "1.square")) { Text("Tab 1 Content").padding(20) }
            TabCustom_Item(title: NSLocalizedString("Title 2", comment: ""), icon: Image(systemName: "2.square")) { Text("Tab 2 Content").padding(20) }; TabCustom_Spacer()
            TabCustom_Item(title: NSLocalizedString("Title 3", comment: ""), icon: Image(systemName: "3.square")) { Text("Tab 3 Content").padding(20) }
        }.frame(maxWidth: 400)
    }
}
