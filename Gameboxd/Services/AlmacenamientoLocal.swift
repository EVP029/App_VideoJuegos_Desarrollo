//
//  AlmacenamientoLocal.swift
//  Gameboxd
//
//  Guarda y lee datos del usuario con UserDefaults.
//

import Foundation

struct AlmacenamientoLocal {
    private let defaults = UserDefaults.standard
    private let claveResenas = "misResenas"
    private let claveUsuario = "usuario"
    private let claveFavoritos = "juegosFavoritos"

    // MARK: - Reseñas

    func guardarResenas(_ resenas: [Resena]) {
        if let data = try? JSONEncoder().encode(resenas) {
            defaults.set(data, forKey: claveResenas)
        }
    }

    func cargarResenas() -> [Resena] {
        guard let data = defaults.data(forKey: claveResenas),
              let resenas = try? JSONDecoder().decode([Resena].self, from: data) else {
            return []
        }
        return resenas
    }

    // MARK: - Favoritos (se guardan los id de los juegos)

    func guardarFavoritos(_ ids: [Int]) {
        defaults.set(ids, forKey: claveFavoritos)
    }

    func cargarFavoritos() -> [Int] {
        defaults.array(forKey: claveFavoritos) as? [Int] ?? []
    }

    // MARK: - Usuario

    func guardarUsuario(_ usuario: Usuario) {
        if let data = try? JSONEncoder().encode(usuario) {
            defaults.set(data, forKey: claveUsuario)
        }
    }

    func cargarUsuario() -> Usuario? {
        guard let data = defaults.data(forKey: claveUsuario) else {
            return nil
        }
        return try? JSONDecoder().decode(Usuario.self, from: data)
    }
}
