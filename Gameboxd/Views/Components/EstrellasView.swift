//
//  EstrellasView.swift
//  Gameboxd
//
//  Dos componentes de estrellas:
//  - EstrellasView: solo muestra la calificación.
//  - EstrellasSelector: deja elegir la calificación (usa @Binding).
//

import SwiftUI

struct EstrellasView: View {
    let calificacion: Int
    var tamano: Font = .caption

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { numero in
                Image(systemName: numero <= calificacion ? "star.fill" : "star")
                    .foregroundStyle(.yellow)
            }
        }
        .font(tamano)
    }
}

struct EstrellasSelector: View {
    @Binding var calificacion: Int

    var body: some View {
        HStack(spacing: 12) {
            ForEach(1...5, id: \.self) { numero in
                Button {
                    calificacion = numero
                } label: {
                    Image(systemName: numero <= calificacion ? "star.fill" : "star")
                        .font(.title)
                        .foregroundStyle(.yellow)
                }
                // Sin esto, dentro de un Form se presionan todos los botones a la vez
                .buttonStyle(.borderless)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    VStack(spacing: 20) {
        EstrellasView(calificacion: 3)
        EstrellasSelector(calificacion: .constant(4))
    }
}
