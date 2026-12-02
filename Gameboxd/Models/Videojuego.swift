//
//  Videojuego.swift
//  Gameboxd
//

import Foundation

// Un videojuego del catálogo. Se lee del archivo juegos.json.
// Es struct porque solo guarda datos y no cambia.
struct Videojuego: Identifiable, Codable, Hashable {
    let id: Int
    let titulo: String
    let desarrollador: String
    let genero: String
    let anio: Int
    let plataformas: [String]
    let portada: String           // SF Symbol que se usa si no hay imagen
    let steamId: Int?             // número del juego en Steam (nil si no está en Steam)
    let rawgSlug: String          // nombre del juego en RAWG, para el link de su página
    let calificacionIGN: Double?  // calificación de IGN (dato fijo, IGN no tiene API)
    let imagenRAWG: String?       // imagen de RAWG para los juegos que no están en Steam

    var estaEnSteam: Bool {
        steamId != nil
    }

    // Portada: primero la de Steam y, si el juego no está en Steam, la de RAWG
    var urlPortada: URL? {
        if let steamId {
            return URL(string: "https://shared.akamai.steamstatic.com/store_item_assets/steam/apps/\(steamId)/library_600x900.jpg")
        }
        if let imagenRAWG {
            return URL(string: imagenRAWG)
        }
        return nil
    }

    // IGN: 10 se muestra como "10" y 9.4 como "9.4"
    var textoIGN: String? {
        guard let calificacionIGN else { return nil }
        if calificacionIGN == calificacionIGN.rounded() {
            return String(Int(calificacionIGN))
        }
        return String(format: "%.1f", calificacionIGN)
    }

    // Página del juego en RAWG (RAWG pide poner un link a su sitio)
    var urlRAWG: URL? {
        URL(string: "https://rawg.io/games/\(rawgSlug)")
    }

    // Juego de ejemplo para los Previews de Xcode
    static let ejemplo = Videojuego(
        id: 3,
        titulo: "Hollow Knight",
        desarrollador: "Team Cherry",
        genero: "Metroidvania",
        anio: 2017,
        plataformas: ["PC", "Nintendo Switch"],
        portada: "moon.stars.fill",
        steamId: 367520,
        rawgSlug: "hollow-knight",
        calificacionIGN: 9.4,
        imagenRAWG: nil
    )
}
