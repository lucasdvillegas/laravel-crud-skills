---
name: laravel-crud
description: "Úsala para crear, extender o revisar CRUDs completos en proyectos monolíticos Laravel 13 + Inertia 3 + Vue 3 (starter kit): modelo, migración, Form Request, controlador resource, factory, seeder, rutas, tipos TypeScript y páginas Index/Create/Update con shadcn-vue, vee-validate, yup, Wayfinder y vue-sonner. Actívala cuando pidan un CRUD, scaffold, ABM, alta/baja/modificación, o una pantalla de administración para una entidad."
license: MIT
metadata:
  version: 1.0.0
---

# Laravel CRUD Monolith

Este skill reemplaza al generador `lucasdvillegas/laravel-crud-generator`. **No ejecutes `php artisan crud` ni `php artisan crud:components`**: el agente escribe los archivos directamente, respetando las convenciones reales del proyecto.

El objetivo es producir un CRUD completo, idiomático y verificable para un monolito Laravel 13 + Inertia 3 + Vue 3. El scaffold debe funcionar al primer intento, sin rutas rotas, sin desajustes de casing y sin pisar código existente.

---

## Principios

1. **Primero descubrir, después escribir.** Ningún proyecto es idéntico a otro: cambian las carpetas (`pages` vs `Pages`), el alias `@`, el layout, el sidebar, la ubicación de las rutas y el manejo de notificaciones.
2. **Adaptarse a lo existente.** Si el proyecto ya tiene un CRUD, ese CRUD es la convención. Copiá su estructura, nombres, imports y estilo.
3. **Scaffold, no magia.** Generá la base CRUD. La lógica de negocio específica se agrega después, en el lugar que el proyecto ya use (acción, servicio, controlador, etc.).
4. **Nunca romper silenciosamente.** Si un archivo existe, no lo sobreescribas sin avisar. Si una decisión es ambigua, preguntá antes de escribir.
5. **Verificar antes de entregar.** Un CRUD no está terminado hasta que rutas, tipos, migración y build pasan.

---

## Cuándo usar

- Crear un CRUD/ABM nuevo para una entidad del dominio.
- Agregar una pantalla de administración con listado, búsqueda, paginación, alta y edición.
- Extender un CRUD existente con campos, filtros o relaciones.
- Revisar un CRUD generado que tiene problemas de rutas, casing, validación o tipos.

## Cuándo no usar

- Proyectos que no son Laravel + Inertia + Vue.
- Pantallas que no son CRUD (dashboards, reportes, wizards complejos).
- Migraciones de datos históricos o refactors masivos sin una entidad concreta.
- Si el usuario pidió explícitamente usar el paquete PHP `laravel-crud-generator`.

---

## Requisitos del proyecto

Verificá en Fase 0. El escenario ideal es el Laravel Vue Starter Kit 13:

- PHP 8.3+ y Laravel 13.
- Inertia 3 + Vue 3 + Vite.
- Wayfinder (`@laravel/vite-plugin-wayfinder` o `php artisan wayfinder:generate`).
- shadcn-vue (`components.json` y `resources/js/components/ui`).
- `vee-validate`, `yup`, `vue-sonner` y `@lucide/vue` o el paquete de iconos que use el proyecto.

Si falta una dependencia de frontend, **no la instales sin aprobación**. Ofrecé el comando y, mientras tanto, usá el fallback indicado en `references/05-frontend.md`.

---

## Flujo obligatorio

### Fase 0 — Descubrimiento (solo lectura)

No escribas nada todavía. Leé y registrá:

- `composer.json` y `package.json`: versiones y dependencias.
- `resources/js/app.ts` (o equivalente): layout y resolución de páginas.
- Estructura real de `resources/js`: `pages`/`Pages`, `components`/`Components`, `types`, `layouts`.
- `tsconfig.json`: alias `@`.
- `routes/web.php`: middleware, prefijos, grupos y estilo de nombres de rutas.
- Un CRUD existente completo (controlador, request, modelo, migración, factory, seeder, páginas, tipo y sidebar).
- `resources/js/components/AppSidebar.vue` o el componente de navegación real.
- `resources/js/lib/flashToast.ts` (o el manejador global de notificaciones), si existe.
- `components.json` y `resources/js/components/ui`: componentes shadcn disponibles.
- `vite.config.*`: si Wayfinder se genera por plugin o por comando.
- Opciones de paginación del componente `DataTablePagination` (10/15/20 u otras).

