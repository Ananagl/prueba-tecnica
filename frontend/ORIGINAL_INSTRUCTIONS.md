# 📰 News App Showcase

Una aplicación interactiva de noticias construida con **Flutter**, **Firebase** y los principios de **Clean Architecture**. Diseñada originalmente como una prueba técnica (Applicant Showcase App), este proyecto ha evolucionado para ofrecer una experiencia altamente moderna, fluida y orientada al usuario, superando ampliamente los requerimientos base a través de innovaciones en interfaz, geolocalización y consumo de información.

## ✨ Características y Funcionalidades Principales

Además de la integración robusta con Firebase y el manejo de estado con **BLoC/Cubit**, se implementaron las siguientes características avanzadas:

*   **📱 Soporte Multiplataforma (iOS y Android):** Base de código configurada y optimizada para compilar nativamente en simuladores y dispositivos físicos iOS y Android.
*   **🗺️ Mapa de Calor Interactivo (News Heat Map):** Visualización espacial dinámica de los eventos mundiales. El mapa renderiza los artículos agrupándolos por nivel de zoom y aplica un código de colores según su categoría para un descubrimiento geoespacial intuitivo.
*   **✨ Resumen de Noticias con IA (Gesto *Pinch*):** Con solo hacer el gesto táctil de pellizcar (*pinch*) sobre una noticia, un modelo de Inteligencia Artificial procesa el contenido y genera un resumen en tiempo real para agilizar la lectura.
*   **🚀 Onboarding Dinámico (Tarjetas Deslizables):** Un flujo inicial estilo *Tinder-swipe* que captura el interés del usuario de una forma lúdica y sin fricción, construyendo así las preferencias que alimentan el feed principal.
*   **✍️ Flujo Profesional de Periodismo (Creación de Artículos):** 
    *   **Categorización y vista previa:** Los usuarios pueden crear artículos de manera rica, asignándoles categorías específicas y usando una vista previa completa antes de publicar.
    *   **Guardado de Borradores:** Prevención de pérdida de progreso guardando borradores locales en cualquier momento.
    *   **Inyección directa:** Los artículos terminados se inyectan en tiempo real en el Feed y en el Mapa (si contienen ubicaciones).
*   **🔖 Guardado y Filtrado (Bookmarks):** Sistema robusto para filtrar las noticias mostradas en pantalla según la categoría deseada, junto con un sistema de marcado para guardar artículos y leerlos después.
*   **⚙️ Preferencias Ajustables:** Los usuarios mantienen control absoluto sobre su contenido con la capacidad de cambiar sus categorías favoritas en cualquier instante desde su perfil.
*   **🌗 Modo Claro y Oscuro:** Soporte nativo para *Dark Mode* y *Light Mode*, mejorando la accesibilidad visual bajo cualquier condición de iluminación.

## 🛠 Arquitectura y Tecnologías

*   **Framework:** [Flutter](https://docs.flutter.dev/)
*   **Patrón Arquitectónico:** Clean Architecture (Domain, Data, y Presentation Layers).
*   **Gestión de Estado:** [Flutter BLoC](https://bloclibrary.dev/) (Cubits).
*   **Backend & Base de Datos:** Firebase (Firestore, Cloud Storage).
*   **Mapas interactivos y Geolocalización local.**

## 🚀 Cómo Empezar

Para correr el proyecto en tu máquina local:

1.  Asegúrate de ejecutar en la raíz: `flutter pub get`.
2.  Si realizas cambios en dependencias o necesitas reconstruir inyectores de dependencia, corre: `flutter pub run build_runner build --delete-conflicting-outputs`.
3.  Corre el proyecto hacia tu emulador favorito (iOS o Android) con `flutter run`.

---
*Para ver las instrucciones originales de la prueba técnica, consulta [ORIGINAL_INSTRUCTIONS.md](./ORIGINAL_INSTRUCTIONS.md).*

**NOTA:** 
