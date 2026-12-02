//
//  BuscadorView.swift
//  Gameboxd
//
//  Pantalla 1: buscador de videojuegos con filtros por género y plataforma,
//  y un menú para ordenar y filtrar más.
//

import SwiftUI

struct BuscadorView: View {
    @EnvironmentObject var juegosVM: JuegosViewModel
    @EnvironmentObject var resenasVM: ResenasViewModel

    var body: some View {
        NavigationStack {
            contenido
                .navigationTitle("Gameboxd")
                .searchable(text: $juegosVM.textoBusqueda, prompt: "Busca un juego o estudio")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        menuFiltros
                    }
                }
        }
        .task {
            await juegosVM.cargarJuegos()
            await resenasVM.cargarResenasComunidad()
        }
    }

    @ViewBuilder
    private var contenido: some View {
        if juegosVM.estaCargando {
            VistaCargando(mensaje: "Cargando juegos...")
        } else if let error = juegosVM.mensajeError {
            VistaError(mensaje: error) {
                Task { await juegosVM.cargarJuegos() }
            }
        } else {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Género")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        FiltroOpciones(opciones: juegosVM.generos,
                                       seleccionado: $juegosVM.generoSeleccionado)

                        Text("Plataforma")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        FiltroOpciones(opciones: juegosVM.plataformas,
                                       seleccionado: $juegosVM.plataformaSeleccionada)

                        resumenFiltros
                    }
                    .listRowBackground(Color.clear)
                }

                if juegosVM.juegosFiltrados.isEmpty {
                    Text("No encontramos juegos con esos filtros.")
                        .foregroundStyle(.secondary)
                }

                ForEach(juegosVM.juegosFiltrados) { juego in
                    NavigationLink {
                        DetalleJuegoView(juego: juego)
                    } label: {
                        FilaJuego(juego: juego, promedio: resenasVM.promedio(de: juego))
                    }
                }
            }
        }
    }

    // Cuántos juegos hay y botón para quitar todos los filtros
    private var resumenFiltros: some View {
        HStack {
            Text("\(juegosVM.juegosFiltrados.count) juegos")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            if juegosVM.hayFiltrosActivos {
                Button("Quitar filtros") {
                    juegosVM.quitarFiltros()
                }
                .font(.caption.bold())
                .buttonStyle(.borderless)
            }
        }
    }

    // Menú de la esquina: ordenar y filtros extra
    private var menuFiltros: some View {
        Menu {
            Picker("Ordenar por", selection: $juegosVM.orden) {
                ForEach(OrdenJuegos.allCases) { opcion in
                    Text(opcion.rawValue).tag(opcion)
                }
            }

            Section("Mostrar solo") {
                Toggle("Disponibles en Steam", isOn: $juegosVM.soloEnSteam)
                Toggle("Aclamados (IGN 9 o más)", isOn: $juegosVM.soloAclamados)
            }
        } label: {
            Image(systemName: juegosVM.hayFiltrosActivos
                  ? "line.3.horizontal.decrease.circle.fill"
                  : "line.3.horizontal.decrease.circle")
        }
    }
}

#Preview {
    BuscadorView()
        .environmentObject(JuegosViewModel())
        .environmentObject(ResenasViewModel())
        .preferredColorScheme(.dark)
}
