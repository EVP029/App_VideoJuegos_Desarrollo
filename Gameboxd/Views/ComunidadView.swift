//
//  ComunidadView.swift
//  Gameboxd
//
//  Pantalla 4: reseñas de todos los usuarios, de la más nueva a la más vieja.
//

import SwiftUI

struct ComunidadView: View {
    @EnvironmentObject var juegosVM: JuegosViewModel
    @EnvironmentObject var resenasVM: ResenasViewModel

    var body: some View {
        NavigationStack {
            contenido
                .navigationTitle("Comunidad")
        }
        .task {
            await juegosVM.cargarJuegos()
            await resenasVM.cargarResenasComunidad()
        }
    }

    @ViewBuilder
    private var contenido: some View {
        if resenasVM.estaCargando {
            VistaCargando(mensaje: "Cargando reseñas...")
        } else if let error = resenasVM.mensajeError {
            VistaError(mensaje: error) {
                Task { await resenasVM.cargarResenasComunidad() }
            }
        } else if resenasVM.todasLasResenas.isEmpty {
            Text("Todavía no hay reseñas.")
                .foregroundStyle(.secondary)
        } else {
            List(resenasVM.todasLasResenas) { resena in
                if let juego = juegosVM.juego(conId: resena.juegoId) {
                    NavigationLink {
                        DetalleJuegoView(juego: juego)
                    } label: {
                        TarjetaResena(resena: resena, tituloJuego: juego.titulo)
                    }
                } else {
                    TarjetaResena(resena: resena)
                }
            }
            .listStyle(.plain)
        }
    }
}

#Preview {
    ComunidadView()
        .environmentObject(JuegosViewModel())
        .environmentObject(ResenasViewModel())
        .environmentObject(PerfilViewModel())
        .preferredColorScheme(.dark)
}