Salida de la fase: un **Project Profile** breve con rutas, casing, alias, estilo de rutas, manejo de notificaciones y componentes disponibles. Ver `references/01-discovery.md`.

**Criterio de cierre:** podés nombrar sin dudar todas las rutas de destino y el comando de verificación de cada herramienta.

### Fase 1 — Especificación del CRUD

Construí una especificación explícita antes de generar. Si el pedido es ambiguo, mostrala y pedí confirmación. Formato recomendado:

```yaml
model: PropertyType
label: Tipo de propiedad
label_plural: Tipos de propiedad
route_key: propertyTypes
table: property_types
page_dir: PropertyType
type_file: propertyType
search:
  fields: [name, code]
  placeholder: Buscar por nombre o código
per_page: [10, 15, 20]
fields:
  - name: name
    type: string
    label: Nombre
  - name: code
    type: string
    label: Código
    unique: true
  - name: property_type_id
    type: foreignId
    related: PropertyType
    label: Tipo de propiedad
    nullable: false
    on_delete: cascade
    display: name
```

Reglas de la especificación:

- `name` siempre en `snake_case` (es la clave que viaja al backend).
- `label` es el texto visible; si no se indica, se deriva del nombre.
- `related` es obligatorio en `foreignId`; no adivines la tabla.
- `display` es la columna visible de la relación (`name`, `title`, `code`).
- `on_delete` es `cascade`, `restrict` o `null`.
- `per_page` debe coincidir con las opciones del componente `DataTablePagination`.
- `search.fields` debe contener solo columnas reales de texto.
- Si no hay campos de texto, no generes búsqueda; dejá el listado con paginación.
- **Modo de UI:** si la cantidad de campos editables es **menor a 4**, el CRUD usa **modal** para crear y editar. Con **4 o más campos**, usa páginas `Create.vue` y `Update.vue`. El listado siempre usa `DataTablePagination` y `ButtonDeleteAction`.

**Criterio de cierre:** cada campo tiene tipo, etiqueta, nulabilidad y reglas de validación definidas.

### Fase 2 — Chequeo de colisiones

Antes de escribir:

- Verificá si ya existen modelo, controlador, request, migración, factory, seeder, tipo o páginas para el modelo.
- Verificá si la tabla ya existe en `database/migrations`.
- Si hay `foreignId`, verificá que la migración de la tabla relacionada exista y tenga un timestamp anterior.
- Verificá si la ruta resource ya está registrada.
- Verificá si el sidebar ya tiene la entrada.

Si algo existe: **detenete y preguntá** si querés actualizarlo, extenderlo o crear otro recurso. Nunca pises un archivo con `write` completo sin confirmación.

**Criterio de cierre:** tenés una lista de archivos nuevos y una lista de archivos que se van a editar (rutas, sidebar), sin solapamientos.

### Fase 3 — Backend

Generá en este orden, porque cada paso depende del anterior:

1. Migración.
2. Modelo.
3. Factory.
4. Seeder.
5. Form Request.
6. Controlador resource.
7. Rutas.

Usá `references/04-backend.md` y las plantillas de `templates/`. Reglas críticas:

- Tabla: `Str::snake(Str::pluralStudly($model))`.
- Ruta resource: `Str::camel(Str::pluralStudly($model))`.
- Parámetro de ruta: el que muestre `php artisan route:list` (camel o snake).
- Variable del controlador: `Str::camel($model)`.
- Nombre de ruta: `{prefijo?}.{routeKey}`; incluye el prefijo del grupo (`admin.`).
- Import de Wayfinder: `@/routes/{prefijo?}/{routeKey}` con el casing exacto.
- Migración: `{timestamp}_create_{table}_table.php`.
- `Route::resource(...)->except(['show'])` en modo página, o `->parameters([...])->only(['index', 'store', 'update', 'destroy'])` en modo modal.
- Insertá la ruta dentro del grupo/middleware correcto, no siempre al final del archivo.
- El `index` debe implementar búsqueda, `per_page` y pasar `filters` a Inertia (incluido `per_page`).
- En modo modal el controlador **no** tiene `create` ni `edit`, y el `index` devuelve las opciones de los selects de relaciones para pasarlas al modal.
- El Form Request debe usar `Rule::unique(...)->ignore($model)` en updates.
- Las relaciones `belongsTo` se cargan con `with(...)` y se validan con `exists`.

