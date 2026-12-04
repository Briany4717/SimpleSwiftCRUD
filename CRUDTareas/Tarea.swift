struct Tarea: Codable, Identifiable, Hashable {
    let id: Int
    var titulo: String
    var completada: Bool
}

struct TareaPayload: Encodable {
    let titulo: String
    let completada: Bool
}
