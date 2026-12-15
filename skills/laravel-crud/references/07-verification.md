# 07 — Verificación

Un CRUD no está terminado hasta que las rutas, los tipos y el build pasan. Ejecutá en este orden y registrá el resultado de cada paso.

## 0. Seguridad primero

Antes de correr migraciones o seeders:

```bash
php artisan about
```

Verificá `APP_ENV` y la conexión de base de datos.

- Si `APP_ENV=production`: **no ejecutes** `migrate`, `db:seed`, `migrate:fresh` ni `migrate:reset`. Generá el código y reportá los comandos pendientes.
- Si es local/testing: podés migrar y seedear.
- Nunca uses `migrate:fresh` para “probar” un CRUD.
- Si la base tiene datos que no controlás, pedí confirmación antes de migrar.

## 1. Archivos

Confirmá que existen y que no pisaste nada:

```bash
git status --short
git diff --stat
```

Lista esperada:

```text
database/migrations/*_create_{table}_table.php
app/Models/{Model}.php
database/factories/{Model}Factory.php
database/seeders/{Model}Seeder.php
app/Http/Requests/{Model}Request.php
app/Http/Controllers/{Model}Controller.php
{typesRoot}/{type_file}.ts
{componentsRoot}/TableComponentes/DataTablePagination.vue
{componentsRoot}/TableComponentes/ButtonDeleteAction.vue
```

Según el modo:

```text
# Modo modal (<4 campos)
{pagesRoot}/{Model}/Index.vue
{componentsRoot}/{Model}/{Model}FormModal.vue

# Modo página (>=4 campos)
{pagesRoot}/{Model}/Index.vue
{pagesRoot}/{Model}/Create.vue
{pagesRoot}/{Model}/Update.vue
```

Además, `routes/web.php` debe aparecer como modificado y el sidebar solo si el proyecto tiene navegación. En modo modal no deben existir `Create.vue` ni `Update.vue`.

## 2. Migración

```bash
php artisan migrate
```

Si falla:

- Tabla existente: revisá si ya hay una migración para la misma tabla.
- Columna duplicada: revisá si el campo ya existe en otra migración.
- FK inválida: verificá que la tabla relacionada se cree antes.
- SQLite: algunas operaciones de FK requieren el orden correcto de migraciones.

Para inspeccionar sin ejecutar:

```bash
php artisan migrate --pretend
```

## 3. Seeder (opcional)

Solo si el usuario quiere datos de ejemplo y la base es local/testing:

```bash
php artisan db:seed --class={Model}Seeder
```

Si falla por unique, revisá el factory (`fake()->unique()`); si falla por FK, revisá el orden de creación.

## 4. Wayfinder

```bash
php artisan wayfinder:generate --no-interaction
```

Si `vite.config.*` usa `wayfinder({ formVariants: true })` o el proyecto ya usa `.form()` en alguna página, ejecutá:

```bash
php artisan wayfinder:generate --with-form --no-interaction
```

El comando sin `--with-form` puede borrar las variantes `.form()` existentes y romper `vue-tsc`. Si usás el plugin de Vite, dejalo regenerar antes del typecheck.

Si el proyecto usa el plugin de Vite, el comando puede no ser necesario, pero sirve para verificar.

Comprobá:

```text
resources/js/routes/{routeKey}/index.ts
```

y que el import de las páginas sea exactamente:

```ts
import propertyTypeRoutes from '@/routes/{routeKey}';
```

Si el grupo tiene prefijo de nombre (`admin.`), el import es `@/routes/admin/{routeKey}`.

No importes desde una carpeta con otro casing.

## 5. Rutas

```bash
php artisan route:list --name={routeKey}
```

Esperado para `propertyTypes`:

```text
GET|HEAD  propertyTypes              propertyTypes.index
GET|HEAD  propertyTypes/create       propertyTypes.create
POST      propertyTypes              propertyTypes.store
GET|HEAD  propertyTypes/{propertyType}/edit   propertyTypes.edit
PUT|PATCH propertyTypes/{propertyType}        propertyTypes.update
DELETE    propertyTypes/{propertyType}        propertyTypes.destroy
```

Verificá:

- No aparece `show` si el controlador no lo implementa.
- En modo modal (<4 campos) solo aparecen `index`, `store`, `update` y `destroy`; no deben aparecer `create` ni `edit`.
- El parámetro (`{propertyType}`) coincide con el nombre del método del controlador.
- La ruta está dentro del middleware correcto.
- El prefijo de nombre, si existe, coincide con los redirects.