**Criterio de cierre:** `php artisan route:list --name={routeKey}` muestra las rutas esperadas (seis en modo página, cuatro en modo modal) y los parámetros coinciden con los métodos del controlador. Ejecutá Wayfinder acá y verificá el path/casing real antes de escribir el frontend.

### Fase 4 — Frontend

Generá según el modo:

**Modo modal (menos de 4 campos):**

1. Tipo TypeScript en `{typesRoot}/{type_file}.ts`.
2. `{pagesRoot}/{page_dir}/Index.vue` usando `templates/page-index-modal.vue.tpl`.
3. `{componentsRoot}/{Model}/{Model}FormModal.vue` usando `templates/form-modal.vue.tpl`.
4. No generés `Create.vue` ni `Update.vue`.

**Modo página (4 o más campos):**

1. Tipo TypeScript en `{typesRoot}/{type_file}.ts`.
2. `{pagesRoot}/{page_dir}/Index.vue` usando `templates/page-index.vue.tpl`.
3. `{pagesRoot}/{page_dir}/Create.vue` usando `templates/page-create.vue.tpl`.
4. `{pagesRoot}/{page_dir}/Update.vue` usando `templates/page-update.vue.tpl`.

**Siempre, en ambos modos:**

- Generá o reutilizá `{componentsRoot}/TableComponentes/DataTablePagination.vue` y `{componentsRoot}/TableComponentes/ButtonDeleteAction.vue` (verificá si el proyecto ya los tiene en otra carpeta).
- El listado debe importar y usar **ambos** componentes: `DataTablePagination` y `ButtonDeleteAction`. No los omitas.
- Todos los `<Button>` y controles con apariencia de botón deben tener `cursor-pointer` explícito en su `class` (incluidos `ButtonDeleteAction`, paginación, modal, submit y cancelar).

Reglas críticas:

- Los nombres de campo en formularios y tipos son `snake_case`; las variables locales pueden ser `camelCase`.
- Importá Wayfinder como `@/routes/{prefijo?}/{route_key}` con el casing exacto.
- Importá el tipo como `@/types/{type_file}`.
- Usá los componentes UI que ya existen; no inventes imports. El modal y `ButtonDeleteAction` usan `Dialog`.
- En modo página, `Index` lee `page.props.filters`; en modo modal, recibe `filters` por props. En ambos casos envía `search` y `per_page`, y muestra relaciones y booleanos con formato legible.
- El `Create`/`Update`/`FormModal` deben mapear cada tipo de campo al control correcto y usar las mismas reglas que el backend.
- El `FormModal` resetea el formulario al abrirse (`resetForm` + `watch` sobre `open`), distingue crear/editar con `isEditing` y usa `router.post` o `router.put` según corresponda.
- Respetá el layout, breadcrumbs y patrón de notificaciones del proyecto.

Ver `references/05-frontend.md` y `references/06-relationships.md`.

**Criterio de cierre:** las páginas/componentes del modo elegido compilan y sus props/imports coinciden con lo que devuelve el controlador.

### Fase 5 — Registro

- Agregá la entrada al sidebar si el proyecto tiene navegación.
- Regenerá Wayfinder si no lo hiciste al cerrar la Fase 3 (`php artisan wayfinder:generate --no-interaction`, agregando `--with-form` si el proyecto usa `.form()`) o usá el plugin de Vite.
- Verificá que el import `@/routes/{prefijo?}/{route_key}` exista y tenga el casing correcto.
- Si el proyecto usa un archivo de navegación distinto, adaptate a ese archivo.

**Criterio de cierre:** la ruta es accesible desde la UI y el import de Wayfinder resuelve.

### Fase 6 — Verificación

Ejecutá el checklist de `references/07-verification.md`:

- `php artisan migrate` (solo local/testing).
- `php artisan db:seed --class={Model}Seeder` (solo si el usuario quiere datos).
- `php artisan wayfinder:generate --no-interaction` (con `--with-form` si el proyecto usa `.form()`).
- `php artisan route:list --name={routeKey}`.
- Pint, PHPStan y `vue-tsc`/build según los scripts del proyecto.
- Revisión manual de `/{routeKey}`; en modo página también `/{routeKey}/create` y `/{routeKey}/{id}/edit`. En modo modal, abrí el diálogo de crear y editar desde el listado.

