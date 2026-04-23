import SwiftUI

struct TicketStatusBadge: View {
    let title: String

    var body: some View {
        AppBadge(
            title,
            textColor: textColor,
            backgroundColor: backgroundColor,
            borderColor: borderColor
        )
    }

    private var normalizedTitle: String {
        title.lowercased()
    }

    private var backgroundColor: Color {
        if normalizedTitle.contains("pending") || normalizedTitle.contains("не рассмотр") || normalizedTitle.contains("ожид") {
            return AppColors.warningSoft
        }

        if normalizedTitle.contains("review") || normalizedTitle.contains("work") || normalizedTitle.contains("работ") || normalizedTitle.contains("рассмотр") {
            return AppColors.infoSoft
        }

        if normalizedTitle.contains("closed") || normalizedTitle.contains("done") || normalizedTitle.contains("закры") || normalizedTitle.contains("реш") {
            return AppColors.successSoft
        }

        return AppColors.accentSoft
    }

    private var borderColor: Color {
        if normalizedTitle.contains("pending") || normalizedTitle.contains("не рассмотр") || normalizedTitle.contains("ожид") {
            return AppColors.warning.opacity(0.25)
        }

        if normalizedTitle.contains("review") || normalizedTitle.contains("work") || normalizedTitle.contains("работ") || normalizedTitle.contains("рассмотр") {
            return AppColors.info.opacity(0.25)
        }

        if normalizedTitle.contains("closed") || normalizedTitle.contains("done") || normalizedTitle.contains("закры") || normalizedTitle.contains("реш") {
            return AppColors.success.opacity(0.25)
        }

        return AppColors.accent.opacity(0.25)
    }

    private var textColor: Color {
        if normalizedTitle.contains("pending") || normalizedTitle.contains("не рассмотр") || normalizedTitle.contains("ожид") {
            return AppColors.warning
        }

        if normalizedTitle.contains("closed") || normalizedTitle.contains("done") || normalizedTitle.contains("закры") || normalizedTitle.contains("реш") {
            return AppColors.success
        }

        if normalizedTitle.contains("review") || normalizedTitle.contains("work") || normalizedTitle.contains("работ") || normalizedTitle.contains("рассмотр") {
            return AppColors.info
        }

        return AppColors.accent
    }
}
