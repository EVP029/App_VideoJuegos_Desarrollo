//
//  DetalleJuegoView.swift
//  Gameboxd
//
//  Pantalla 2: información del juego, reseñas de Gameboxd y reseñas reales de Steam.
//

import SwiftUI

struct DetalleJuegoView: View {
    let juego: Videojuego
    @EnvironmentObject var resenasVM: ResenasViewModel
    @StateObject private var steamVM = SteamViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                encabezado

                seccionCriticas

                botones

                Text("Reseñas de Gameboxd")
                    .font(.title2.bold())

                seccionResenas

                Text("Reseñas de Steam")
                    .font(.title2.bold())
                    .padding(.top, 8)

                seccionSteam
            }
            .padding()
        }
        .navigationTitle(juego.titulo)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await resenasVM.cargarResenasComunidad()
            await steamVM.cargarResenas(de: juego)
        }
    }

    // Botón de reseña (escribir o editar) y botón de favorito
    private var botones: some View {
        let miResena = resenasVM.miResena(de: juego)
        let esFavorito = resenasVM.esFavorito(juego)

        return HStack(spacing: 10) {
            NavigationLink {
                NuevaResenaView(juego: juego, resenaExistente: miResena)
            } label: {
                Label(miResena == nil ? "Escribir reseña" : "Editar mi reseña",
                      systemImage: miResena == nil ? "square.and.pencil" : "pencil")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Button {
                resenasVM.cambiarFavorito(juego)
            } label: {
                Label(esFavorito ? "Favorito" : "Agregar",
                      systemImage: esFavorito ? "heart.fill" : "heart")
                    .font(.headline)
                    .padding()
                    .background(Color.gray.opacity(0.25))
                    .foregroundStyle(esFavorito ? .pink : .white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    // Calificaciones de otras plataformas: IGN (dato del JSON), Steam (API) y Gameboxd
    private var seccionCriticas: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Calificaciones")
                .font(.title2.bold())

            HStack(alignment: .top) {
                if let textoIGN = juego.textoIGN {
                    TarjetaCalificacion(plataforma: "IGN", valor: textoIGN,
                                        detalle: "de 10", color: .red)
                }

                if let porcentaje = steamVM.porcentajePositivo {
                    TarjetaCalificacion(plataforma: "Steam", valor: "\(porcentaje)%",
                                        detalle: "positivas", color: .blue)
                }

                if let promedio = resenasVM.promedio(de: juego) {
                    TarjetaCalificacion(plataforma: "Gameboxd",
                                        valor: String(format: "%.1f", promedio),
                                        detalle: "de 5", color: .purple)
                }
            }

            // La imagen de los juegos que no están en Steam viene de RAWG,
            // y RAWG pide poner un link a su página donde se usan sus imágenes
            if juego.imagenRAWG != nil, let urlRAWG = juego.urlRAWG {
                Link("Imagen: RAWG.io", destination: urlRAWG)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var encabezado: some View {
        HStack(alignment: .top, spacing: 16) {
            PortadaJuego(juego: juego, ancho: 110)

            VStack(alignment: .leading, spacing: 6) {
                Text(juego.titulo)
                    .font(.title2.bold())
                Text(juego.desarrollador)
                    .foregroundStyle(.secondary)
                Text("\(juego.genero) · \(String(juego.anio))")
                    .font(.subheadline)
                Text(juego.plataformas.joined(separator: ", "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // Reseñas escritas en Gameboxd (JSON local + las del usuario)
    @ViewBuilder
    private var seccionResenas: some View {
        let resenas = resenasVM.resenas(de: juego)

        if resenasVM.estaCargando {
            VistaCargando(mensaje: "Cargando reseñas...")
        } else if let error = resenasVM.mensajeError {
            VistaError(mensaje: error) {
                Task { await resenasVM.cargarResenasComunidad() }
            }
        } else if resenas.isEmpty {
            Text("Nadie ha reseñado este juego todavía. ¡Sé el primero!")
                .foregroundStyle(.secondary)
        } else {
            ForEach(resenas) { resena in
                TarjetaResena(resena: resena)
                Divider()
            }
        }
    }

    // Reseñas reales que vienen de la API de Steam
    @ViewBuilder
    private var seccionSteam: some View {
        if !juego.estaEnSteam {
            Label("Este juego no está disponible en Steam.", systemImage: "xmark.circle")
                .foregroundStyle(.secondary)
        } else if steamVM.estaCargando {
            VistaCargando(mensaje: "Cargando reseñas de Steam...")
        } else if let error = steamVM.mensajeError {
            VistaError(mensaje: error) {
                Task { await steamVM.cargarResenas(de: juego) }
            }
        } else if steamVM.resenas.isEmpty {
            Text("Steam no tiene reseñas recientes de este juego.")
                .foregroundStyle(.secondary)
        } else {
            if let descripcion = steamVM.resumen?.descripcion {
                Text("Calificación en Steam: \(descripcion)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ForEach(steamVM.resenas) { resena in
                TarjetaResenaSteam(resena: resena)
                Divider()
            }
        }
    }
}

#Preview {
    NavigationStack {
        DetalleJuegoView(juego: Videojuego.ejemplo)
    }
    .environmentObject(ResenasViewModel())
    .environmentObject(PerfilViewModel())
    .preferredColorScheme(.dark)
}
