//
//  PortadaJuego.swift
//  Gameboxd
//
//  Portada de un juego. Si el juego está en Steam, se descarga su imagen real.
//  Mientras carga, o si no hay imagen, se muestra un degradado con un SF Symbol.
//

import SwiftUI

struct PortadaJuego: View {
    let juego: Videojuego
    var ancho: CGFloat = 60

    private let colores: [Color] = [.purple, .blue, .orange, .pink, .green, .red, .teal, .indigo]

    var body: some View {
        AsyncImage(url: juego.urlPortada) { fase in
            if let imagen = fase.image {
                imagen
                    .resizable()
                    .scaledToFill()
            } else {
                portadaDeRespaldo
            }
        }
        .frame(width: ancho, height: ancho * 1.5)
        .clipShape(RoundedRectangle(cornerRadius: ancho * 0.12))
        .shadow(color: .black.opacity(0.4), radius: 4, y: 2)
    }

    private var portadaDeRespaldo: some View {
        ZStack {
            LinearGradient(
                colors: [colores[juego.id % colores.count], .black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: juego.portada)
                .font(.system(size: ancho * 0.4))
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    PortadaJuego(juego: Videojuego.ejemplo, ancho: 120)
}
