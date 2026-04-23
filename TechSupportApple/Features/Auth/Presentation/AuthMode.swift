import Foundation

enum AuthMode: String, CaseIterable, Identifiable {

    case login

    case register

    var id: String {

        rawValue

    }

    var title: String {

        switch self {

        case .login:

            return "Вход"

        case .register:

            return "Регистрация"

        }

    }

    var submitTitle: String {

        switch self {

        case .login:

            return "Войти"

        case .register:

            return "Создать аккаунт"

        }

    }

}
