//
//  JuegosService.swift
//  Gameboxd
//
//  Lee los archivos JSON que vienen dentro de la app.
//

import Foundation

// Errores que pueden pasar al leer los datos
enum ErrorDatos: LocalizedError {
    case archivoNoEncontrado(String)
    case datosInvalidos(String)

    var errorDescription: String? {
        switch self {
        case .archivoNoEncontrado(let nombre):
            return "No se encontró el archivo \(nombre).json."
        case .datosInvalidos(let nombre):
            return "El archivo \(nombre).json tiene un formato incorrecto."
        }
    }
}

struct JuegosService {

    func cargarJuegos() async throws -> [Videojuego] {
        // Pequeña espera para simular que los datos vienen de internet
        try await Task.sleep(nanoseconds: 800_000_000)
        return try leerJSON(nombre: "juegos")
    }

    func cargarResenasComunidad() async throws -> [Resena] {
        try await Task.sleep(nanoseconds: 600_000_000)
        return try leerJSON(nombre: "resenas")
    }

    // Función genérica: sirve para leer cualquier JSON del proyecto
    private func leerJSON<T: Decodable>(nombre: String) throws -> T {
        guard let url = Bundle.main.url(forResource: nombre, withExtension: "json") else {
            throw ErrorDatos.archivoNoEncontrado(nombre)
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(T.self, from: data)
        } catch {
            throw ErrorDatos.datosInvalidos(nombre)
        }
    }
}
