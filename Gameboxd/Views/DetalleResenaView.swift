//
//  DetalleResenaView.swift
//  Gameboxd
//
//  Pantalla 7: la reseña que el usuario escribió sobre un juego.
//  Se abre desde la cuadrícula o los favoritos del perfil.
//

import SwiftUI

struct DetalleResenaView: View {
    let resena: Resena
    let juego: Videojuego

    @EnvironmentObject var resenasVM: ResenasViewModel
    @EnvironmentObject var perfilVM: PerfilViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var mostrarConfirmacion = false

    // La versión más nueva de la reseña (por si se editó)
    private var resenaActual: Resena {
        resenasVM.misResenas.first { $0.id == resena.id } ?? resena
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Juego reseñado
                HStack(alignment: .top, spacing: 16) {
                    PortadaJuego(juego: juego, ancho: 110)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(juego.titulo)
                            .font(.title2.bold())
                        Text(juego.desarrollador)
                            .foregroundStyle(.secondary)
                        Text("\(juego.genero) · \(String(juego.anio))")
                            .font(.subheadline)
                    }
                }

                // Autor de la reseña (con su nombre y foto actuales)
                HStack(spacing: 10) {
                    FotoPerfil(fotoPersonal: perfilVM.usuario.fotoPersonal,
                               icono: perfilVM.usuario.fotoPerfil, tamano: 36)
                    VStack(alignment: .leading) {
                        Text("Reseña de \(perfilVM.usuario.nombreUsuario)")
                            .font(.subheadline.bold())
                        Text(resenaActual.fecha.formatted(date: .long, time: .omitted))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                HStack {
                    EstrellasView(calificacion: resenaActual.calificacion, tamano: .title3)
                    if resenasVM.esFavorito(juego) {
                        Image(systemName: "heart.fill")
                            .font(.title3)
                            .foregroundStyle(.pink)
                    }
                }

                Text(resenaActual.texto)
                    .font(.body)

                HStack(spacing: 20) {
                    Label(resenaActual.estado.rawValue, systemImage: resenaActual.estado.icono)
                    Label("\(resenaActual.horas) h jugadas", systemImage: "clock")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)

                NavigationLink {
                    DetalleJuegoView(juego: juego)
                } label: {
                    Label("Ver el juego", systemImage: "gamecontroller")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                NavigationLink {
                    NuevaResenaView(juego: juego, resenaExistente: resenaActual)
                } label: {
                    Label("Editar reseña", systemImage: "pencil")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray.opacity(0.25))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Button(role: .destructive) {
                    mostrarConfirmacion = true
                } label: {
                    Label("Borrar reseña", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .padding(.top, 4)
            }
            .padding()
        }
        .navigationTitle("Mi reseña")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("¿Borrar esta reseña?", isPresented: $mostrarConfirmacion,
                            titleVisibility: .visible) {
            Button("Borrar", role: .destructive) {
                resenasVM.eliminarResena(resenaActual)
                dismiss()
            }
        }
    }
}

#Preview {
    NavigationStack {
        DetalleResenaView(
            resena: Resena(juegoId: 3, usuario: "jugador", calificacion: 5,
                           texto: "Una obra maestra.", estado: .completado,
                           fecha: Date(), esFavorita: true, horas: 40),
            juego: Videojuego.ejemplo
        )
    }
    .environmentObject(ResenasViewModel())
    .environmentObject(PerfilViewModel())
    .preferredColorScheme(.dark)
}
