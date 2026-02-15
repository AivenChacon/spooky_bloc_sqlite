Spooky Bloc es un reproductor de música MP3 simple desarrollado en Flutter que utiliza la arquitectura BLoC (Business Logic Component) para gestionar su estado. La aplicación permite reproducir canciones locales almacenadas en los assets del proyecto, con funcionalidades como:

Reproducción de audio: Gestión de reproducción, pausa, detención y control de pistas mediante el bloc del reproductor
Gestión de playlist: Lista de canciones predefinidas con información de título, artista e imagen de portada
Interfaz visual: Incluye un reproductor mejorado con controles, visualización de progreso, indicadores deslizables y un menú lateral para navegación
Configuración: Panel de ajustes accesible desde la aplicación para personalizar opciones del reproductor
Responsive: Se adapta a diferentes plataformas (Android, iOS, Windows, Linux, macOS) con una interfaz consistente
Navegación: Menú lateral integrado para acceder a diferentes vistas y funcionalidades como visualización de artistas y diálogos para agregar canciones
La arquitectura BLoC separa la lógica de negocio de la interfaz, utilizando eventos para disparar cambios de estado, lo que permite una aplicación mantenible, testeable y escalable.
