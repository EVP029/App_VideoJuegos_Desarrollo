//
//  PerfilView.swift
//  Gameboxd
//
//  Pantalla 5: perfil del usuario al estilo de una red social:
//  banner, foto, datos, estadísticas, favoritos y cuadrícula de reseñas.
//

import SwiftUI

struct PerfilView: View {
    @EnvironmentObject var perfilVM: PerfilViewModel
    @EnvironmentObject var resenasVM: ResenasViewModel
    @EnvironmentObject var juegosVM: JuegosViewModel

    private let columnas = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    cabecera

                    Group {
                        datosUsuario
                        estadisticas

                        NavigationLink {
                            EditarPerfilView()
                        } label: {
                            Text("Editar perfil")
                                .font(.subheadline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(Color.gray.opacity(0.25))
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        if !resenasVM.misFavoritas.isEmpty {
                            seccionFavoritos
                        }

                        seccionMisResenas
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 24)
            }
            .ignoresSafeArea(edges: .top)
            .toolbar(.hidden, for: .navigationBar)
        }
        .task {
            await juegosVM.cargarJuegos()
        }
    }

    // Banner con la foto encima, como en Instagram o Letterboxd
    private var cabecera: some View {
        ZStack(alignment: .bottomLeading) {
            BannerPerfil(banner: perfilVM.usuario.banner)

            FotoPerfil(fotoPersonal: perfilVM.usuario.fotoPersonal,
                       icono: perfilVM.usuario.fotoPerfil, tamano: 96)
                .overlay(Circle().stroke(Color.black, lineWidth: 4))
                .padding(.leading)
                .offset(y: 48)
        }
        .padding(.bottom, 48)
    }

    private var datosUsuario: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(perfilVM.usuario.nombreUsuario)
                .font(.title2.bold())
            if !perfilVM.usuario.correo.isEmpty {
                Text(perfilVM.usuario.correo)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(perfilVM.usuario.biografia)
                .font(.subheadline)
                .padding(.top, 4)
        }
    }

    private var estadisticas: some View {
        HStack {
            TarjetaEstadistica(valor: "\(resenasVM.misResenas.count)",
                               titulo: "Reseñas", icono: "text.bubble.fill")
            TarjetaEstadistica(valor: "\(resenasVM.horasTotales)",
                               titulo: "Horas", icono: "clock.fill")
            TarjetaEstadistica(valor: "\(resenasVM.totalFavoritos)",
                               titulo: "Favoritos", icono: "heart.fill")
        }
        .padding(.vertical, 10)
        .background(Color.gray.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // Fila horizontal con los juegos favoritos (como los "Favorite films" de Letterboxd)
    private var seccionFavoritos: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Favoritos")
                .font(.headline)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(resenasVM.misFavoritas) { resena in
                        if let juego = juegosVM.juego(conId: resena.juegoId) {
                            NavigationLink {
                                DetalleResenaView(resena: resena, juego: juego)
                            } label: {
                                PortadaJuego(juego: juego, ancho: 80)
                            }
                        }
                    }
                }
            }
        }
    }

    // Cuadrícula con las portadas de los juegos que reseñó
    private var seccionMisResenas: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Mis reseñas")
                .font(.headline)

            if resenasVM.misResenas.isEmpty {
                Text("Aún no has reseñado ningún juego. Búscalo en la pestaña Buscar.")
                    .foregroundStyle(.secondary)
            } else {
                LazyVGrid(columns: columnas, spacing: 16) {
                    ForEach(resenasVM.misResenas) { resena in
                        if let juego = juegosVM.juego(conId: resena.juegoId) {
                            NavigationLink {
                                DetalleResenaView(resena: resena, juego: juego)
                            } label: {
                                CeldaResena(juego: juego, resena: resena)
                            }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    PerfilView()
        .environmentObject(PerfilViewModel())
        .environmentObject(ResenasViewModel())
        .environmentObject(JuegosViewModel())
        .preferredColorScheme(.dark)
}
