import SwiftUI

enum AppLayout {
    static func isCompact(_ horizontalSizeClass: UserInterfaceSizeClass?) -> Bool {
        #if os(iOS)
        return horizontalSizeClass == .compact
        #else
        return false
        #endif
    }

    static func contentHorizontalPadding(_ horizontalSizeClass: UserInterfaceSizeClass?) -> CGFloat {
        isCompact(horizontalSizeClass) ? 14 : AppSpacing.screenHorizontal
    }

    static func contentVerticalPadding(_ horizontalSizeClass: UserInterfaceSizeClass?) -> CGFloat {
        isCompact(horizontalSizeClass) ? 16 : AppSpacing.screenVertical
    }

    static func cardPadding(_ horizontalSizeClass: UserInterfaceSizeClass?) -> CGFloat {
        isCompact(horizontalSizeClass) ? 16 : AppSpacing.cardPadding
    }

    static func sectionGap(_ horizontalSizeClass: UserInterfaceSizeClass?) -> CGFloat {
        isCompact(horizontalSizeClass) ? 16 : AppSpacing.sectionGap
    }

    static func detailColumnsGap(_ horizontalSizeClass: UserInterfaceSizeClass?) -> CGFloat {
        isCompact(horizontalSizeClass) ? 16 : AppSpacing.detailColumnsGap
    }

    static func splitColumnWidth(_ horizontalSizeClass: UserInterfaceSizeClass?, regularWidth: CGFloat) -> CGFloat? {
        isCompact(horizontalSizeClass) ? nil : regularWidth
    }

    static func adaptiveColumns(
        _ horizontalSizeClass: UserInterfaceSizeClass?,
        minimumWidth: CGFloat = 320,
        spacing: CGFloat = AppSpacing.large
    ) -> [GridItem] {
        if isCompact(horizontalSizeClass) {
            return [
                GridItem(.flexible(minimum: 0, maximum: .infinity), spacing: spacing, alignment: .top)
            ]
        }

        return [
            GridItem(.flexible(minimum: minimumWidth), spacing: spacing, alignment: .top),
            GridItem(.flexible(minimum: minimumWidth), spacing: spacing, alignment: .top)
        ]
    }
}
