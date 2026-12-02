//
//  EstadosCarga.swift
//  Gameboxd
//
//  Vistas para mostrar cuando algo está cargando o cuando hubo un error.
//

import SwiftUI

struct VistaCargando: View {
    let mensaje: String

    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .controlSize(.large)
            Text(mensaje)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct VistaError: View {
    let mensaje: String
    let reintentar: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle)
                .foregroundStyle(.orange)
            Text("Algo salió mal")
                .font(.headline)
            Text(mensaje)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Reintentar", action: reintentar)
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

#Preview {
    VStack {
        VistaCargando(mensaje: "Cargando juegos...")
        VistaError(mensaje: "No se encontró el archivo juegos.json.") { }
    }
}