**Criterio de cierre:** no hay errores de rutas, tipos ni build; si algo falla, se corrige o se reporta con el error exacto.

### Fase 7 — Reporte

Entregá un resumen con:

- Archivos creados y editados.
- Comandos ejecutados y resultado.
- Decisiones tomadas (route key, tabla, search fields, relaciones, modo modal/página).
- Pasos manuales pendientes (seed, permisos, policies, tests, sidebar si no se pudo editar).
- Riesgos o deuda técnica introducida a propósito.

---

## Reglas no negociables

1. **No sobreescribir** archivos existentes sin confirmación.
2. **No asumir casing**: detectá `pages`/`Pages` y `components`/`Components`.
3. **No usar `Str::plural($model)` a secas** para tablas o rutas: usá `Str::pluralStudly` + `Str::snake`/`Str::camel`.
4. **No generar formularios con claves camelCase** si el backend valida snake_case.
5. **No registrar `Route::resource` con `show`** si no hay método `show` y página Show.
6. **No dejar la búsqueda decorativa**: el controlador debe filtrar y pasar `filters`.
7. **No hardcodear URLs**: usá Wayfinder.
8. **No agregar dependencias** de frontend sin aprobación.
9. **No ejecutar `migrate`, `db:seed` o `migrate:fresh` en producción**. Si `APP_ENV=production`, detenete y reportá.
10. **No escribir lógica de negocio inventada** en el scaffold.
11. **No dejar imports sin usar** ni placeholders sin reemplazar.
12. **No entregar sin verificar** rutas, tipos y build.
13. **Menos de 4 campos = modal:** no generes `Create.vue`/`Update.vue` ni métodos `create`/`edit` en ese caso.
14. **Listado siempre con `DataTablePagination` y `ButtonDeleteAction`:** no uses un botón de eliminar inline ni omitas la paginación.
15. **Todos los botones con `cursor-pointer`:** revisalo en `ButtonDeleteAction`, `DataTablePagination`, modal, páginas y enlaces con apariencia de botón.

---

## Contrato de nombres

| Elemento | Regla | Ejemplo (`PropertyType`) |
| --- | --- | --- |
| Modelo | Studly singular | `PropertyType` |
| Tabla | `Str::snake(Str::pluralStudly($model))` | `property_types` |
| Ruta resource | `Str::camel(Str::pluralStudly($model))` | `propertyTypes` |
| Nombre de ruta | `{prefijo?}.{route_key}.index` | `propertyTypes.index` o `admin.propertyTypes.index` |
| Parámetro de ruta | El real de `route:list` | `propertyType` o `property_type` |
| Variable PHP | `Str::camel($model)` | `$propertyType` |
| Directorio de páginas | Studly singular | `pages/PropertyType` |
| Archivo de tipo | `Str::camel($model).ts` | `types/propertyType.ts` |
| Componente modal (<4 campos) | `{componentsRoot}/{Model}/{Model}FormModal.vue` | `components/PropertyType/PropertyTypeFormModal.vue` |
| Componentes de tabla | `{componentsRoot}/TableComponentes/` | `DataTablePagination.vue`, `ButtonDeleteAction.vue` |
| Import de rutas | `@/routes/{prefijo?}/{route_key}` | `@/routes/propertyTypes` |
| Migración | `..._create_{table}_table.php` | `..._create_property_types_table.php` |

Para modelos de una sola palabra (`Category`): tabla `categories`, ruta `categories`, parámetro `category`. Para modelos irregulares, verificá el resultado real con `php artisan route:list` antes de escribir el frontend.

---

## Orden de archivos

```text
database/migrations/{timestamp}_create_{table}_table.php
app/Models/{Model}.php
database/factories/{Model}Factory.php
database/seeders/{Model}Seeder.php
app/Http/Requests/{Model}Request.php
app/Http/Controllers/{Model}Controller.php
routes/web.php                         # editar, no reemplazar
{typesRoot}/{type_file}.ts
{componentsRoot}/TableComponentes/DataTablePagination.vue   # siempre
{componentsRoot}/TableComponentes/ButtonDeleteAction.vue    # siempre
{componentsRoot}/{Model}/{Model}FormModal.vue               # solo modo modal
{componentsRoot}/AppSidebar.vue                             # editar, si existe
```

