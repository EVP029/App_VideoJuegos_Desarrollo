//
//  PerfilViewModel.swift
//  Gameboxd
//
//  Maneja el perfil del usuario y lo guarda en UserDefaults.
//

import Foundation
import Combine
import UIKit

@MainActor
class PerfilViewModel: ObservableObject {
    @Published var usuario: Usuario
    @Published var mensajeError: String?

    let fotosDisponibles = [
        "person.crop.circle.fill",
        "gamecontroller.fill",
        "star.circle.fill",
        "flame.fill",
        "moon.stars.fill",
        "crown.fill",
        "bolt.fill",
        "leaf.fill"
    ]

    private let almacenamiento = AlmacenamientoLocal()

    init() {
        usuario = almacenamiento.cargarUsuario() ?? Usuario.nuevo
    }

    // Regresa true si se pudo guardar, false si hay un dato incorrecto
    func guardarCambios(nombre: String, correo: String, biografia: String,
                        foto: String, fotoPersonal: Data?, banner: Data?) -> Bool {
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespaces)
        let correoLimpio = correo.trimmingCharacters(in: .whitespaces)

        if nombreLimpio.isEmpty {
            mensajeError = "El nombre de usuario no puede estar vacío."
            return false
        }

        if !correoLimpio.isEmpty && !(correoLimpio.contains("@") && correoLimpio.contains(".")) {
            mensajeError = "Escribe un correo válido o déjalo vacío."
            return false
        }

        usuario = Usuario(
            nombreUsuario: nombreLimpio,
            correo: correoLimpio,
            fotoPerfil: foto,
            biografia: biografia,
            fotoPersonal: fotoPersonal,
            banner: banner
        )
        almacenamiento.guardarUsuario(usuario)
        mensajeError = nil
        return true
    }

    // Hace la imagen más chica para que no pese mucho en UserDefaults
    // (400 px para la foto de perfil, más para el banner).
    // Regresa nil si los datos no son una imagen.
    func reducirFoto(_ datos: Data, ladoMaximo: CGFloat = 400) -> Data? {
        guard let imagen = UIImage(data: datos) else {
            return nil
        }

        let escala = min(1, ladoMaximo / max(imagen.size.width, imagen.size.height))
        let nuevoTamano = CGSize(width: imagen.size.width * escala,
                                 height: imagen.size.height * escala)

        let dibujador = UIGraphicsImageRenderer(size: nuevoTamano)
        let reducida = dibujador.image { _ in
            imagen.draw(in: CGRect(origin: .zero, size: nuevoTamano))
        }
        return reducida.jpegData(compressionQuality: 0.7)
    }
}
