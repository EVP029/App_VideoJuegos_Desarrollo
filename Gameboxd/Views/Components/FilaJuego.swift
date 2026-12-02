//
//  FilaJuego.swift
//  Gameboxd
//
//  Fila que se usa en la lista del buscador.
//

import SwiftUI

struct FilaJuego: View {
    let juego: Videojuego
    let promedio: Double?

    var body: some View {
        HStack(spacing: 14) {
            PortadaJuego(juego: juego, ancho: 50)

            VStack(alignment: .leading, spacing: 4) {
                Text(juego.titulo)
                    .font(.headline)
                Text("\(juego.desarrollador) · \(String(juego.anio))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(juego.genero)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.accentColor.opacity(0.25))
                    .clipShape(Capsule())
            }

            Spacer()

            if let promedio {
                Label(String(format: "%.1f", promedio), systemImage: "star.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(.yellow)
            }
        }
        .padding(.vertical, 4)
    }
}