En **modo modal (<4 campos)** agregá solo:

```text
{pagesRoot}/{Model}/Index.vue
```

En **modo página (>=4 campos)** agregá:

```text
{pagesRoot}/{Model}/Index.vue
{pagesRoot}/{Model}/Create.vue
{pagesRoot}/{Model}/Update.vue
```

---

## Mapeo rápido de tipos

| Tipo | Migración | Validación | TypeScript | Input |
| --- | --- | --- | --- | --- |
| `string` | `string('name')` | `required`, `string`, `max:255` | `string` | text |
| `text` | `text('body')` | `required`, `string` | `string` | textarea |
| `longText` | `longText('body')` | `required`, `string` | `string` | textarea |
| `integer` | `integer('stock')` | `required`, `integer` | `number` | number |
| `decimal` | `decimal('price', 12, 2)` | `required`, `numeric` | `number` | number step 0.01 |
| `boolean` | `boolean('active')` | `required`, `boolean` | `boolean` | checkbox |
| `date` | `date('published_on')` | `required`, `date` | `string` | date |
| `datetime` | `dateTime('published_at')` | `required`, `date` | `string` | datetime-local |
| `foreignId` | `foreignId('x_id')->constrained('xs')` | `required`, `integer`, `exists:xs,id` | `number` | select |

Modificadores: `nullable` reemplaza `required` por `nullable` y agrega `->nullable()`; `unique` agrega índice único y `Rule::unique(...)->ignore(...)`.

Detalle completo en `references/03-field-types.md`.

---

## Backend: decisiones clave

- **Índice:** `->with(...)` para relaciones, `->when($search !== '', ...)` para búsqueda, `->paginate($perPage)->withQueryString()`, y `filters` con `search` + `per_page`.
- **Paginación:** permití solo los valores que ofrece el componente (`10`, `15`, `20` por defecto).
- **Create/Edit:** solo en modo página; pasá las opciones de los selects (`Model::orderBy('name')->get(['id','name'])`) y la instancia en Edit. En modo modal, el `index` devuelve esas opciones para que `Index.vue` las pase al `FormModal`.
- **Modo modal (<4 campos):** el controlador solo tiene `index`, `store`, `update` y `destroy`; la ruta usa `->only(['index', 'store', 'update', 'destroy'])`. No hay `create`/`edit` ni páginas `Create.vue`/`Update.vue`.
- **Store/Update:** `Model::create($request->validated())` y `$model->update($request->validated())`.
- **Destroy:** `$model->delete()` y redirect al índice. Si hay FKs restrictivas, capturá `QueryException` y devolvé un error legible.
- **Rutas:** respetá el grupo de middleware y el prefijo de nombre existente. Si el grupo usa `name('admin.')`, los redirects deben usar `admin.{routeKey}.index`.
- **Modelo:** `$fillable`, `casts()` para boolean/decimal/date/datetime y relaciones tipadas.
- **Migración:** FKs con `constrained()`, índice único para `unique`, `nullable()` y defaults explícitos.

---

## Frontend: decisiones clave

