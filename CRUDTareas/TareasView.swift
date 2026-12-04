import SwiftUI

struct TareasView: View {
    @State private var viewModel: TareasViewModel
    let alCerrarSesion: () -> Void

    init(viewModel: TareasViewModel, alCerrarSesion: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.alCerrarSesion = alCerrarSesion
    }

    var body: some View {
        NavigationStack {
            List(viewModel.tareas) { tarea in
                fila(tarea)
            }
            .overlay {
                if viewModel.tareas.isEmpty {
                    ContentUnavailableView("Sin tareas", systemImage: "checklist")
                }
            }
            .navigationTitle("Tareas")
            .toolbar {
                Button("Salir", action: alCerrarSesion)
                Button("Nueva", systemImage: "plus", action: viewModel.nuevaTarea)
            }
            .task { await viewModel.cargar() }
            .refreshable { await viewModel.cargar() }
            .alert("Algo salió mal", isPresented: alertaVisible) {
                Button("OK") { viewModel.errorMensaje = nil }
            } message: {
                Text(viewModel.errorMensaje ?? "")
            }
            .sheet(isPresented: $viewModel.mostrandoFormulario) {
                TareaFormView(viewModel: viewModel)
            }
        }
    }

    private func fila(_ tarea: Tarea) -> some View {
        HStack {
            Button {
                Task { await viewModel.alternarCompletada(tarea) }
            } label: {
                Image(systemName: tarea.completada ? "checkmark.circle.fill" : "circle")
            }
            .buttonStyle(.borderless)
            Text(tarea.titulo).strikethrough(tarea.completada)
        }
        .contentShape(Rectangle())
        .onTapGesture { viewModel.editar(tarea) }
        .swipeActions {
            Button("Eliminar", systemImage: "trash", role: .destructive) {
                Task { await viewModel.eliminar(tarea) }
            }
        }
    }

    private var alertaVisible: Binding<Bool> {
        Binding(
            get: { viewModel.errorMensaje != nil && !viewModel.mostrandoFormulario },
            set: { if !$0 { viewModel.errorMensaje = nil } }
        )
    }
}
