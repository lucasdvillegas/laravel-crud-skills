# Laravel CRUD Skills

Skill para que un agente de codificación genere CRUDs completos en proyectos monolíticos **Laravel 13 + Inertia 3 + Vue 3**, sin depender del paquete `laravel-crud-generator`.

El skill reemplaza al generador PHP: el agente descubre las convenciones del proyecto, escribe los archivos y verifica el resultado.

## Qué genera

- Migración, modelo Eloquent, factory y seeder.
- Form Request con reglas de validación.
- Controlador resource con búsqueda, paginación y relaciones.
- Rutas resource dentro del grupo/middleware correcto.
- Tipo TypeScript.
- Páginas Vue `Index`, `Create` y `Update`; si el CRUD tiene menos de 4 campos, usa un modal (`FormModal.vue`) para crear y editar.
- Listados siempre con `DataTablePagination` y `ButtonDeleteAction`.
- Todos los botones con `cursor-pointer` explícito.
- Verificación con Wayfinder, rutas, Pint, PHPStan, `vue-tsc` y build.

## Requisitos

- PHP 8.3+ y Laravel 13.
- Inertia 3 + Vue 3 + Vite.
- Wayfinder.
- shadcn-vue (`components.json`).
- `vee-validate`, `yup`, `vue-sonner` y el paquete de iconos del proyecto (`@lucide/vue` o equivalente).

Si falta una dependencia de frontend, el skill pide aprobación antes de instalarla y ofrece un fallback.

## Instalación

Requiere Node.js 22.20+.

```bash
npx skills add lucasdvillegas/laravel-crud-skills --skill laravel-crud -a opencode -y --no-lockfile
```

Instala el skill en el proyecto actual. El CLI lo copia a `.agents/skills/laravel-crud` (OpenCode también detecta esa ruta). `--no-lockfile` evita que se cree `skills-lock.json`; los archivos del skill quedan en `.agents/skills/laravel-crud`.

Para instalarlo globalmente:

```bash
npx skills add lucasdvillegas/laravel-crud-skills --skill laravel-crud -a opencode -g -y --no-lockfile
```

Si no querés pasar `--no-lockfile` en cada instalación, creá `skills.config.yaml` en la raíz del proyecto o ejecutá:

```bash
npx skills config set lockfile false
```

Eso configura:

```yaml
lockfile: false
```

Si ya tenías un `skills-lock.json` generado, eliminalo del repo:

```bash
git rm skills-lock.json
```

Si usás otro agente además de OpenCode, cambiá o repetí `-a` (`claude-code`, `cursor`, `codex`, etc.).

## Uso

En OpenCode, pedile al agente algo como:

```text
Creá el CRUD de PropertyType con name:string y code:string único.
Usá el skill laravel-crud.
```

O mencioná el skill explícitamente:

```text
@laravel-crud generá el CRUD de PropertyFeature con name, code e icon nullable.
```

El `name` del skill es `laravel-crud`; el título visible es “Laravel CRUD Monolith”.

El agente va a:

1. Detectar la estructura real del proyecto.
2. Proponer la especificación del CRUD.
3. Generar backend y frontend.
4. Registrar rutas y sidebar.
5. Ejecutar las verificaciones disponibles.

Si OpenCode no detecta el skill, ejecutá `/reload` o abrí una sesión nueva.

## Estructura

```text
.
├── skills/
│   └── laravel-crud/
│       ├── SKILL.md
│       ├── references/
│       │   ├── 01-discovery.md
│       │   ├── 02-naming-and-paths.md
│       │   ├── 03-field-types.md
│       │   ├── 04-backend.md
│       │   ├── 05-frontend.md
│       │   ├── 06-relationships.md
│       │   ├── 07-verification.md
│       │   └── 08-troubleshooting.md
│       └── templates/
│           ├── README.md
│           ├── model.php.tpl
│           ├── migration.php.tpl
│           ├── request.php.tpl
│           ├── controller.php.tpl
│           ├── factory.php.tpl
│           ├── seeder.php.tpl
│           ├── type.ts.tpl
│           ├── page-index-modal.vue.tpl
│           ├── form-modal.vue.tpl
│           ├── page-index.vue.tpl
│           ├── page-create.vue.tpl
│           ├── page-update.vue.tpl
│           ├── datatable-pagination.vue.tpl
│           └── button-delete-action.vue.tpl
├── EVALUATION.md
├── LICENSE.md
└── README.md
```

`EVALUATION.md` contiene la revisión del generador original y los hallazgos que motivaron el skill.

## Diferencias con el generador anterior

El skill corrige los problemas críticos del generador:

- Pluralización real (`PropertyType` → `property_types`, `Category` → `categories`).
- Rutas y parámetros consistentes, incluyendo prefijos y kebab-case.
- Páginas y componentes en el casing real del proyecto (`pages`, no `Pages`).
- Imports de Wayfinder con el casing exacto.
- Búsqueda y paginación funcionales.
- Formularios con claves `snake_case`.
- Fechas puras y datetime con inicialización correcta.
- Relaciones `belongsTo` y selects.
- CRUDs con menos de 4 campos resueltos con modal para crear y editar.
- Listados siempre con `DataTablePagination` y `ButtonDeleteAction`.
- Todos los botones con `cursor-pointer` explícito.
- `Route::resource` sin `show` cuando no hay método `show`.
- Protección contra sobreescritura de archivos.
- Verificación posterior a la generación.

Ver [EVALUATION.md](EVALUATION.md) para el detalle de los hallazgos del generador original.

## Publicación

El repo está publicado en GitHub. `npx skills add` descubre automáticamente `skills/laravel-crud/SKILL.md`; no requiere registrar el paquete en ningún registry.

## Licencia

MIT.
