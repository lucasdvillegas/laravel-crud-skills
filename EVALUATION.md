# Evaluación del generador original

Este documento resume la revisión del paquete `laravel-crud-generator` y las razones por las que el skill reemplaza la generación por script.

## Alcance

- Código del paquete: `src/`, stubs Vue, comandos y documentación.
- Proyecto Laravel 13 real usado como referencia: `real-estate-services` (Inertia 3, Wayfinder, shadcn-vue).
- Verificación de nombres y rutas con Laravel 13 (`Str`, `Router`).
- Verificación de plantillas con `php -l`, `@vue/compiler-sfc` y TypeScript.

## Arquitectura del paquete

```text
CrudServiceProvider
  └── registra CrudCommand y CrudComponentsCommand

CrudCommand
  ├── parsea "campo:tipo"
  ├── ejecuta ModelGenerator
  ├── RequestGenerator
  ├── MigrationGenerator
  ├── ControllerGenerator
  ├── FactoryGenerator
  ├── SeederGenerator
  ├── RouteGenerator
  └── VueGenerator

BaseGenerator
  └── put(): crea directorios y escribe archivos sin comprobar existencia

VueGenerator
  ├── renderiza stubs de páginas
  ├── renderiza stubs de componentes
  └── renderiza el tipo TypeScript
```

La estructura es razonable para un generador simple: un comando orquesta generadores independientes y los stubs viven separados. El problema no es la arquitectura, sino las convenciones que codifica y la falta de verificación.

## Hallazgos críticos

| # | Hallazgo | Archivo | Impacto |
| --- | --- | --- | --- |
| 1 | PSR-4 roto por casing: namespace `Commands`/`Generators` contra carpetas `src/commands`/`src/generators`. | `src/commands/`, `src/generators/` | En Linux y filesystems case-sensitive el autoload no encuentra las clases; los comandos pueden no registrarse silenciosamente. |
| 2 | Tabla con `strtolower($model).'s'`. | `MigrationGenerator.php` | `Category` → `categorys`, `PropertyType` → `propertytypes`, `BlogPost` → `blogposts`. Rompe modelo, migración y consultas. |
| 3 | Ruta resource con `strtolower(Str::plural($model))`. | `RouteGenerator.php` | Nombres y parámetros inconsistentes con el controlador; `Category` → `categorys.index`. |
| 4 | Nombres de ruta del controlador con `$variable.'s'`. | `ControllerGenerator.php` | `Category` → `categorys.index`; `BlogPost` → `blogPosts.index`, que no coincide con la ruta generada. |
| 5 | Route model binding incorrecto en modelos multi-palabra. | `ControllerGenerator.php` + `RouteGenerator.php` | `BlogPost` genera `{blogpost}` pero el método espera `$blogPost`; el binding no resuelve. |
| 6 | Carpetas `Pages` y `Components` en mayúscula. | `VueGenerator.php` | El starter kit Laravel 13 usa `pages` y `components`; en Linux y filesystems case-sensitive las páginas no resuelven. |
| 7 | Import de Wayfinder con `strtolower`. | `VueGenerator.php` | `@/routes/propertytypes` no coincide con `@/routes/propertyTypes`; funciona en Windows/macOS, falla en Linux. |
| 8 | Búsqueda y paginación decorativas. | `ControllerGenerator.php` + stubs | El index no aplica `search` ni `per_page`, y no pasa `filters`; la UI los envía y espera. |
| 9 | `Route::resource` incluye `show` sin método/página. | `RouteGenerator.php` + `ControllerGenerator.php` | `/{resource}/{id}` produce error de método inexistente. |
| 10 | Formularios con claves camelCase para campos compuestos. | `VueGenerator.php` | `property_type_id` se envía como `propertyTypeId`; el backend valida `property_type_id` y falla. |
| 11 | Tabla Index con claves camelCase. | `VueGenerator.php` | `item.propertyTypeId` es `undefined` para `property_type_id`. |
| 12 | `RequestGenerator` no maneja `date`/`datetime`, `unique`, `nullable`. | `RequestGenerator.php` | Fechas validadas como string; unique ausente; campos opcionales obligatorios. |
| 13 | Sobreescritura silenciosa. | `BaseGenerator::put()` | Re-ejecutar el comando pisa personalizaciones sin avisar. |
| 14 | Rutas agregadas al final de `web.php`. | `RouteGenerator.php` | Pueden quedar fuera del grupo `auth`/`verified` o después de un `require`. |
| 15 | Sin soporte de relaciones/FKs. | Generadores | No se pueden generar selects ni `belongsTo`; el usuario debe hacerlo a mano. |

