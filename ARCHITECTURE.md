# Diagrama de Arquitectura - API Store

## Arquitectura General

```
┌─────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER                   │
├─────────────────────────────────────────────────────────────┤
│  Views/Screens          │  Widgets (Reusable)              │
│  ├── ApiListView        │  ├── ProductCard                 │
│  ├── SavedItemsView     │  ├── SavedItemCard               │
│  ├── CreateSavedView    │  ├── CustomSearchBar             │
│  ├── DetailViews        │  ├── LoadingWidget               │
│  └── SplashScreen       │  └── CustomErrorWidget           │
└─────────────────────────────────────────────────────────────┘
                                   │
                                   ▼
┌─────────────────────────────────────────────────────────────┐
│                      BUSINESS LOGIC LAYER                   │
├─────────────────────────────────────────────────────────────┤
│              BLoC/Cubit (State Management)                  │
│  ┌─────────────────────┐    ┌─────────────────────────────┐ │
│  │     ApiCubit        │    │    PreferenceCubit         │ │
│  │                     │    │                             │ │
│  │ ├── fetchProducts   │    │ ├── loadItems               │ │
│  │ ├── searchProducts  │    │ ├── saveItem                │ │
│  │ ├── filterCategory  │    │ ├── updateItem              │ │
│  │ └── getProductDetail│    │ ├── deleteItem              │ │
│  │                     │    │ └── searchItems             │ │
│  └─────────────────────┘    └─────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                                   │
                                   ▼
┌─────────────────────────────────────────────────────────────┐
│                       DATA LAYER                            │
├─────────────────────────────────────────────────────────────┤
│     Services            │         Models                    │
│  ┌─────────────────┐    │    ┌─────────────────────────────┐ │
│  │   ApiService    │    │    │         Product             │ │
│  │                 │    │    │  ├── id: int                │ │
│  │ ├── getProducts │    │    │  ├── title: String          │ │
│  │ ├── getProduct  │    │    │  ├── price: double          │ │
│  │ ├── getCatego-  │    │    │  ├── description: String    │ │
│  │ │   ries        │    │    │  ├── category: String       │ │
│  │ └── getProducts-│    │    │  ├── image: String          │ │
│  │     ByCategory  │    │    │  └── rating: Rating         │ │
│  └─────────────────┘    │    └─────────────────────────────┘ │
│                         │                                   │
│  ┌─────────────────┐    │    ┌─────────────────────────────┐ │
│  │ DatabaseService │    │    │        SavedItem            │ │
│  │                 │    │    │  ├── id: String             │ │
│  │ ├── saveItem    │    │    │  ├── customName: String     │ │
│  │ ├── getAllItems │    │    │  ├── productId: int         │ │
│  │ ├── getItem     │    │    │  ├── productTitle: String   │ │
│  │ ├── updateItem  │    │    │  ├── productPrice: double   │ │
│  │ ├── deleteItem  │    │    │  ├── productImage: String   │ │
│  │ └── searchItems │    │    │  ├── productDescription     │ │
│  └─────────────────┘    │    │  ├── productCategory        │ │
│                         │    │  └── createdAt: DateTime    │ │
│                         │    └─────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                                   │
                                   ▼
┌─────────────────────────────────────────────────────────────┐
│                     EXTERNAL LAYER                          │
├─────────────────────────────────────────────────────────────┤
│    External APIs        │      Local Storage                │
│  ┌─────────────────┐    │    ┌─────────────────────────────┐ │
│  │  FakeStore API  │    │    │         Hive DB             │ │
│  │                 │    │    │                             │ │
│  │ GET /products   │    │    │  ┌─────────────────────────┐ │ │
│  │ GET /products/  │    │    │  │     saved_items.hive    │ │ │
│  │     {id}        │    │    │  │                         │ │ │
│  │ GET /products/  │    │    │  │ Box<SavedItem>          │ │ │
│  │     categories  │    │    │  │                         │ │ │
│  │ GET /products/  │    │    │  └─────────────────────────┘ │ │
│  │     category/   │    │    │                             │ │
│  │     {category}  │    │    │                             │ │
│  └─────────────────┘    │    └─────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

## Flujo de Datos

### 1. Carga de Productos desde API
```
ApiListView → ApiCubit.fetchProducts() → ApiService.getProducts() 
    → FakeStore API → Product Models → ApiCubit States → UI Update
```

### 2. Guardado de Elementos Locales
```
User Action → PreferenceCubit.saveItem() → DatabaseService.saveItem() 
    → Hive Database → SavedItem Model → PreferenceCubit States → UI Update
```

### 3. Búsqueda en Tiempo Real
```
User Input → Cubit.searchProducts/searchItems() → Filter Logic 
    → Updated State → UI Re-render with Filtered Results
```

## Patrones de Diseño Implementados

1. **BLoC Pattern** - Gestión de estado reactiva
2. **Repository Pattern** - Abstracción de datos
3. **Observer Pattern** - Estado reactivo con BlocBuilder
4. **Factory Pattern** - Constructores de modelos
5. **Singleton Pattern** - Servicios únicos

## Gestión de Estados

### ApiCubit States
- `ApiInitial` - Estado inicial
- `ApiLoading` - Cargando datos
- `ApiSuccess` - Datos cargados exitosamente
- `ApiError` - Error en la carga
- `ApiSearchLoading` - Buscando
- `ApiSearchSuccess` - Búsqueda exitosa

### PreferenceCubit States
- `PreferenceInitial` - Estado inicial
- `PreferenceLoading` - Operación en progreso
- `PreferenceSuccess` - Operación exitosa
- `PreferenceError` - Error en operación
- `PreferenceSaveSuccess` - Guardado exitoso
- `PreferenceDeleteSuccess` - Eliminación exitosa

## Navegación

```
Navigation Flow:
    ┌─ SplashScreen (/)
    │
    ├─ ApiListView (/api-list) ──┬─ ProductDetailView (/product/:id)
    │                            │
    │                            └─ CreateSavedItemView (/prefs/new)
    │
    └─ SavedItemsView (/prefs) ───── SavedItemDetailView (/prefs/:id)
```

## Decisiones Arquitectónicas

### ¿Por qué BLoC/Cubit?
- **Separación clara** entre UI y lógica de negocio
- **Testabilidad** mejorada
- **Estado predecible** y debuggeable
- **Escalabilidad** para aplicaciones complejas

### ¿Por qué Hive?
- **Performance** superior a SQLite para casos simples
- **Facilidad de uso** sin esquemas complejos
- **Soporte nativo** para objetos Dart
- **Tamaño pequeño** de la base de datos

### ¿Por qué go_router?
- **Navegación declarativa** más mantenible
- **Type safety** en rutas
- **Soporte completo** para deep linking
- **Integración perfecta** con Flutter 3.x

Esta arquitectura garantiza:
- ✅ **Mantenibilidad** del código
- ✅ **Escalabilidad** futura
- ✅ **Testabilidad** completa
- ✅ **Separación de responsabilidades**
- ✅ **Reutilización** de componentes