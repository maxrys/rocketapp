
/* ################################################################## */
/* ### Copyright © 2026—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

extension Array {

    static func depthOfEquality(_ lhs: Self, _ rhs: Self) -> Int where Element: Equatable {
        zip(lhs, rhs).prefix { LItem, RItem in LItem == RItem }.count
    }

    static func depthOfEqualityObjects(_ lhs: Self, _ rhs: Self) -> Int where Element: AnyObject {
        zip(lhs, rhs).prefix { LItem, RItem in LItem === RItem }.count
    }

    subscript<I: BinaryInteger>(safe index: I) -> Element? {
        guard let intIndex = Int(exactly: index) else { return nil }
        guard indices.contains(intIndex)         else { return nil }
        return self[intIndex]
    }

    subscript<I: BinaryInteger>(safe index: I, default value: Element) -> Element {
        guard let intIndex = Int(exactly: index) else { return value }
        guard indices.contains(intIndex)         else { return value }
        return self[intIndex]
    }

}
