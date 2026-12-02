//
//  TarjetaResena.swift
//  Gameboxd
//
//  Muestra una reseña con el nombre y la foto de quien la escribió.
//  Si la reseña es del usuario de la app, se usan su nombre y foto actuales,
//  así que se actualizan solos cuando edita su perfil.
//

import SwiftUI

struct TarjetaResena: View {
    let resena: Resena
    var tituloJuego: String? = nil

    @EnvironmentObject var perfilVM: PerfilViewModel
    @EnvironmentObject var resenasVM: ResenasViewModel

    var body: some View {
        let esMia = resenasVM.esMia(resena)

        VStack(alignment: .leading, spacing: 8) {
            if let tituloJuego {
                Text(tituloJuego)
                    .font(.headline)
            }

            HStack(spacing: 8) {
                if esMia {
                    FotoPerfil(fotoPersonal: perfilVM.usuario.fotoPersonal,
                               icono: perfilVM.usuario.fotoPerfil, tamano: 28)
                    Text(perfilVM.usuario.nombreUsuario)
                        .font(.subheadline.bold())
                    Text("Tú")
                        .font(.caption2.bold())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.accentColor.opacity(0.3))
                        .clipShape(Capsule())
                } else {
                    FotoPerfil(fotoPersonal: nil, icono: "person.fill",
                               tamano: 28, colorFondo: .gray)
                    Text(resena.usuario)
                        .font(.subheadline.bold())
                }

                Spacer()

                if resenasVM.tieneCorazon(resena) {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(.pink)
                }
                EstrellasView(calificacion: resena.calificacion)
            }

            Text(resena.texto)
                .font(.body)

            HStack {
                Label(resena.estado.rawValue, systemImage: resena.estado.icono)
                Spacer()
                Label("\(resena.horas) h", systemImage: "clock")
                Text(resena.fecha.formatted(date: .abbreviated, time: .omitted))
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }
}
