import Foundation

enum APIError: LocalizedError {
    case credencialesInvalidas
    case sesionExpirada
    case sinConexion
    case certificadoNoConfiable
    case respuestaInvalida
    case servidor(String)

    var errorDescription: String? {
        switch self {
        case .credencialesInvalidas: "Correo o contraseña incorrectos"
        case .sesionExpirada: "Tu sesión expiró, inicia sesión de nuevo"
        case .sinConexion: "No se pudo conectar al servidor. Revisa tu conexión o la VPN del campus"
        case .certificadoNoConfiable: "El certificado del servidor no es de confianza"
        case .respuestaInvalida: "El servidor respondió con datos inesperados"
        case .servidor(let mensaje): mensaje
        }
    }

    static func desde(_ error: URLError) -> APIError {
        switch error.code {
        case .serverCertificateUntrusted, .serverCertificateHasBadDate,
             .serverCertificateHasUnknownRoot, .secureConnectionFailed:
            .certificadoNoConfiable
        default:
            .sinConexion
        }
    }

    static func desde(status: Int, datos: Data, esLogin: Bool) -> APIError {
        if status == 401 { return esLogin ? .credencialesInvalidas : .sesionExpirada }
        let cuerpo = try? JSONDecoder().decode(ErrorRespuesta.self, from: datos)
        return .servidor(cuerpo?.error ?? "Error del servidor (código \(status))")
    }
}

private struct ErrorRespuesta: Decodable {
    let error: String
}
