# 02 — Nombres, rutas y casing

Este es el punto donde más se rompen los CRUDs generados. Usá siempre las fórmulas de Laravel `Str`, no concatenaciones manuales.

## Fórmulas

Para un modelo `PropertyType`:

```php
use Illuminate\Support\Str;

$model       = 'PropertyType';                                  // Studly singular
$table       = Str::snake(Str::pluralStudly($model));           // property_types
$routeKey    = Str::camel(Str::pluralStudly($model));           // propertyTypes
$routeParam  = Str::camel(Str::singular($routeKey));            // propertyType (verificá route:list si usás kebab)
$variable    = Str::camel($model);                              // propertyType (el binding acepta snake fallback)
$typeFile    = Str::camel($model);                              // propertyType
$pageDir     = $model;                                          // PropertyType
```

No uses:

```php
strtolower($model).'s'          // propertytypes  ❌
Str::plural($model)             // PropertyTypes  ❌ para rutas
Str::lower(Str::plural($model)) // propertytypes  ❌
```

## Ejemplos

| Modelo | Tabla | Ruta resource | Parámetro | Página | Tipo |
| --- | --- | --- | --- | --- | --- |
| `Product` | `products` | `products` | `product` | `Product` | `product.ts` |
| `Category` | `categories` | `categories` | `category` | `Category` | `category.ts` |
| `PropertyType` | `property_types` | `propertyTypes` | `propertyType` | `PropertyType` | `propertyType.ts` |
| `BlogPost` | `blog_posts` | `blogPosts` | `blogPost` | `BlogPost` | `blogPost.ts` |
| `Person` | `people` | `people` | `person` | `Person` | `person.ts` |

## Rutas

### Estilo por defecto: camelCase

En el Laravel 13 Vue Starter Kit es común:

```php
Route::resource('propertyTypes', PropertyTypeController::class)->except(['show']);
```

Esto produce:

```text
GET      /propertyTypes              propertyTypes.index
GET      /propertyTypes/create       propertyTypes.create
POST     /propertyTypes              propertyTypes.store
GET      /propertyTypes/{propertyType}/edit   propertyTypes.edit
PUT/PATCH /propertyTypes/{propertyType}       propertyTypes.update
DELETE   /propertyTypes/{propertyType}        propertyTypes.destroy
```

Fijate que el parámetro es `{propertyType}`, no `{property_type}`. El método del controlador debe llamarse igual:

```php
public function edit(PropertyType $propertyType): Response
```

### Si el proyecto usa kebab-case

Si las rutas existentes son `property-types`, usá ese estilo:

```php
Route::resource('property-types', PropertyTypeController::class)->except(['show']);
```

Y verificá con `php artisan route:list --name=property-types`:

- Nombre: `property-types.index`.
- Parámetro: `property_type`.
- El método del controlador puede seguir usando `$propertyType`: Laravel resuelve el binding por `Str::snake`.
- El `Request` debe usar el parámetro real: `$this->route('property_type')`.
- El import de Wayfinder es `@/routes/property-types`.

No mezcles estilos dentro del mismo archivo.

### Prefijo de nombre

Si el grupo existente usa `->name('admin.')`, la ruta queda `admin.propertyTypes.index`. Los redirects del controlador deben usar el nombre completo:

```php
return redirect()->route('admin.propertyTypes.index');
```

Wayfinder genera `resources/js/routes/admin/propertyTypes/index.ts`; el import es `@/routes/admin/propertyTypes`.

## Casing de archivos y carpetas

