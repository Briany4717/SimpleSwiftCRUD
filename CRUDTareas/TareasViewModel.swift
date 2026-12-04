import Foundation
import Observation

@MainActor
@Observable
final class TareasViewModel {
    private(set) var tareas: [Tarea] = []
    var errorMensaje: String?

    var mostrandoFormulario = false
    var titulo = ""
    var completada = false
    private(set) var idEditando: Int?

    private let servicio: APIService
    private let alExpirarSesion: () -> Void

    init(servicio: APIService, alExpirarSesion: @escaping () -> Void) {
        self.servicio = servicio
        self.alExpirarSesion = alExpirarSesion
    }

    func cargar() async {
        await ejecutar { }
    }

    func nuevaTarea() {
        abrirFormulario(id: nil, titulo: "", completada: false)
    }

    func editar(_ tarea: Tarea) {
        abrirFormulario(id: tarea.id, titulo: tarea.titulo, completada: tarea.completada)
    }

    func guardar() async {
        let tituloLimpio = titulo.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !tituloLimpio.isEmpty else {
            errorMensaje = "El título es obligatorio"
            return
        }
        let payload = TareaPayload(titulo: tituloLimpio, completada: completada)
        await ejecutar {
            if let idEditando {
                try await servicio.actualizarTarea(id: idEditando, payload)
            } else {
                try await servicio.crearTarea(payload)
            }
            mostrandoFormulario = false
        }
    }

    func alternarCompletada(_ tarea: Tarea) async {
        let payload = TareaPayload(titulo: tarea.titulo, completada: !tarea.completada)
        await ejecutar { try await servicio.actualizarTarea(id: tarea.id, payload) }
    }

    func eliminar(_ tarea: Tarea) async {
        await ejecutar { try await servicio.eliminarTarea(id: tarea.id) }
    }

    private func abrirFormulario(id: Int?, titulo: String, completada: Bool) {
        idEditando = id
        self.titulo = titulo
        self.completada = completada
        errorMensaje = nil
        mostrandoFormulario = true
    }

    private func ejecutar(_ operacion: @MainActor () async throws -> Void) async {
        errorMensaje = nil
        do {
            try await operacion()
            tareas = try await servicio.obtenerTareas()
        } catch APIError.sesionExpirada {
            alExpirarSesion()
        } catch {
            errorMensaje = error.localizedDescription
        }
    }
}
