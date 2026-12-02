//
//  NuevaResenaView.swift
//  Gameboxd
//
//  Pantalla 3: escribir una reseña de un juego, o editar la que ya se escribió.
//

import SwiftUI

struct NuevaResenaView: View {
    let juego: Videojuego
    var resenaExistente: Resena? = nil // si no es nil, se está editando
    @EnvironmentObject var resenasVM: ResenasViewModel
    @EnvironmentObject var perfilVM: PerfilViewModel
    @Environment(\.dismiss) private var dismiss

    // Datos del formulario
    @State private var calificacion = 3
    @State private var texto = ""
    @State private var estado: EstadoJuego = .completado
    @State private var horas = 0
    @State private var yaCargo = false

    var body: some View {
        Form {
            Section {
                HStack(spacing: 12) {
                    PortadaJuego(juego: juego, ancho: 44)
                    VStack(alignment: .leading) {
                        Text(juego.titulo)
                            .font(.headline)
                        Text(juego.desarrollador)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Calificación") {
                EstrellasSelector(calificacion: $calificacion)
            }

            Section("Tu partida") {
                Picker("Estado", selection: $estado) {
                    ForEach(EstadoJuego.allCases) { opcion in
                        Label(opcion.rawValue, systemImage: opcion.icono)
                            .tag(opcion)
                    }
                }

                HStack {
                    Text("Horas jugadas")
                    Spacer()
                    TextField("0", value: $horas, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                }
            }

            Section("Tu opinión") {
                TextEditor(text: $texto)
                    .frame(minHeight: 120)
            }
        }
        .navigationTitle(resenaExistente == nil ? "Reseñar" : "Editar reseña")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(resenaExistente == nil ? "Publicar" : "Guardar") {
                    publicar()
                }
                .disabled(!resenasVM.esTextoValido(texto))
            }
        }
        .onAppear {
            cargarResenaExistente()
        }
    }

    // Si se está editando, llena el formulario con los datos que ya tenía
    private func cargarResenaExistente() {
        if yaCargo { return }
        yaCargo = true

        if let resena = resenaExistente {
            calificacion = resena.calificacion
            texto = resena.texto
            estado = resena.estado
            horas = resena.horas
        }
    }

    private func publicar() {
        if let resena = resenaExistente {
            resenasVM.editarResena(
                resena,
                calificacion: calificacion,
                texto: texto,
                estado: estado,
                horas: horas
            )
        } else {
            resenasVM.publicarResena(
                juego: juego,
                usuario: perfilVM.usuario.nombreUsuario,
                calificacion: calificacion,
                texto: texto,
                estado: estado,
                horas: horas
            )
        }
        dismiss()
    }
}

#Preview {
    NavigationStack {
        NuevaResenaView(juego: Videojuego.ejemplo)
    }
    .environmentObject(ResenasViewModel())
    .environmentObject(PerfilViewModel())
    .preferredColorScheme(.dark)
}
