import SwiftUI

struct LoginView: View {
    @Bindable var viewModel: LoginViewModel

    var body: some View {
        NavigationStack {
            Form {
                TextField("Correo", text: $viewModel.email)
                    .textContentType(.emailAddress)
                SecureField("Contraseña", text: $viewModel.password)
                    .textContentType(.password)

                if let error = viewModel.errorMensaje {
                    Text(error).foregroundStyle(.red)
                }

                Button("Iniciar sesión") {
                    Task { await viewModel.iniciarSesion() }
                }
                .disabled(viewModel.cargando)
            }
            .navigationTitle("Tareas")
        }
    }
}
