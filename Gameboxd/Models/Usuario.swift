//
//  Usuario.swift
//  Gameboxd
//

import Foundation

// Perfil del usuario que usa la app. Se guarda en UserDefaults.
struct Usuario: Codable {
    var nombreUsuario: String
    var correo: String
    var fotoPerfil: String  // ícono (SF Symbol) que se usa si no hay foto
    var biografia: String
    var fotoPersonal: Data? // foto elegida de la galería, ya reducida de tamaño
    var banner: Data?       // imagen de portada del perfil

    // Perfil que se muestra la primera vez que se abre la app
    static let nuevo = Usuario(
        nombreUsuario: "jugador",
        correo: "",
        fotoPerfil: "person.crop.circle.fill",
        biografia: "Toca \"Editar perfil\" para contar qué tipo de jugador eres.",
        fotoPersonal: nil,
        banner: nil
    )
}
