import Foundation

@MainActor
final class APIService {
    private let baseURL = URL(string: "https://10.14.255.70")!
    private var token: String?

    func iniciarSesion(email: String, password: String) async throws {
        let credenciales = ["email": email, "password": password]
        let respuesta: TokenRespuesta = try await enviar("POST", "/login", cuerpo: credenciales)
        token = respuesta.token
    }

    func cerrarSesion() {
        token = nil
    }

    func obtenerTareas() async throws -> [Tarea] {
        try await enviar("GET", "/tareas")
    }

    func crearTarea(_ tarea: TareaPayload) async throws {
        let _: Tarea = try await enviar("POST", "/tareas", cuerpo: tarea)
    }

    func actualizarTarea(id: Int, _ tarea: TareaPayload) async throws {
        let _: Tarea = try await enviar("PUT", "/tareas/\(id)", cuerpo: tarea)
    }

    func eliminarTarea(id: Int) async throws {
        _ = try await solicitar("DELETE", "/tareas/\(id)")
    }

    private func enviar<T: Decodable>(_ metodo: String, _ ruta: String, cuerpo: Encodable? = nil) async throws -> T {
        let datos = try await solicitar(metodo, ruta, cuerpo: cuerpo)
        do {
            return try JSONDecoder().decode(T.self, from: datos)
        } catch {
            throw APIError.respuestaInvalida
        }
    }

    private func solicitar(_ metodo: String, _ ruta: String, cuerpo: Encodable? = nil) async throws -> Data {
        var request = URLRequest(url: baseURL.appending(path: ruta))
        request.httpMethod = metodo
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let cuerpo {
            request.httpBody = try JSONEncoder().encode(cuerpo)
        }

        let (datos, respuesta): (Data, URLResponse)
        do {
            (datos, respuesta) = try await URLSession.shared.data(for: request)
        } catch let error as URLError {
            throw APIError.desde(error)
        }

        guard let http = respuesta as? HTTPURLResponse else { throw APIError.respuestaInvalida }
        guard (200..<300).contains(http.statusCode) else {
            throw APIError.desde(status: http.statusCode, datos: datos, esLogin: ruta == "/login")
        }
        return datos
    }
}

private struct TokenRespuesta: Decodable {
    let token: String
}
