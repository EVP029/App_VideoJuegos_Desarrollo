//
//  ResenasViewModel.swift
//  Gameboxd
//
//  Maneja las reseñas de la comunidad (JSON) y las del usuario (UserDefaults).
//

import Foundation
import Combine

@MainActor
class ResenasViewModel: ObservableObject {
    @Published var resenasComunidad: [Resena] = []
    @Published var misResenas: [Resena] = []
    @Published var juegosFavoritos: [Int] = [] // id de los juegos favoritos
    @Published var estaCargando = false
    @Published var mensajeError: String?

    private let servicio = JuegosService()
    private let almacenamiento = AlmacenamientoLocal()

    init() {
        misResenas = almacenamiento.cargarResenas()
        juegosFavoritos = almacenamiento.cargarFavoritos()
    }

    // Todas las reseñas, de la más nueva a la más vieja
    var todasLasResenas: [Resena] {
        (misResenas + resenasComunidad).sorted { $0.fecha > $1.fecha }
    }

    var horasTotales: Int {
        misResenas.reduce(0) { $0 + $1.horas }
    }

    var totalFavoritos: Int {
        juegosFavoritos.count
    }

    func cargarResenasComunidad() async {
        if estaCargando || !resenasComunidad.isEmpty { return }

        estaCargando = true
        mensajeError = nil

        do {
            resenasComunidad = try await servicio.cargarResenasComunidad()
        } catch {
            mensajeError = error.localizedDescription
        }

        estaCargando = false
    }

    func resenas(de juego: Videojuego) -> [Resena] {
        todasLasResenas.filter { $0.juegoId == juego.id }
    }

    // Promedio de estrellas de un juego. Es nil si nadie lo ha reseñado.
    func promedio(de juego: Videojuego) -> Double? {
        let lista = resenas(de: juego)
        if lista.isEmpty { return nil }
        let suma = lista.reduce(0) { $0 + $1.calificacion }
        return Double(suma) / Double(lista.count)
    }

    func esTextoValido(_ texto: String) -> Bool {
        !texto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // La reseña que el usuario ya escribió de un juego (nil si no tiene)
    func miResena(de juego: Videojuego) -> Resena? {
        misResenas.first { $0.juegoId == juego.id }
    }

    // Solo se puede escribir una reseña por juego
    func publicarResena(juego: Videojuego, usuario: String, calificacion: Int,
                        texto: String, estado: EstadoJuego, horas: Int) {
        if miResena(de: juego) != nil { return }

        let nueva = Resena(
            juegoId: juego.id,
            usuario: usuario,
            calificacion: calificacion,
            texto: texto.trimmingCharacters(in: .whitespacesAndNewlines),
            estado: estado,
            fecha: Date(),
            esFavorita: false, // los favoritos ahora se guardan aparte
            horas: max(horas, 0)
        )
        misResenas.insert(nueva, at: 0)
        almacenamiento.guardarResenas(misResenas)
    }

    func editarResena(_ resena: Resena, calificacion: Int, texto: String,
                      estado: EstadoJuego, horas: Int) {
        guard let indice = misResenas.firstIndex(where: { $0.id == resena.id }) else { return }

        misResenas[indice].calificacion = calificacion
        misResenas[indice].texto = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        misResenas[indice].estado = estado
        misResenas[indice].horas = max(horas, 0)
        almacenamiento.guardarResenas(misResenas)
    }

    func eliminarResena(_ resena: Resena) {
        misResenas.removeAll { $0.id == resena.id }
        almacenamiento.guardarResenas(misResenas)
    }

    // Sirve para saber si una reseña la escribió el usuario de la app
    func esMia(_ resena: Resena) -> Bool {
        misResenas.contains { $0.id == resena.id }
    }

    // MARK: - Favoritos

    func esFavorito(_ juego: Videojuego) -> Bool {
        juegosFavoritos.contains(juego.id)
    }

    // Si ya era favorito lo quita, si no lo agrega
    func cambiarFavorito(_ juego: Videojuego) {
        if esFavorito(juego) {
            juegosFavoritos.removeAll { $0 == juego.id }
        } else {
            juegosFavoritos.append(juego.id)
        }
        almacenamiento.guardarFavoritos(juegosFavoritos)
    }

    // Para dibujar el corazón en una reseña:
    // en las del usuario depende de sus favoritos, en las demás viene del JSON
    func tieneCorazon(_ resena: Resena) -> Bool {
        if esMia(resena) {
            return juegosFavoritos.contains(resena.juegoId)
        }
        return resena.esFavorita
    }
}
