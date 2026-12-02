//
//  Resena.swift
//  Gameboxd
//

import Foundation

// Estado en el que el usuario tiene el juego.
// Es enum porque solo puede ser una de estas opciones.
enum EstadoJuego: String, Codable, CaseIterable, Identifiable {
    case completado = "Completado"
    case jugando = "Jugando"
    case abandonado = "Abandonado"
    case pendiente = "Pendiente"

    var id: String { rawValue }

    var icono: String {
        switch self {
        case .completado: return "checkmark.seal.fill"
        case .jugando: return "play.circle.fill"
        case .abandonado: return "xmark.circle.fill"
        case .pendiente: return "clock.fill"
        }
    }
}

// Una reseña escrita por un usuario sobre un videojuego.
// Algunos datos son "var" porque el usuario puede editar su reseña.
struct Resena: Identifiable, Codable {
    var id = UUID()
    let juegoId: Int
    let usuario: String
    var calificacion: Int // de 1 a 5 estrellas
    var texto: String
    var estado: EstadoJuego
    let fecha: Date
    let esFavorita: Bool
    var horas: Int
}
