//
//  FiltroOpciones.swift
//  Gameboxd
//
//  Botones horizontales para elegir una opción de filtro (usa @Binding).
//  Se usa para los géneros y para las plataformas.
//

import SwiftUI

struct FiltroOpciones: View {
    let opciones: [String]
    @Binding var seleccionado: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(opciones, id: \.self) { opcion in
                    Button {
                        seleccionado = opcion
                    } label: {
                        Text(opcion)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(opcion == seleccionado ? Color.accentColor : Color.gray.opacity(0.25))
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.borderless)
                }
            }
        }
    }
}

#Preview {
    FiltroOpciones(opciones: ["Todos", "RPG", "Aventura"], seleccionado: .constant("Todos"))
}
