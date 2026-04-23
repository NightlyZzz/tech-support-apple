import SwiftUI

enum AppColors {
    static let screenBackgroundTop = adaptive(
        light: (0.97, 0.98, 0.98, 1.00),
        dark: (0.04, 0.04, 0.06, 1.00)
    )

    static let screenBackgroundBottom = adaptive(
        light: (0.94, 0.95, 0.95, 1.00),
        dark: (0.01, 0.01, 0.02, 1.00)
    )

    static let cardBackground = adaptive(
        light: (0.98, 0.98, 0.99, 1.00),
        dark: (0.08, 0.08, 0.11, 1.00)
    )

    static let elevatedCardBackground = adaptive(
        light: (0.95, 0.96, 0.97, 1.00),
        dark: (0.13, 0.12, 0.17, 1.00)
    )

    static let fieldBackground = adaptive(
        light: (0.95, 0.96, 0.97, 1.00),
        dark: (0.16, 0.15, 0.20, 1.00)
    )

    static let accent = Color(red: 0.00, green: 0.84, blue: 0.55)
    static let accentSoft = accent.opacity(0.14)

    static let info = Color(red: 0.24, green: 0.55, blue: 1.00)
    static let infoSoft = info.opacity(0.14)

    static let primaryText = adaptive(
        light: (0.08, 0.09, 0.11, 0.96),
        dark: (1.00, 1.00, 1.00, 0.96)
    )

    static let secondaryText = adaptive(
        light: (0.08, 0.09, 0.11, 0.64),
        dark: (1.00, 1.00, 1.00, 0.68)
    )

    static let tertiaryText = adaptive(
        light: (0.08, 0.09, 0.11, 0.48),
        dark: (1.00, 1.00, 1.00, 0.52)
    )

    static let border = adaptive(
        light: (0.08, 0.09, 0.11, 0.08),
        dark: (1.00, 1.00, 1.00, 0.08)
    )

    static let divider = adaptive(
        light: (0.08, 0.09, 0.11, 0.05),
        dark: (1.00, 1.00, 1.00, 0.06)
    )

    static let destructive = Color(red: 0.95, green: 0.35, blue: 0.42)
    static let destructiveSoft = destructive.opacity(0.14)

    static let success = Color(red: 0.22, green: 0.80, blue: 0.48)
    static let successSoft = success.opacity(0.14)

    static let warning = Color(red: 0.96, green: 0.72, blue: 0.18)
    static let warningSoft = warning.opacity(0.14)

    static let shadow = adaptive(
        light: (0.00, 0.00, 0.00, 0.08),
        dark: (0.00, 0.00, 0.00, 0.24)
    )

    static let ticketInfoBackground = adaptive(
        light: (0.95, 0.96, 0.97, 1.00),
        dark: (0.00, 0.00, 0.00, 0.26)
    )

    static let ticketInfoBorder = adaptive(
        light: (0.08, 0.09, 0.11, 0.06),
        dark: (1.00, 1.00, 1.00, 0.06)
    )

    static let ticketMetaBackground = adaptive(
        light: (0.08, 0.09, 0.11, 0.05),
        dark: (1.00, 1.00, 1.00, 0.05)
    )

    static let buttonPrimaryText = adaptive(
        light: (1.00, 1.00, 1.00, 0.96),
        dark: (1.00, 1.00, 1.00, 0.96)
    )

    static let roleAdmin = Color(red: 0.74, green: 0.49, blue: 0.98)
    static let roleAdminSoft = roleAdmin.opacity(0.16)
    static let roleAdminBorder = roleAdmin.opacity(0.32)

    static let roleEmployee = Color(red: 0.29, green: 0.61, blue: 1.00)
    static let roleEmployeeSoft = roleEmployee.opacity(0.16)
    static let roleEmployeeBorder = roleEmployee.opacity(0.32)

    static let roleUser = Color(red: 0.00, green: 0.84, blue: 0.55)
    static let roleUserSoft = roleUser.opacity(0.16)
    static let roleUserBorder = roleUser.opacity(0.32)

    private static func adaptive(
        light: (Double, Double, Double, Double),
        dark: (Double, Double, Double, Double)
    ) -> Color {
        #if os(macOS)
        return Color(
            NSColor(
                name: nil
            ) { appearance in
                let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                let value = isDark ? dark : light

                return NSColor(
                    srgbRed: value.0,
                    green: value.1,
                    blue: value.2,
                    alpha: value.3
                )
            }
        )
        #else
        return Color(
            UIColor { traits in
                let value = traits.userInterfaceStyle == .dark ? dark : light

                return UIColor(
                    red: value.0,
                    green: value.1,
                    blue: value.2,
                    alpha: value.3
                )
            }
        )
        #endif
    }
}
