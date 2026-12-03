# 🎯 Valorant Explorer (Flutter)

Aplicación móvil y web desarrollada en **Flutter** que consulta la API pública de **Valorant** en español para explorar **Agentes**, **Mapas**, **Skins de armas** y guardar tus elementos **Favoritos** en el dispositivo.

---

## ✨ ¿Qué puedes hacer en la app?

- **Explorar por categorías:** Cambia fácilmente entre *Agentes*, *Mapas*, *Skins* y *Favoritos* desde la barra superior.
- **Buscar y filtrar:** Escribe un nombre o rol en el buscador y usa los botones rápidos (chips) para filtrar por rol de agente, sector de mapa, tipo de arma o categoría de favorito.
- **Carga progresiva:** La lista muestra los elementos poco a poco conforme bajas (en bloques de 6) para que la app se mantenga rápida y fluida.
- **Deslizar para actualizar:** Puedes arrastrar hacia abajo en la lista (o usar el botón de recarga arriba) para volver a pedir los datos.
- **Ver detalles completos:** Al tocar cualquier tarjeta se abre su pantalla de detalle:
  - **Agentes:** Retrato completo, biografía, rol y sus habilidades con íconos y descripciones.
  - **Mapas:** Imagen principal, coordenadas, descripción y el minimapa táctico.
  - **Skins:** Vista ampliada, cantidad de variantes/niveles y galería de cromas.
- **Guardar favoritos:** Toca la estrella (★) en cualquier tarjeta o en la pantalla de detalle para guardarlo en el teléfono o navegador, incluso si cierras la app.
- **Mensajes claros:** Muestra pantallas de carga, avisos cuando no hay resultados y opción de reintentar si se pierde la conexión a internet.

---

## 📁 Estructura del proyecto

Todo el código principal vive dentro de la carpeta `lib/`, organizado por responsabilidades para que sea fácil de entender y mantener:

```text
lib/
├── main.dart                          # Punto de entrada de la app y tema principal
├── theme/
│   └── valorant_theme.dart            # Colores oscuros y estilos visuales de Valorant
├── models/
│   └── valorant_models.dart           # Clases que representan Agentes, Mapas, Skins y Favoritos
├── services/
│   ├── valorant_service.dart          # Se conecta a la API de Valorant (en español) usando http
│   └── favorites_service.dart         # Guarda y lee los favoritos en el dispositivo
├── widgets/
│   ├── valorant_card.dart             # Diseño reutilizable de las tarjetas del listado
│   └── state_views.dart               # Vistas de carga, error de conexión, sin resultados e imágenes
└── screens/
    ├── valorant_list_screen.dart      # Pantalla principal con pestañas, buscador, filtros y lista
    └── valorant_detail_screen.dart    # Pantalla de detalle de cada elemento
```

---

## ⚙️ ¿Cómo funciona con Flutter?

1. **Interfaz con Widgets:** Toda la app está armada con widgets de **Material Design 3** (`Scaffold`, `AppBar`, `ListView.builder`, `ChoiceChip`, `RefreshIndicator`, `SnackBar`, etc.).
2. **Manejo de estado sencillo:** Las pantallas usan `StatefulWidget` y `setState()` para actualizar lo que se ve en pantalla cuando cambias de pestaña, buscas algo, haces scroll o marcas un favorito.
3. **Consumo de la API:** El archivo `valorant_service.dart` utiliza el paquete **`http`** para hacer peticiones a `https://valorant-api.com/v1` con el parámetro `language=es-MX` y convierte el JSON recibido en objetos de Dart (`Agent`, `ValorantMap`, `WeaponSkin`).
4. **Favoritos guardados localmente:** `favorites_service.dart` usa **`shared_preferences`** para guardar tus favoritos en el almacenamiento del dispositivo (Android o Web) sin necesidad de crear una cuenta ni usar base de datos externa.
5. **Navegación:** Al tocar una tarjeta, `Navigator.push` abre `ValorantDetailScreen` pasando la categoría y el identificador del elemento, y al volver atrás conserva el estado del catálogo.

---

## 🚀 Cómo ejecutar la aplicación

Asegúrate de tener instalado **Flutter SDK** y sigue estos pasos desde la carpeta del proyecto:

1. **Instalar dependencias:**
   ```bash
   flutter pub get
   ```

2. **Ejecutar en navegador (Chrome):**
   ```bash
   flutter run -d chrome
   ```

3. **Ejecutar en celular o emulador Android:**
   ```bash
   flutter run
   ```

4. **Verificar código y pruebas (opcional):**
   ```bash
   flutter analyze
   flutter test
   ```

   
## CAPTURA DEL FUNCIONMIENTO
<img width="300" height="700" alt="WhatsApp Image 2026-12-03 at 3 58 16 PM (4)" src="https://github.com/user-attachments/assets/4b19e414-ec1b-4b15-b345-1caa3ba8e168" />
<img width="300" height="700" alt="WhatsApp Image 2026-12-03 at 3 58 16 PM (3)" src="https://github.com/user-attachments/assets/49b91a15-4fcf-482c-b4e4-8ca5e2a2db97" />
<img width="300" height="700" alt="WhatsApp Image 2026-12-03 at 3 58 16 PM (2)" src="https://github.com/user-attachments/assets/dcbda6f2-e924-48c2-b3e9-b563a0571667" />
<img width="300" height="700" alt="WhatsApp Image 2026-12-03 at 3 58 16 PM (1)" src="https://github.com/user-attachments/assets/42ff91ef-7c58-4099-8a22-0ba61c6cfea1" />
<img width="300" height="700" alt="WhatsApp Image 2026-12-03 at 3 58 16 PM" src="https://github.com/user-attachments/assets/272ef2cb-3488-4e03-b75f-d47ba2435ce7" />






