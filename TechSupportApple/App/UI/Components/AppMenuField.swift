import SwiftUI

struct AppMenuField<Item: Identifiable & Hashable>: View where Item.ID == Int {
    private let title: String
    private let placeholder: String?
    private let items: [Item]
    @Binding private var selectedId: Int?
    private let itemTitle: (Item) -> String

    init(
        _ title: String,
        placeholder: String? = nil,
        items: [Item],
        selectedId: Binding<Int?>,
        itemTitle: @escaping (Item) -> String
    ) {
        self.title = title
        self.placeholder = placeholder
        self.items = items
        self._selectedId = selectedId
        self.itemTitle = itemTitle
    }

    var body: some View {
        AppFormField(title) {
            Picker(
                title,
                selection: Binding(
                    get: { resolvedSelection },
                    set: { newValue in
                        if let placeholder, !placeholder.isEmpty, newValue == 0 {
                            selectedId = nil
                            return
                        }

                        selectedId = newValue == 0 ? items.first?.id : newValue
                    }
                )
            ) {
                if let placeholder, !placeholder.isEmpty {
                    Text(placeholder).tag(0)
                }

                ForEach(items) { item in
                    Text(itemTitle(item)).tag(item.id)
                }
            }
            .pickerStyle(.menu)
            .font(AppFonts.body)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, AppSpacing.medium)
            .frame(height: AppSpacing.fieldHeight)
            .background(AppColors.fieldBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                    .stroke(AppColors.border, lineWidth: 1)
            )
        }
    }

    private var resolvedSelection: Int {
        if let selectedId, items.contains(where: { $0.id == selectedId }) {
            return selectedId
        }

        if let placeholder, !placeholder.isEmpty {
            return 0
        }

        return items.first?.id ?? 0
    }
}
