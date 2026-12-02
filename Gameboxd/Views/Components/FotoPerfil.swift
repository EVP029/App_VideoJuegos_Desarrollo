//
//  FotoPerfil.swift
//  Gameboxd
//
//  Foto circular de un usuario: usa su foto de la galería si tiene,
//  y si no, el ícono que eligió.
//

import SwiftUI

struct FotoPerfil: View {
    let fotoPersonal: Data?
    let icono: String
    var tamano: CGFloat = 76
    var colorFondo: Color = .accentColor

    var body: some View {
        if let fotoPersonal, let imagen = UIImage(data: fotoPersonal) {
            Image(uiImage: imagen)
                .resizable()
                .scaledToFill()
                .frame(width: tamano, height: tamano)
                .clipShape(Circle())
        } else {
            Image(systemName: icono)
                .font(.system(size: tamano * 0.5))
                .frame(width: tamano, height: tamano)
                .background(colorFondo)
                .foregroundStyle(.white)
                .clipShape(Circle())
        }
    }
}

#Preview {
    FotoPerfil(fotoPersonal: nil, icono: "gamecontroller.fill")
}
