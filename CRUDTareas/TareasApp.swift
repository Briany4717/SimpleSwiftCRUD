import SwiftUI

@main
struct TareasApp: App {
    @State private var login = LoginViewModel()

    var body: some Scene {
        WindowGroup {
            if login.autenticado {
                TareasView(
                    viewModel: TareasViewModel(servicio: login.servicio, alExpirarSesion: login.sesionExpirada),
                    alCerrarSesion: { login.cerrarSesion() }
                )
            } else {
                LoginView(viewModel: login)
            }
        }
    }
}
