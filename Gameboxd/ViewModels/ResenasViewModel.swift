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
    @Published var estaCargando = false
    @Published var mensajeError: String?

    private let servicio = JuegosService()
    private let almacenamiento = AlmacenamientoLocal()

    init() {
        misResenas = almacenamiento.cargarResenas()
    }

    // Todas las reseñas, de la más nueva a la más vieja
    var todasLasResenas: [Resena] {
        (misResenas + resenasComunidad).sorted { $0.fecha > $1.fecha }
    }

    var horasTotales: Int {
        misResenas.reduce(0) { $0 + $1.horas }
    }

    var totalFavoritos: Int {
        misResenas.filter { $0.esFavorita }.count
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

    func publicarResena(juego: Videojuego, usuario: String, calificacion: Int,
                        texto: String, estado: EstadoJuego, horas: Int, esFavorita: Bool) {
        let nueva = Resena(
            juegoId: juego.id,
            usuario: usuario,
            calificacion: calificacion,
            texto: texto.trimmingCharacters(in: .whitespacesAndNewlines),
            estado: estado,
            fecha: Date(),
            esFavorita: esFavorita,
            horas: max(horas, 0)
        )
        misResenas.insert(nueva, at: 0)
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

    // Reseñas del usuario que marcó como favoritas
    var misFavoritas: [Resena] {
        misResenas.filter { $0.esFavorita }
    }
}
