import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appThemeStore: AppThemeStore

    var body: some View {
        AppScreenContainer(
            "Настройки",
            maxContentWidth: AppSpacing.detailScreenMaxContentWidth
        ) {
            headerSection
        } content: {
            appearanceSection
        }
    }

    private var headerSection: some View {
        AppScreenHeaderCard(
            title: "Настройки",
            subtitle: "Управление параметрами приложения",
            systemImage: "gearshape"
        ) {
            HStack(spacing: AppSpacing.small) {
                AppBadge(appThemeStore.selectedMode.title, systemImage: appThemeStore.selectedMode.systemImage)
            }
        }
    }

    private var appearanceSection: some View {
        AppCardSection(
            "Оформление",
            subtitle: "Выберите режим отображения приложения",
            systemImage: "paintbrush"
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.medium) {
                ForEach(AppThemeMode.allCases) { mode in
                    themeOptionCard(for: mode)
                }
            }
        }
    }

    private func themeOptionCard(for mode: AppThemeMode) -> some View {
        let isSelected = appThemeStore.selectedMode == mode

        return Button {
            appThemeStore.selectedMode = mode
        } label: {
            HStack(alignment: .center, spacing: AppSpacing.medium) {
                Image(systemName: mode.systemImage)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(isSelected ? AppColors.accent : AppColors.secondaryText)
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 4) {
                    Text(mode.title)
                        .font(AppFonts.bodySemibold)
                        .foregroundStyle(AppColors.primaryText)

                    Text(mode.subtitle)
                        .font(AppFonts.caption)
                        .foregroundStyle(AppColors.secondaryText)
                        .multilineTextAlignment(.leading)
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(isSelected ? AppColors.accent : AppColors.tertiaryText)
            }
            .padding(AppSpacing.medium)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AppCorners.card)
                    .fill(isSelected ? AppColors.accentSoft : AppColors.fieldBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppCorners.card)
                    .stroke(isSelected ? AppColors.accent.opacity(0.28) : AppColors.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppThemeStore())
}
