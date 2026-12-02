//
//  SteamViewModel.swift
//  Gameboxd
//
//  Maneja las reseñas de Steam de un juego (se usa en la pantalla de detalle).
//

import Foundation
import Combine

@MainActor
class SteamViewModel: ObservableObject {
    @Published var resenas: [ResenaSteam] = []
    @Published var resumen: ResumenSteam?
    @Published var estaCargando = false
    @Published var mensajeError: String?

    private let servicio = SteamService()

    // Porcentaje de reseñas positivas, por ejemplo 98
    var porcentajePositivo: Int? {
        guard let total = resumen?.totalResenas, total > 0,
              let positivas = resumen?.totalPositivas else {
            return nil
        }
        return positivas * 100 / total
    }

    func cargarResenas(de juego: Videojuego) async {
        // Los juegos que no están en Steam no se buscan
        guard let steamId = juego.steamId else { return }
        if estaCargando || !resenas.isEmpty { return }

        estaCargando = true
        mensajeError = nil

        do {
            let datos = try await servicio.cargarResenas(steamId: steamId)
            resumen = datos.resumen
            resenas = datos.resenas ?? []
        } catch {
            mensajeError = error.localizedDescription
        }

        estaCargando = false
    }
}
