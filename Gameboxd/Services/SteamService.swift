//
//  SteamService.swift
//  Gameboxd
//
//  Pide a la API pública de Steam las reseñas de un juego.
//  No necesita clave ni iniciar sesión.
//

import Foundation

enum ErrorSteam: LocalizedError {
    case urlInvalida
    case sinConexion
    case respuestaInvalida
    case datosInvalidos

    var errorDescription: String? {
        switch self {
        case .urlInvalida:
            return "No se pudo armar la dirección de Steam."
        case .sinConexion:
            return "No hay conexión a internet. Revisa tu red e intenta de nuevo."
        case .respuestaInvalida:
            return "Steam no respondió correctamente. Intenta más tarde."
        case .datosInvalidos:
            return "No se pudieron leer las reseñas que mandó Steam."
        }
    }
}

struct SteamService {
    private let direccionBase = "https://api.steampowered.com/IUserReviewsService/GetAppReviews/v1/"

    func cargarResenas(steamId: Int) async throws -> DatosSteam {
        guard let url = URL(string: "\(direccionBase)?appid=\(steamId)&num_per_page=10") else {
            throw ErrorSteam.urlInvalida
        }

        // 1. Pedimos los datos a Steam
        let data: Data
        let respuesta: URLResponse
        do {
            (data, respuesta) = try await URLSession.shared.data(from: url)
        } catch {
            throw ErrorSteam.sinConexion
        }

        // 2. Revisamos que Steam haya contestado bien (código 200)
        guard let http = respuesta as? HTTPURLResponse, http.statusCode == 200 else {
            throw ErrorSteam.respuestaInvalida
        }

        // 3. Convertimos el JSON a nuestros modelos
        do {
            let decodificado = try JSONDecoder().decode(RespuestaSteam.self, from: data)
            return decodificado.response
        } catch {
            throw ErrorSteam.datosInvalidos
        }
    }
}
