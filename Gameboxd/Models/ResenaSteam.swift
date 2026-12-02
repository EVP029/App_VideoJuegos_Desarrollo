//
//  ResenaSteam.swift
//  Gameboxd
//
//  Modelos para leer la respuesta de la API de reseñas de Steam.
//  Usamos CodingKeys para pasar los nombres en inglés de Steam a nombres en español.
//

import Foundation

// La respuesta completa de Steam viene dentro de "response"
struct RespuestaSteam: Codable {
    let response: DatosSteam
}

struct DatosSteam: Codable {
    let resumen: ResumenSteam?
    let resenas: [ResenaSteam]?

    enum CodingKeys: String, CodingKey {
        case resumen = "query_summary"
        case resenas = "reviews"
    }
}

// Resumen general de las reseñas del juego en Steam
struct ResumenSteam: Codable {
    let descripcion: String?  // por ejemplo "Overwhelmingly Positive"
    let totalPositivas: Int?
    let totalResenas: Int?

    enum CodingKeys: String, CodingKey {
        case descripcion = "review_score_desc"
        case totalPositivas = "total_positive"
        case totalResenas = "total_reviews"
    }
}

// Una reseña escrita por alguien en Steam
struct ResenaSteam: Codable, Identifiable {
    let id: String
    let autor: AutorSteam
    let texto: String
    let fechaCreacion: Int // segundos desde 1970
    let recomendado: Bool
    let votosUtiles: Int?

    enum CodingKeys: String, CodingKey {
        case id = "recommendationid"
        case autor = "author"
        case texto = "review"
        case fechaCreacion = "timestamp_created"
        case recomendado = "voted_up"
        case votosUtiles = "votes_up"
    }

    var fecha: Date {
        Date(timeIntervalSince1970: TimeInterval(fechaCreacion))
    }

    var horasJugadas: Int {
        (autor.minutosJugados ?? 0) / 60
    }
}

struct AutorSteam: Codable {
    let minutosJugados: Int?

    enum CodingKeys: String, CodingKey {
        case minutosJugados = "playtime_forever"
    }
}
