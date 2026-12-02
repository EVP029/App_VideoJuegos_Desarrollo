//
//  ContentView.swift
//  Gameboxd
//
//  Pantalla principal con las pestañas. Cada pestaña tiene su propio NavigationStack.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            BuscadorView()
                .tabItem {
                    Label("Buscar", systemImage: "magnifyingglass")
                }

            ComunidadView()
                .tabItem {
                    Label("Comunidad", systemImage: "person.3.fill")
                }

            PerfilView()
                .tabItem {
                    Label("Perfil", systemImage: "person.crop.circle")
                }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(JuegosViewModel())
        .environmentObject(ResenasViewModel())
        .environmentObject(PerfilViewModel())
        .preferredColorScheme(.dark)
}
