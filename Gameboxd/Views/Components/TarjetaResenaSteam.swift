//
//  TarjetaResenaSteam.swift
//  Gameboxd
//
//  Muestra una reseña que viene de Steam.
//  En Steam no hay estrellas: solo "recomendado" o "no recomendado".
//

import SwiftUI

struct TarjetaResenaSteam: View {
    let resena: ResenaSteam

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(resena.recomendado ? "Recomendado" : "No recomendado",
                      systemImage: resena.recomendado ? "hand.thumbsup.fill" : "hand.thumbsdown.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(resena.recomendado ? .green : .red)
                Spacer()
                Text(resena.fecha.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(resena.texto)
                .font(.body)
                .lineLimit(6)

            HStack {
                Label("\(resena.horasJugadas) h jugadas", systemImage: "clock")
                Spacer()
                if let votos = resena.votosUtiles, votos > 0 {
                    Label("\(votos) útiles", systemImage: "hand.thumbsup")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }
}
