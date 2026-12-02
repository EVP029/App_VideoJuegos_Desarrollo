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
                        Text(resena.fecha.formatted(date: .long, time: .omitted))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                HStack {
                    EstrellasView(calificacion: resena.calificacion, tamano: .title3)
                    if resena.esFavorita {
                        Image(systemName: "heart.fill")
                            .font(.title3)
                            .foregroundStyle(.pink)
                    }
                }

                Text(resena.texto)
                    .font(.body)

                HStack(spacing: 20) {
                    Label(resena.estado.rawValue, systemImage: resena.estado.icono)
                    Label("\(resena.horas) h jugadas", systemImage: "clock")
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
                resenasVM.eliminarResena(resena)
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
