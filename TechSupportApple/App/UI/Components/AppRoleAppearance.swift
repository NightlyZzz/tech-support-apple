import SwiftUI

struct AppRoleAppearance {
    let textColor: Color
    let backgroundColor: Color
    let borderColor: Color
    let systemImage: String

    init(roleId: Int?) {
        if roleId == 3 {
            textColor = AppColors.roleAdmin
            backgroundColor = AppColors.roleAdminSoft
            borderColor = AppColors.roleAdminBorder
            systemImage = "shield"
            return
        }

        if roleId == 2 {
            textColor = AppColors.roleEmployee
            backgroundColor = AppColors.roleEmployeeSoft
            borderColor = AppColors.roleEmployeeBorder
            systemImage = "wrench.and.screwdriver"
            return
        }

        textColor = AppColors.roleUser
        backgroundColor = AppColors.roleUserSoft
        borderColor = AppColors.roleUserBorder
        systemImage = "person"
    }
}
