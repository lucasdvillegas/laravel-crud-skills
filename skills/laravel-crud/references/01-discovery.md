# 01 — Descubrimiento del proyecto

Objetivo: construir un **Project Profile** antes de escribir una sola línea. El skill debe funcionar en cualquier proyecto base Laravel 13 + Inertia + Vue, y esos proyectos no son idénticos.

## Qué leer

### Backend

```text
composer.json
routes/web.php
routes/*.php
app/Models/
app/Http/Controllers/
app/Http/Requests/
database/migrations/
database/factories/
database/seeders/
```

Buscá:

- Versión de Laravel, PHP e Inertia.
- Si existe Wayfinder.
- Si hay policies, acciones, servicios o traits que el CRUD deba respetar.
- Si las rutas resource viven dentro de un grupo `auth`, `verified`, `admin` o un prefijo.
- Si los nombres de ruta tienen prefijo (`admin.`, `settings.`).
- Si las tablas usan `snake_case` plural estándar o nombres custom.
- Si los modelos usan `$table` explícito.

### Frontend

```text
package.json
tsconfig.json
vite.config.*
resources/js/app.ts
resources/js/pages/            (o Pages/)
resources/js/components/       (o Components/)
resources/js/components/ui/
resources/js/types/
resources/js/layouts/
resources/js/lib/
resources/js/components/AppSidebar.vue
components.json
```

Buscá:

- Casing real de `pages` y `components`.
- Alias `@` y su destino.
- Cómo se resuelven las páginas de Inertia (`./pages/**/*.vue`, `import.meta.glob`, etc.).
- Si el layout se define por `defineOptions`, por `app.ts` o por un wrapper.
- Paquete de iconos: `@lucide/vue`, `lucide-vue-next` u otro.
- Librería de formularios: `vee-validate` + `yup`, `@inertiajs/vue3` `useForm`, otra.
- Notificaciones: `vue-sonner`, flash global, otro.
- Si usa `vue-sonner`, verificá que el `<Toaster />` esté montado en el layout o en `app.ts`.
- Componentes shadcn disponibles: `table`, `dialog`, `select`, `checkbox`, `textarea`, `tooltip`, `spinner`, `label`, `card`, `button`, `input`.
- Existencia de `resources/js/components/InputError.vue`.
- Si el proyecto ya tiene `TableComponentes/DataTablePagination.vue` y `TableComponentes/ButtonDeleteAction.vue` (o nombres/rutas equivalentes) y cómo los importa.
- Si hay CRUDs chicos que usan un `FormModal.vue` con `Dialog` (patrón de referencia: `OperationType`).
- Si los botones del proyecto usan `cursor-pointer` explícito o dependen del `Button` base.
- `vite.config.*`: si Wayfinder usa `formVariants: true` o si el proyecto ya usa `.form()`.
- Cómo se arma el sidebar y qué tipo usa (`NavItem`).

### Un CRUD existente

Si hay un CRUD, es la fuente de verdad. Leé completo el más parecido al que vas a crear:

1. Migración.
2. Modelo.
3. Factory.
4. Seeder.
5. Request.
6. Controlador.
7. Rutas.
8. Tipo TypeScript.
9. `Index.vue` y, según el modo, `FormModal.vue` o `Create.vue` + `Update.vue`.
10. Componentes compartidos de tabla (`DataTablePagination`, `ButtonDeleteAction`) y entrada del sidebar.

No copies a ciegas: detectá qué partes fueron generadas y cuáles fueron personalizadas (por ejemplo, un `destroy` con reglas de negocio).

## Project Profile

Registrá algo así antes de escribir:

```yaml
laravel: "13.x"
php: "8.3"
inertia: "3.x"
wayfinder: true
pages_root: resources/js/pages
components_root: resources/js/components
types_root: resources/js/types
alias: "@ -> resources/js"
layout: defineOptions | app.ts | wrapper
icons: "@lucide/vue"
forms: "vee-validate + yup"
toasts: "vue-sonner | flash global | ninguno"
ui:
  table: true
  dialog: true
  select: true
  checkbox: true
  textarea: false
table_components: "TableComponentes/DataTablePagination.vue, TableComponentes/ButtonDeleteAction.vue"
small_crud_pattern: "Index.vue + {Model}FormModal.vue con Dialog (<4 campos)"
buttons_cursor: "cursor-pointer explícito"
routes:
  file: routes/web.php
  group: "auth + verified"
  name_prefix: ""
  resource_style: "camelCase (propertyTypes)"
sidebar:
  file: resources/js/components/AppSidebar.vue
  items: "mainNavItems"
pagination:
  per_page: [10, 15, 20]
```

## Comandos útiles

```bash
# Estructura
find resources/js -maxdepth 2 -type d
find app/Http -maxdepth 2 -type f

# Versiones y dependencias
php artisan --version
composer show laravel/framework inertiajs/inertia-laravel laravel/wayfinder
npm ls @inertiajs/vue3 vue vee-validate yup vue-sonner @lucide/vue

# Rutas actuales
php artisan route:list

# Wayfinder
php artisan wayfinder:generate --help
```

En PowerShell:

```powershell
Get-ChildItem resources/js -Directory
Get-Content composer.json
Get-Content package.json
Get-Content routes/web.php
Get-Content resources/js/app.ts
```

## Reglas de decisión

- **Si `resources/js/pages` existe**, usá esa ruta. Si solo existe `Pages`, usá `Pages`. Nunca crees una segunda carpeta con otro casing.
- **Si `components.json` existe**, asumí shadcn-vue, pero verificá que cada componente que importás exista.
- **Si Wayfinder está en `package.json` o `vite.config`**, importá rutas desde `@/routes/...`. No hardcodees URLs.
- **Si no hay Wayfinder**, usá el mecanismo de rutas que ya use el proyecto (Ziggy, un helper propio o URLs relativas) y no inventes imports `@/routes`.
- **Si el proyecto usa `defineOptions({ layout: { breadcrumbs } })`**, replicá ese patrón. Si no, no lo inventes.
- **Si hay `initializeFlashToast` o un listener global**, el backend puede mandar `flash` y el frontend no debe duplicar el toast.
- **Si no hay sidebar**, no crees uno. Reportá que la ruta queda accesible por URL.
- **Si el proyecto usa kebab-case en las rutas** (`property-types`), no fuerces camelCase: usá el estilo existente y verificá los nombres reales con `route:list`.

## Criterio de cierre

Podés responder sin dudar:

1. ¿Dónde va cada archivo?
2. ¿Qué casing usan las carpetas?
3. ¿Cómo se importan las rutas?
4. ¿Dónde se registra una ruta resource?
5. ¿Cómo se muestran las notificaciones?
6. ¿Qué componentes UI existen?
7. ¿Cómo se agrega una entrada al sidebar?
