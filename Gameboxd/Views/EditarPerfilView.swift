//
//  EditarPerfilView.swift
//  Gameboxd
//
//  Pantalla 6: editar el perfil. Los cambios se guardan en UserDefaults.
//  El usuario puede elegir su banner y su foto de la galería con PhotosPicker,
//  o usar uno de los íconos como foto.
//

import SwiftUI
import PhotosUI

struct EditarPerfilView: View {
    @EnvironmentObject var perfilVM: PerfilViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var nombre = ""
    @State private var correo = ""
    @State private var biografia = ""
    @State private var foto = ""
    @State private var fotoPersonal: Data?
    @State private var fotoElegida: PhotosPickerItem?
    @State private var banner: Data?
    @State private var bannerElegido: PhotosPickerItem?
    @State private var cargandoFoto = false
    @State private var mostrarError = false
    @State private var mensajeAlerta = ""

    var body: some View {
        Form {
            Section("Banner") {
                ZStack {
                    BannerPerfil(banner: banner, alto: 140)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    if cargandoFoto {
                        ProgressView()
                    }
                }

                PhotosPicker(selection: $bannerElegido, matching: .images) {
                    Label("Elegir banner", systemImage: "photo")
                }

                if banner != nil {
                    Button("Quitar banner", role: .destructive) {
                        banner = nil
                        bannerElegido = nil
                    }
                }
            }

            Section("Foto de perfil") {
                HStack {
                    Spacer()
                    ZStack {
                        FotoPerfil(fotoPersonal: fotoPersonal, icono: foto, tamano: 100)
                        if cargandoFoto {
                            ProgressView()
                        }
                    }
                    Spacer()
                }
                .padding(.vertical, 6)

                PhotosPicker(selection: $fotoElegida, matching: .images) {
                    Label("Elegir de mis fotos", systemImage: "photo.on.rectangle")
                }

                if fotoPersonal != nil {
                    Button("Quitar foto", role: .destructive) {
                        fotoPersonal = nil
                        fotoElegida = nil
                    }
                }
            }

            Section("O usa un ícono") {
                SelectorFoto(fotoSeleccionada: $foto, opciones: perfilVM.fotosDisponibles)
            }

            Section("Datos") {
                TextField("Nombre de usuario", text: $nombre)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                TextField("Correo electrónico", text: $correo)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            Section("Biografía") {
                TextEditor(text: $biografia)
                    .frame(minHeight: 100)
            }
        }
        .navigationTitle("Editar perfil")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Guardar") {
                    guardar()
                }
                .disabled(cargandoFoto)
            }
        }
        .onAppear {
            // Llenamos el formulario con los datos actuales
            nombre = perfilVM.usuario.nombreUsuario
            correo = perfilVM.usuario.correo
            biografia = perfilVM.usuario.biografia
            foto = perfilVM.usuario.fotoPerfil
            fotoPersonal = perfilVM.usuario.fotoPersonal
            banner = perfilVM.usuario.banner
        }
        .onChange(of: fotoElegida) {
            Task {
                if let datos = await cargarImagen(de: fotoElegida, ladoMaximo: 400) {
                    fotoPersonal = datos
                }
            }
        }
        .onChange(of: bannerElegido) {
            Task {
                if let datos = await cargarImagen(de: bannerElegido, ladoMaximo: 1000) {
                    banner = datos
                }
            }
        }
        .onChange(of: foto) { anterior, _ in
            // Si el usuario toca un ícono, quitamos la foto de galería para que se vea el ícono.
            // (Cuando "anterior" está vacío es la carga inicial del formulario, no un toque.)
            if !anterior.isEmpty {
                fotoPersonal = nil
            }
        }
        .alert("Revisa tus datos", isPresented: $mostrarError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(mensajeAlerta)
        }
    }

    // Lee la imagen que eligió el usuario y la hace más chica.
    // Regresa nil si no eligió nada o si no se pudo leer.
    private func cargarImagen(de item: PhotosPickerItem?, ladoMaximo: CGFloat) async -> Data? {
        guard let item else { return nil }

        cargandoFoto = true
        var resultado: Data? = nil
        if let datos = try? await item.loadTransferable(type: Data.self) {
            resultado = perfilVM.reducirFoto(datos, ladoMaximo: ladoMaximo)
        }
        cargandoFoto = false

        if resultado == nil {
            mensajeAlerta = "No se pudo cargar esa imagen. Intenta con otra."
            mostrarError = true
        }
        return resultado
    }

    private func guardar() {
        let seGuardo = perfilVM.guardarCambios(nombre: nombre, correo: correo,
                                               biografia: biografia, foto: foto,
                                               fotoPersonal: fotoPersonal, banner: banner)
        if seGuardo {
            dismiss()
        } else {
            mensajeAlerta = perfilVM.mensajeError ?? ""
            mostrarError = true
        }
    }
}

#Preview {
    NavigationStack {
        EditarPerfilView()
    }
    .environmentObject(PerfilViewModel())
    .preferredColorScheme(.dark)
}
