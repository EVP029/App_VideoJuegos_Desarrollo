//
//  BannerPerfil.swift
//  Gameboxd
//
//  Imagen de portada del perfil con un degradado a negro hacia abajo.
//  Si el usuario no ha elegido banner, se muestra un degradado de colores.
//

import SwiftUI

struct BannerPerfil: View {
    let banner: Data?
    var alto: CGFloat = 220

    var body: some View {
        // Color.clear marca el tamaño y la imagen se pone encima,
        // así la imagen no hace más ancha la pantalla
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: alto)
            .overlay {
                fondo
            }
            .overlay {
                LinearGradient(colors: [.clear, .black],
                               startPoint: .center,
                               endPoint: .bottom)
            }
            .clipped()
    }

    @ViewBuilder
    private var fondo: some View {
        if let banner, let imagen = UIImage(data: banner) {
            Image(uiImage: imagen)
                .resizable()
                .scaledToFill()
        } else {
            LinearGradient(colors: [.accentColor, .indigo],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
        }
    }
}

#Preview {
    BannerPerfil(banner: nil)
        .preferredColorScheme(.dark)
}
