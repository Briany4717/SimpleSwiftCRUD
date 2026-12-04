import SwiftUI

struct TareaFormView: View {
    @Bindable var viewModel: TareasViewModel

    var body: some View {
        NavigationStack {
            Form {
                TextField("Título", text: $viewModel.titulo)
                Toggle("Completada", isOn: $viewModel.completada)
                if let error = viewModel.errorMensaje {
                    Text(error).foregroundStyle(.red)
                }
            }
            .navigationTitle(viewModel.idEditando == nil ? "Nueva tarea" : "Editar tarea")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { viewModel.mostrandoFormulario = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") { Task { await viewModel.guardar() } }
                }
            }
        }
    }
}
