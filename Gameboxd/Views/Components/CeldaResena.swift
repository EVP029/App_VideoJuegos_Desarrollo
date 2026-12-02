//
//  CeldaResena.swift
//  Gameboxd
//
//  Celda de la cuadrícula del perfil: portada del juego y estrellas de la reseña.
//

import SwiftUI

struct CeldaResena: View {
    let juego: Videojuego
    let resena: Resena
    var ancho: CGFloat = 105

    var body: some View {
        VStack(spacing: 4) {
            PortadaJuego(juego: juego, ancho: ancho)
                .overlay(alignment: .topTrailing) {
                    if resena.esFavorita {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundStyle(.pink)
                            .padding(5)
                            .background(.black.opacity(0.6))
                            .clipShape(Circle())
                            .padding(4)
                    }
                }
            EstrellasView(calificacion: resena.calificacion, tamano: .caption2)
        }
    }
}
