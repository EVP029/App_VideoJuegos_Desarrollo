//
//  OrdenJuegos.swift
//  Gameboxd
//

import Foundation

// Formas de ordenar la lista del buscador.
// Es enum porque solo puede ser una de estas opciones.
enum OrdenJuegos: String, CaseIterable, Identifiable {
    case predeterminado = "Predeterminado"
    case nombre = "Nombre (A-Z)"
    case recientes = "Más recientes"
    case antiguos = "Más antiguos"
    case ign = "Mejor calificados en IGN"

    var id: String { rawValue }
}
