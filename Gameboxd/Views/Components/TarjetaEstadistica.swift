//
//  TarjetaEstadistica.swift
//  Gameboxd
//
//  Un número con su título, para las estadísticas del perfil.
//

import SwiftUI

struct TarjetaEstadistica: View {
    let valor: String
    let titulo: String
    let icono: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icono)
                .foregroundStyle(Color.accentColor)
            Text(valor)
                .font(.title2.bold())
            Text(titulo)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