## 6. Pint

Si el proyecto tiene Pint:

```bash
vendor/bin/pint --dirty
```

Si no tiene `--dirty`, usá:

```bash
vendor/bin/pint
```

No formatees archivos que no tocaste.

## 7. PHPStan / Larastan

Si el proyecto tiene PHPStan:

```bash
vendor/bin/phpstan analyse
```

o el script del `composer.json`:

```bash
composer types:check
```

Corregí errores introducidos por el CRUD. No silencies errores globales con `ignoreErrors`.

## 8. TypeScript / Vue

```bash
npm run types:check
```

Si no existe:

```bash
npx vue-tsc --noEmit
```

Errores típicos:

- Import de ruta con casing incorrecto.
- Prop que no coincide con el controlador.
- Tipo de relación no importado.
- `Select` con `number` en vez de `string`.
- `datetime-local` con un valor ISO completo.

## 9. Build

```bash
npm run build
```

Si el proyecto usa Vite+ u otro wrapper, usá el script real (`npm run build`, `vp build`, etc.).

Un build exitoso confirma que los imports, los componentes UI y las rutas resuelven.

## 10. Lint / formato de frontend

Si existen:

```bash
npm run check
npm run lint
npm run format:check
```

`npm run check` es el script de Vite+ del starter kit 13; si no existe, usá lint/formato por separado. No agregues reglas nuevas ni reformatees todo el proyecto.

### Revisión de componentes y botones

Comprobá antes de cerrar:

- `Index.vue` importa y usa `DataTablePagination` y `ButtonDeleteAction`.
- `ButtonDeleteAction.vue` y `DataTablePagination.vue` existen (o se reutilizaron los existentes).
- Todos los `<Button>` tienen `cursor-pointer` explícito. Buscá los que no lo tengan, por ejemplo:

  ```bash
  grep -rn "<Button" resources/js/pages resources/js/components | grep -v "cursor-pointer"
  ```

  Revisá también `ButtonDeleteAction`, el `FormModal`, las páginas `Create/Update`, las acciones de crear/editar y los enlaces con apariencia de botón.
- Si el CRUD es modo modal, existe `{Model}FormModal.vue`, `Index.vue` abre/cierra el modal y no existen `Create.vue`/`Update.vue`.
- El modal usa `Dialog` y `DialogClose`; el proyecto tiene los componentes `ui/dialog`.

## 11. Smoke test manual

Con el servidor levantado (`composer dev`, `npm run dev` + `php artisan serve`, o el script del proyecto):

1. Abrí `/{routeKey}`.
2. Verificá que la tabla muestra datos o el estado vacío y que se renderizan `DataTablePagination` y `ButtonDeleteAction`.
3. Buscá por el campo configurado.
4. Cambiá `per_page` y verificá que el backend respeta el valor.
5. Creá un registro (en modo página: `/{routeKey}/create`; en modo modal: botón **Nuevo** que abre el `Dialog`).
6. Editá el registro (en modo página: `/{routeKey}/{id}/edit`; en modo modal: botón editar de la fila que abre el `Dialog` con los datos cargados).
7. Eliminá el registro desde `ButtonDeleteAction` y confirmá el diálogo.
8. Verificá que el modal se cierra al guardar, que al reabrirlo se resetean los valores y que los errores de validación se muestran en el campo correcto.
9. Verificá que el sidebar navega al CRUD.
10. Revisá visualmente que todos los botones muestran `cursor-pointer` al pasar el mouse.

Si no podés levantar el servidor, reportalo como verificación pendiente; no lo declares exitoso.

## 12. Tests (opcional)

Si el proyecto usa Pest/PHPUnit y el usuario pidió tests:

```bash
php artisan test --filter={Model}
```

No generes tests por defecto si el alcance era solo el scaffold.

## 13. Reporte final

Incluí:

```text
Creado:
- ...

Editado:
- routes/web.php
- {componentsRoot}/AppSidebar.vue

Verificado:
- php artisan migrate ✅
- php artisan route:list --name=propertyTypes ✅
- php artisan wayfinder:generate ✅
- vendor/bin/pint --dirty ✅
- npm run types:check ✅
- npm run build ✅

Pendiente:
- Seed de datos reales
- Policy de autorización
- Tests de feature
```

Si algo falló, incluí el comando, el error exacto y la causa probable. No ocultes fallos.