## Hallazgos secundarios

- `composer.json` solo requiere `illuminate/support`; no declara Inertia, aunque los controladores la usan.
- `CrudCommand::parseFields()` no valida el formato `campo:tipo`; un campo sin `:` genera notices y un tipo desconocido produce una migración inválida.
- `fields*` es obligatorio; no se puede generar un modelo sin campos.
- El phpDoc del request declara `array<int, {tipo}>` para reglas que en realidad son `array<int, string>`.
- `VueGenerator` genera muchas variables que no se usan (`$fieldList`, `$label`, `$type`).
- `VueGenerator` usa `type="text"` para `datetime` en lugar de `datetime-local`.
- `VueGenerator` no castea decimales; el JSON puede devolver strings y el tipo TS declara `string`.
- `FactoryGenerator` usa `fake()->word()` para todos los strings; emails, slugs y nombres quedan pobres.
- El mensaje de `crud:components` dice `resources/js/components` pero escribe `resources/js/Components`.
- El README menciona `@lucide/vue3`, pero los stubs usan `@lucide/vue`.
- No hay tests ni verificación de que el código generado compile.
- No hay manejo de colisiones de migraciones por timestamp.

## Lo que sí funciona

- La separación por generadores es clara y fácil de extender.
- Los stubs Vue son un buen punto de partida visual.
- El comando `crud:components` resuelve componentes compartidos sin exigir un modelo.
- Para modelos de una sola palabra y campos de una sola palabra (`Product`, `name`, `price`), la salida básica funciona en Windows.
- Las instrucciones post-generación (migrate, seed, Wayfinder, sidebar) son correctas en concepto.

## Por qué un skill en lugar de un script

Un generador por script debe codificar todas las decisiones antes de conocer el proyecto. El skill puede:

1. Detectar el casing real, el alias `@`, el layout, el sidebar y el estilo de rutas.
2. Adaptar nombres y paths en lugar de asumir `resources/js/Pages`.
3. Verificar colisiones antes de escribir.
4. Implementar búsqueda, paginación y relaciones según el proyecto.
5. Verificar rutas, tipos y build después de generar.
6. Explicar decisiones y pasos pendientes.

El costo es que el agente debe leer más contexto. El beneficio es un CRUD que funciona al primer intento y no rompe el proyecto.

## Qué corrige el skill

- Nombres con `Str::snake(Str::pluralStudly())` y `Str::camel(Str::pluralStudly())`.
- Detección de `pages`/`Pages` y `components`/`Components`.
- Imports de Wayfinder con casing exacto.
- Búsqueda, `per_page` y `filters` funcionales.
- `Route::resource(...)->except(['show'])` por defecto.
- Formularios y tipos con claves `snake_case`.
- Validaciones de fecha, unique, nullable y FKs.
- `casts()` para boolean/decimal/date/datetime.
- Relaciones `belongsTo` con `constrained()` y eager loading.
- Protección contra sobreescritura.
- Rutas dentro del grupo/middleware correcto.
- Verificación con Pint, PHPStan, `vue-tsc` y build.

## Verificación realizada

- `php -l` sobre todas las plantillas PHP: sin errores.
- `@vue/compiler-sfc` sobre todas las plantillas Vue: sin errores de parseo/compilación.
- TypeScript `transpileModule` sobre la plantilla de tipos: sin errores.
- Nombres verificados con `Illuminate\Support\Str` de Laravel 13.
- Rutas y parámetros verificados con `Illuminate\Routing\Router`:
  - `propertyTypes` → `{propertyType}`
  - `categories` → `{category}`
  - `blogPosts` → `{blogPost}`
  - `people` → `{person}`
  - `property-types` → `{property_type}` (kebab-case)
- Instalador de PowerShell probado contra un proyecto simulado.

## Conclusión

El paquete es un buen prototipo para Windows y modelos simples, pero no es seguro para un proyecto Laravel 13 multiplataforma ni para modelos/campos multi-palabra. El skill conserva la estructura de salida y corrige los problemas críticos sin depender del script.