| Elemento | Casing | Ejemplo |
| --- | --- | --- |
| Modelo | Studly | `PropertyType.php` |
| Controlador | Studly + `Controller` | `PropertyTypeController.php` |
| Request | Studly + `Request` | `PropertyTypeRequest.php` |
| Factory | Studly + `Factory` | `PropertyTypeFactory.php` |
| Seeder | Studly + `Seeder` | `PropertyTypeSeeder.php` |
| Migración | snake | `..._create_property_types_table.php` |
| Página | Studly | `pages/PropertyType/Index.vue` |
| Tipo | camel | `types/propertyType.ts` |
| Componente compartido | Studly | `components/TableComponentes/DataTablePagination.vue` |
| Componente de eliminación | Studly | `components/TableComponentes/ButtonDeleteAction.vue` |
| FormModal (<4 campos) | `{Model}FormModal` | `components/PropertyType/PropertyTypeFormModal.vue` |

## Wayfinder

Wayfinder genera un módulo por **nombre de ruta**, no por URL. Para `propertyTypes.index` genera:

```text
resources/js/routes/propertyTypes/index.ts
```

El import correcto es:

```ts
import propertyTypeRoutes from '@/routes/propertyTypes';
```

Con default export podés usar:

```ts
propertyTypeRoutes.index()
propertyTypeRoutes.index.url()
propertyTypeRoutes.create()
propertyTypeRoutes.store.url()
propertyTypeRoutes.edit(id)
propertyTypeRoutes.update.url(id)
propertyTypeRoutes.destroy(id)
```

Errores frecuentes:

```ts
import propertyTypeRoutes from '@/routes/propertytypes'; // ❌ casing
import { index } from '@/routes/propertyTypes';     // ✅ named import
import propertyTypeRoutes from '@/routes/property-types'; // ✅ solo si la ruta se llama property-types
```

Si el import no resuelve:

1. Ejecutá `php artisan wayfinder:generate --no-interaction` (con `--with-form` si el proyecto usa `.form()`).
2. Listá `resources/js/routes/`.
3. Usá el nombre exacto de la carpeta generada.
4. Verificá que el archivo exporte `default`.

Si el nombre de ruta tiene prefijo (`admin.propertyTypes.index`), Wayfinder genera `resources/js/routes/admin/propertyTypes/index.ts`. En ese caso el import es `@/routes/admin/propertyTypes`, no `@/routes/propertyTypes`.

## Inertia render

El primer argumento de `Inertia::render()` es una ruta relativa al directorio de páginas, sin extensión:

En **modo página (4 o más campos)**:

```php
Inertia::render('PropertyType/Index');
Inertia::render('PropertyType/Create');
Inertia::render('PropertyType/Update');
```

En **modo modal (menos de 4 campos)** solo se renderiza el listado; el alta y la edición viven en un `Dialog` dentro de `Index.vue`:

```php
Inertia::render('PropertyType/Index');
```

El componente modal se ubica en `{componentsRoot}/{Model}/{Model}FormModal.vue` (`resources/js/components/PropertyType/PropertyTypeFormModal.vue`).

Los componentes de tabla compartidos viven por defecto en `{componentsRoot}/TableComponentes/`:

```text
resources/js/components/TableComponentes/DataTablePagination.vue
resources/js/components/TableComponentes/ButtonDeleteAction.vue
```

Si el proyecto ya los tiene en otra carpeta, usá la ruta existente; si no existen, creá esa carpeta.

Si el directorio real es `resources/js/pages`, la página debe estar en `resources/js/pages/PropertyType/Index.vue`. No crees `resources/js/Pages` en paralelo.

## Sidebar

El import del sidebar debe usar el mismo route key:

```ts
import propertyTypeRoutes from '@/routes/propertyTypes';

const mainNavItems: NavItem[] = [
    // ...
    {
        title: 'Tipos de propiedad',
        href: propertyTypeRoutes.index(),
        icon: Tag,
    },
];
```

El icono debe existir en el paquete de iconos del proyecto. Si no estás seguro, usá uno que ya esté importado en el sidebar o `LayoutGrid`.

## Criterio de cierre

- La tabla, la ruta y el parámetro salen de las fórmulas, no de strings manuales.
- `php artisan route:list --name={routeKey}` coincide con los métodos del controlador.
- El import de Wayfinder coincide exactamente con la carpeta generada.
- No existe una carpeta duplicada por casing.
