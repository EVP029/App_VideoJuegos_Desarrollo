//
//  SelectorFoto.swift
//  Gameboxd
//
//  Deja elegir la foto de perfil entre varios íconos (usa @Binding).
//

import SwiftUI

struct SelectorFoto: View {
    @Binding var fotoSeleccionada: String
    let opciones: [String]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(opciones, id: \.self) { foto in
                    Button {
                        fotoSeleccionada = foto
                    } label: {
                        Image(systemName: foto)
                            .font(.title)
                            .frame(width: 56, height: 56)
                            .background(foto == fotoSeleccionada ? Color.accentColor : Color.gray.opacity(0.25))
                            .foregroundStyle(.white)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.borderless)
                }
            }
            .padding(.vertical, 4)
        }
    }
}
