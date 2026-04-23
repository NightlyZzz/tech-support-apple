import SwiftUI

struct AppSectionHeader: View {

    private let title: String

    private let subtitle: String?

    init(

        _ title: String,

        subtitle: String? = nil

    ) {

        self.title = title

        self.subtitle = subtitle

    }

    var body: some View {

        VStack(alignment: .leading, spacing: AppSpacing.extraSmall) {

            Text(title)

                .font(AppFonts.sectionTitle)

                .foregroundStyle(AppColors.primaryText)

                .frame(maxWidth: .infinity, alignment: .leading)

            if let subtitle, !subtitle.isEmpty {

                Text(subtitle)

                    .font(AppFonts.body)

                    .foregroundStyle(AppColors.tertiaryText)

                    .frame(maxWidth: .infinity, alignment: .leading)

            }

        }

    }

}
