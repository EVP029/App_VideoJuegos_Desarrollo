//
//  TarjetaCalificacion.swift
//  Gameboxd
//
//  Cuadro con la calificación de una plataforma (Metacritic, IGN, etc.).
//

import SwiftUI

struct TarjetaCalificacion: View {
    let plataforma: String
    let valor: String
    var detalle: String = ""
    var color: Color = .accentColor

    var body: some View {
        VStack(spacing: 4) {
            Text(valor)
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(width: 64, height: 48)
                .background(color.opacity(0.85))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            Text(plataforma)
                .font(.caption.bold())
            if !detalle.isEmpty {
                Text(detalle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    HStack {
        TarjetaCalificacion(plataforma: "Metacritic", valor: "88", color: .green)
        TarjetaCalificacion(plataforma: "IGN", valor: "9.4", detalle: "de 10", color: .red)
    }
}
