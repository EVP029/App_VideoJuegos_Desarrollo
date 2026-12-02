//
//  GameboxdApp.swift
//  Gameboxd
//
//  Punto de entrada de la app. Aquí se crean los ViewModels que
//  comparten varias pantallas y se pasan con .environmentObject.
//

import SwiftUI

@main
struct GameboxdApp: App {
    @StateObject private var juegosVM = JuegosViewModel()
    @StateObject private var resenasVM = ResenasViewModel()
    @StateObject private var perfilVM = PerfilViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(juegosVM)
                .environmentObject(resenasVM)
                .environmentObject(perfilVM)
                .preferredColorScheme(.dark)
        }
    }
}
