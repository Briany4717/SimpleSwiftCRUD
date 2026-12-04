import Foundation
import Observation

@MainActor
@Observable
final class LoginViewModel {
    var email = ""
    var password = ""
    var errorMensaje: String?
    private(set) var cargando = false
    private(set) var autenticado = false
    let servicio = APIService()

    func iniciarSesion() async {
        if let error = validar() {
            errorMensaje = error
            return
        }
        cargando = true
        defer { cargando = false }
        do {
            try await servicio.iniciarSesion(email: email.trimmingCharacters(in: .whitespaces), password: password)
            password = ""
            errorMensaje = nil
            autenticado = true
        } catch {
            errorMensaje = error.localizedDescription
        }
    }

    func cerrarSesion(mensaje: String? = nil) {
        servicio.cerrarSesion()
        autenticado = false
        errorMensaje = mensaje
    }

    func sesionExpirada() {
        cerrarSesion(mensaje: APIError.sesionExpirada.localizedDescription)
    }

    private func validar() -> String? {
        if email.trimmingCharacters(in: .whitespaces).isEmpty { return "El correo es obligatorio" }
        if password.isEmpty { return "La contraseña es obligatoria" }
        return nil
    }
}
