# 📱 Assets - Capturas de Pantalla

Esta carpeta contiene las capturas de pantalla de la aplicación **API Store** que se muestran en el README principal.

## 🖼️ Imágenes Requeridas

### 1.png - Lista de Productos (Pantalla Principal)
**Descripción**: Pantalla principal mostrando la lista de productos de la API
**Contenido a capturar**:
- AppBar con título "Productos" y botón de favoritos
- Barra de búsqueda en la parte superior
- Lista de productos con cards animadas
- Información del producto: imagen, título, categoría, precio, rating
- FloatingActionButton pulsante
- Tema con colores modernos (púrpura #6C5CE7, coral #FF6B6B, turquesa #4ECDC4)

### 2.png - Detalles del Producto
**Descripción**: Vista detallada de un producto específico
**Contenido a capturar**:
- AppBar con botón de regreso
- Imagen principal del producto (Hero animation)
- Información completa: título, categoría, descripción, precio, rating
- Botones de acción
- Cards con sombras y diseño moderno

### 3.png - Agregar Nuevo Elemento
**Descripción**: Formulario para crear un nuevo elemento guardado
**Contenido a capturar**:
- AppBar con título "Agregar Nuevo"
- Formulario con campos de entrada modernos
- Campo de nombre (requerido)
- Campo de descripción (opcional)
- Botones "Guardar" y "Cancelar"
- Diseño centrado y espaciado

### 4.png - Elementos Guardados/Favoritos
**Descripción**: Lista de elementos guardados por el usuario
**Contenido a capturar**:
- AppBar con título "Elementos Guardados"
- Lista de elementos favoritos con información personalizada
- Botones de acción (editar, eliminar)
- Estado vacío si no hay elementos
- FloatingActionButton para agregar

## 📋 Especificaciones Técnicas

### Formato y Resolución
- **Formato**: PNG
- **Resolución**: 1080x1920 (formato móvil vertical)
- **Proporción**: 9:16
- **Calidad**: Alta resolución para visualización clara

### Directrices de Captura
1. **Dispositivo**: Usar emulador o dispositivo con resolución estándar
2. **Contenido**: Mostrar datos reales, no placeholder text
3. **Estado**: Capturar en estados exitosos (con datos cargados)
4. **UI**: Asegurar que todos los elementos UI sean visibles
5. **Tema**: Usar el tema claro con los colores modernos implementados

## 🔄 Cómo Reemplazar las Imágenes

### Método 1: Captura de Pantalla en Emulador
1. Ejecutar la aplicación: `flutter run`
2. Navegar a cada pantalla
3. Usar las herramientas del emulador para capturar pantalla
4. Guardar como 1.png, 2.png, 3.png, 4.png

### Método 2: Captura en Dispositivo Físico
1. Ejecutar en dispositivo: `flutter run`
2. Usar combinación de botones del dispositivo para capturar
3. Transferir imágenes a la carpeta assets/
4. Renombrar apropiadamente

### Método 3: Herramientas de Desarrollo
```bash
# Usando flutter screenshot (si está disponible)
flutter screenshot --out=assets/1.png
```

## 📝 Notas Importantes

- Las imágenes actuales son archivos de texto descriptivos (.txt)
- Deben reemplazarse con capturas PNG reales
- El README principal hace referencia a estas imágenes
- Mantener los nombres exactos: 1.png, 2.png, 3.png, 4.png
- Verificar que las imágenes se muestren correctamente en GitHub

## ✅ Checklist de Validación

- [ ] Todas las 4 imágenes están en formato PNG
- [ ] Las imágenes tienen buena resolución y claridad
- [ ] Se muestran las funcionalidades principales
- [ ] Los colores del tema son visibles
- [ ] No hay información sensible en las capturas
- [ ] Las imágenes se cargan correctamente en el README
- [ ] El tamaño de archivo es apropiado para web

## 🎯 Resultado Esperado

Al completar este proceso, el README de la aplicación mostrará:
- Galería visual atractiva de la aplicación
- Demostración clara de las funcionalidades
- Presentación profesional del proyecto
- Mayor engagement de visitantes del repositorio

---

**Nota**: Estos archivos .txt son temporales y deben reemplazarse con las capturas de pantalla reales de la aplicación ejecutándose.