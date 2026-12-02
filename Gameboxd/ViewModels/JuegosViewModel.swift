//
//  JuegosViewModel.swift
//  Gameboxd
//
//  Maneja el catálogo de juegos, la búsqueda y los filtros.
//

import Foundation
import Combine

@MainActor
class JuegosViewModel: ObservableObject {
    @Published var juegos: [Videojuego] = []
    @Published var estaCargando = false
    @Published var mensajeError: String?

    // Búsqueda y filtros
    @Published var textoBusqueda = ""
    @Published var generoSeleccionado = "Todos"
    @Published var plataformaSeleccionada = "Todas"
    @Published var orden: OrdenJuegos = .predeterminado
    @Published var soloEnSteam = false
    @Published var soloAclamados = false // IGN de 9 o más

    let plataformas = ["Todas", "PC", "PlayStation", "Xbox", "Nintendo", "Móvil"]

    private let servicio = JuegosService()

    // Lista de géneros para los filtros, sin repetir y en orden
    var generos: [String] {
        let unicos = Set(juegos.map { $0.genero })
        return ["Todos"] + unicos.sorted()
    }

    // Sirve para mostrar el botón "Quitar filtros"
    var hayFiltrosActivos: Bool {
        generoSeleccionado != "Todos"
            || plataformaSeleccionada != "Todas"
            || orden != .predeterminado
            || soloEnSteam
            || soloAclamados
    }

    // Juegos que cumplen con la búsqueda y todos los filtros, ya ordenados
    var juegosFiltrados: [Videojuego] {
        let filtrados = juegos.filter { juego in
            let coincideTexto = textoBusqueda.isEmpty
                || juego.titulo.localizedCaseInsensitiveContains(textoBusqueda)
                || juego.desarrollador.localizedCaseInsensitiveContains(textoBusqueda)
            let coincideGenero = generoSeleccionado == "Todos" || juego.genero == generoSeleccionado
            let coincidePlataforma = estaDisponible(juego, en: plataformaSeleccionada)
            let coincideSteam = !soloEnSteam || juego.estaEnSteam
            let coincideIGN = !soloAclamados || (juego.calificacionIGN ?? 0) >= 9

            return coincideTexto && coincideGenero && coincidePlataforma && coincideSteam && coincideIGN
        }

        switch orden {
        case .predeterminado:
            return filtrados
        case .nombre:
            return filtrados.sorted { $0.titulo < $1.titulo }
        case .recientes:
            return filtrados.sorted { $0.anio > $1.anio }
        case .antiguos:
            return filtrados.sorted { $0.anio < $1.anio }
        case .ign:
            return filtrados.sorted { ($0.calificacionIGN ?? 0) > ($1.calificacionIGN ?? 0) }
        }
    }

    // "PlayStation" incluye PS3, PS4 y PS5; "Nintendo" incluye Switch y Wii U, etc.
    func estaDisponible(_ juego: Videojuego, en plataforma: String) -> Bool {
        if plataforma == "Todas" { return true }

        return juego.plataformas.contains { nombre in
            if plataforma == "Nintendo" {
                return nombre.contains("Nintendo") || nombre.contains("Wii")
            }
            return nombre.contains(plataforma)
        }
    }

    func quitarFiltros() {
        generoSeleccionado = "Todos"
        plataformaSeleccionada = "Todas"
        orden = .predeterminado
        soloEnSteam = false
        soloAclamados = false
    }

    func cargarJuegos() async {
        // Si ya se están cargando o ya están cargados, no hacemos nada
        if estaCargando || !juegos.isEmpty { return }

        estaCargando = true
        mensajeError = nil

        do {
            juegos = try await servicio.cargarJuegos()
        } catch {
            mensajeError = error.localizedDescription
        }

        estaCargando = false
    }

    func juego(conId id: Int) -> Videojuego? {
        juegos.first { $0.id == id }
    }
}