- **Búsqueda:** en modo página, `search` inicializado desde `page.props.filters` y `watch` sobre esa prop; en modo modal, desde `props.filters.search` y `watch` sobre esa prop. En ambos casos `router.get(route.index.url(), { search, page: 1, per_page })` con `preserveState: true`.
- **Tabla:** headers con labels; celdas con `—` para nulos; booleanos `Sí`/`No` y `—` si son nullable; fechas formateadas; relaciones con `item.relacion?.nombre`.
- **Listado reutilizable:** siempre importar y usar `DataTablePagination` y `ButtonDeleteAction` desde `@/components/TableComponentes/`. `ButtonDeleteAction` recibe `:url="route.destroy.url(item.id)"`, `title` y `description`; ya no se define `deleteItem` inline.
- **Formularios:** `useForm` de `vee-validate` + `yup`, campos `snake_case`, variables `camelCase`, `setErrors` en `onError`, `toast` en éxito/error.
- **Selects:** el valor de shadcn `Select` es string; el backend acepta strings numéricos con `integer`/`exists`. Si la FK es a `id`, inicializá con `String(props.model.x_id ?? '')`; si es una FK a `code`, usá el string del código.
- **Update/FormModal:** inicializá con `props.{modelCamel}.{field}` o `props.{modelCamel}?.{field} ?? default`; para `datetime-local`, convertí el ISO a hora local y recortá a `YYYY-MM-DDTHH:mm`; para `date`, usá `slice(0, 10)`.
- **Modo modal (<4 campos):** `Index.vue` mantiene `formModalOpen` y `editingItem`; el botón Nuevo abre el modal con `null` y el botón Editar con el item. El `FormModal` usa `Dialog`, `defineProps<{ open, model }>()`, `update:open`, `isEditing`, `resetForm` al abrir, `watch(() => props.open, ...)` y `router.post`/`router.put` según corresponda. No hay `Create.vue`/`Update.vue`.
- **Botones:** todo `<Button>` debe incluir `cursor-pointer` explícito en su `class` (crear, editar, guardar, cancelar, paginación, `ButtonDeleteAction`, modal y enlaces con apariencia de botón).
- **Layout:** `defineOptions({ layout: { breadcrumbs: [...] } })` solo si el proyecto usa ese patrón.

---

## Verificación mínima

```bash
php artisan migrate
php artisan wayfinder:generate --no-interaction
# Si el proyecto usa .form(), agregá --with-form.
php artisan route:list --name={routeKey}
vendor/bin/pint --dirty
vendor/bin/phpstan analyse
npm run types:check
npm run build
```

Si el proyecto no tiene alguno de esos scripts, usá el equivalente real y reportalo. No inventes comandos.

---

## Referencias

- `references/01-discovery.md` — qué leer y cómo registrar convenciones.
- `references/02-naming-and-paths.md` — nombres, rutas y casing.
- `references/03-field-types.md` — mapeo completo de tipos y modificadores.
- `references/04-backend.md` — modelo, migración, request, controlador, factory, seeder y rutas.
- `references/05-frontend.md` — páginas, formularios, tabla, paginación y notificaciones.
- `references/06-relationships.md` — `belongsTo`, selects y eager loading.
- `references/07-verification.md` — checklist de comandos y smoke test.
- `references/08-troubleshooting.md` — errores frecuentes y causa.
- `templates/` — plantillas de referencia y tokens.

### Plantillas por archivo

Antes de usar las plantillas, leé `templates/README.md` para conocer los tokens y las reglas de reemplazo.

| Archivo a generar | Plantilla |
| --- | --- |
| `app/Models/{Model}.php` | `templates/model.php.tpl` |
| Migración | `templates/migration.php.tpl` |
| `app/Http/Requests/{Model}Request.php` | `templates/request.php.tpl` |
| `app/Http/Controllers/{Model}Controller.php` | `templates/controller.php.tpl` |
| `database/factories/{Model}Factory.php` | `templates/factory.php.tpl` |
| `database/seeders/{Model}Seeder.php` | `templates/seeder.php.tpl` |
| `{typesRoot}/{type_file}.ts` | `templates/type.ts.tpl` |
| `Index.vue` (modal, <4 campos) | `templates/page-index-modal.vue.tpl` |
| `{Model}FormModal.vue` (modal, <4 campos) | `templates/form-modal.vue.tpl` |
| `Index.vue` (página, >=4 campos) | `templates/page-index.vue.tpl` |
| `Create.vue` (página, >=4 campos) | `templates/page-create.vue.tpl` |
| `Update.vue` (página, >=4 campos) | `templates/page-update.vue.tpl` |
| `TableComponentes/DataTablePagination.vue` | `templates/datatable-pagination.vue.tpl` |
| `TableComponentes/ButtonDeleteAction.vue` | `templates/button-delete-action.vue.tpl` |

---

## Límites del scaffold

Este skill genera la estructura CRUD, no la lógica de negocio. Después del scaffold, agregá según el proyecto:

- Policies y autorización.
- Reglas de negocio, acciones o servicios.
- Tests de feature.
- Uploads, enums, soft deletes o estados.
- Filtros adicionales y ordenamientos.
- Internacionalización de labels.

No introduzcas patrones nuevos (repositorios, DTOs, acciones) si el proyecto no los usa.
