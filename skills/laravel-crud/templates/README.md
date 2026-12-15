# Plantillas

Son plantillas de referencia, no un motor de render. El agente debe:

1. Leer la plantilla.
2. Reemplazar todos los tokens `__TOKEN__`.
3. Eliminar imports, métodos y bloques que no apliquen.
4. Adaptar paths, componentes UI y estilo al proyecto real.

No copies una plantilla completa sin revisar que todos los tokens fueron reemplazados.

## Tokens

| Token | Significado | Ejemplo |
| --- | --- | --- |
| `__MODEL__` | Modelo Studly singular | `PropertyType` |
| `__MODEL_CAMEL__` | Modelo camel singular (variable PHP/JS) | `propertyType` |
| `__MODEL_KEBAB__` | Modelo kebab singular (prop Vue) | `property-type` |
| `__MODEL_PLURAL__` | Modelo camel plural | `propertyTypes` |
| `__TABLE__` | Tabla snake plural | `property_types` |
| `__ROUTE_NAME__` | Nombre base de ruta, con prefijo si existe | `propertyTypes` o `admin.propertyTypes` |
| `__ROUTE_IMPORT_PATH__` | Path del módulo Wayfinder | `@/routes/propertyTypes` o `@/routes/admin/propertyTypes` |
| `__ROUTE_PARAM__` | Parámetro real de la ruta (ver `route:list`) | `propertyType` o `property_type` |
| `__ROUTE_VAR__` | Variable JS del route helper | `propertyTypeRoutes` |
| `__LABEL__` | Etiqueta singular | `Tipo de propiedad` |
| `__LABEL_PLURAL__` | Etiqueta plural | `Tipos de propiedad` |
| `__SEARCH_PLACEHOLDER__` | Placeholder del buscador | `Buscar por nombre o código` |
| `__ICON_PACKAGE__` | Paquete de iconos del proyecto | `@lucide/vue` |
| `__PER_PAGE_VALUES__` | Allowlist PHP de `per_page` | `[10, 15, 20]` |
| `__DEFAULT_PER_PAGE__` | Valor por defecto de `per_page` | `10` |
| `__PER_PAGE_OPTIONS__` | Opciones Vue del selector | `<SelectItem value="10" class="cursor-pointer">10</SelectItem>...` |
| `__TYPE_FILE__` | Archivo camel del tipo | `propertyType` |
| `__TYPE_IMPORTS__` | Imports de tipos relacionados | `import type { X } from './x';` |
| `__FIELDS__` | Campos de la interfaz TypeScript | `name: string;` |

## Tokens de contenido

- `__RELATION_IMPORTS__`: imports de relaciones (`BelongsTo`, `HasMany`).
- `__FILLABLE__`: campos del `$fillable`, uno por línea.
- `__CASTS__`: entradas de `casts()`.
- `__RELATIONS__`: métodos de relación.
- `__COLUMNS__`: columnas de la migración.
- `__RULE_IMPORT__`: `use Illuminate\Validation\Rule;` o vacío.
- `__RULES__`: reglas del request.
- `__DEFINITIONS__`: definiciones del factory.
- `__FACTORY_IMPORTS__`: imports de modelos relacionados.
- `__CREATE_INERTIA_RENDER__`: llamada completa de `Inertia::render` para Create. Nunca queda vacío.
- `__EDIT_INERTIA_PROPS__`: entradas adicionales del segundo argumento de `Inertia::render` en Edit.
- `__CREATE_PROPS_BLOCK__`: bloque `const props = defineProps<{...}>();` de Create (modo página), o vacío.
- `__CREATE_PROPS_TYPE__`: tipos de props adicionales de Update o FormModal (por ejemplo opciones de selects).
- `__CREATE_UI_IMPORTS__`: imports UI adicionales de Create/Update/FormModal.
- `__CREATE_RELATION_IMPORTS__`: imports de tipos de relación de Create/Update/FormModal.
- `__INITIAL_VALUES_FROM_PROPS__`: líneas del objeto inicial del FormModal leyendo `props.__MODEL_CAMEL__?.campo ?? default`.
- `__INDEX_PROPS_TYPE__`: tipos de props de relación que recibe Index para pasarlos al FormModal.
- `__MODAL_PROPS_PASS__`: atributos que pasa Index al FormModal (por ejemplo `:property-types="props.propertyTypes"`), o vacío.
- `__EAGER_LOAD__`: `->with(...)` o vacío.
- `__SEARCH_BLOCK__`: bloque `->when(...)` o vacío.
- `__SCHEMA_FIELDS__`: campos del esquema yup.
- `__INITIAL_VALUES__`: valores iniciales del formulario.
- `__FIELD_DEFINITIONS__`: `const [x] = defineField('x');`.
- `__FORM_FIELDS__`: bloques de campos del formulario.
- `__TABLE_HEADERS__`: headers de la tabla.
- `__TABLE_ROWS__`: celdas de la tabla.
- `__TABLE_COLSPAN__`: cantidad de campos + 1 (columna Acciones).
- `__INDEX_UI_IMPORTS__`: imports UI adicionales de Index.
- `__INDEX_TYPE_IMPORT__`: import del tipo.
- `__INDEX_RELATION_IMPORTS__`: imports de tipos de relación.

## Reglas de reemplazo

- **Modo modal (< 4 campos):** si la especificación tiene 1, 2 o 3 campos editables, usá `page-index-modal.vue.tpl` + `form-modal.vue.tpl`. No generés `Create.vue` ni `Update.vue`, y el controlador/rutas solo exponen `index`, `store`, `update` y `destroy`. Con 4 o más campos usá `page-index.vue.tpl` + `page-create.vue.tpl` + `page-update.vue.tpl`.
- **Componentes de tabla siempre:** todo listado, en ambos modos, importa y usa `DataTablePagination` y `ButtonDeleteAction` desde `@/components/TableComponentes/`. Si el proyecto ya los tiene en otra carpeta, adaptá el import; si no existen, creá ambos componentes. No los omitas.
- **Botones:** todo `<Button>` y todo botón/enlace con apariencia de botón debe tener explícitamente `cursor-pointer` en su `class` (incluidos `ButtonDeleteAction`, paginación, modal, submit y cancelar). No confíes solo en el estilo base del componente `Button`.
- **`__CREATE_INERTIA_RENDER__`** se reemplaza por la llamada completa (solo modo página):
  ```php
  Inertia::render('PropertyType/Create')
  ```

  o, con relaciones:

  ```php
  Inertia::render('PropertyType/Create', [
      'propertyTypes' => PropertyType::query()->orderBy('name')->get(['id', 'name']),
  ])
  ```

  No dejes el token vacío ni elimines el `return`.

- **`__ROUTE_PARAM__`** debe ser el parámetro real que muestra `php artisan route:list`, sin llaves. Para `Route::resource('propertyTypes')` es `propertyType`; para `property-types` suele ser `property_type`. La variable del controlador puede seguir siendo `__MODEL_CAMEL__`: Laravel resuelve el binding por `Str::snake`.
- **`__ROUTE_NAME__`** incluye el prefijo del grupo. Si el grupo usa `->name('admin.')`, usá `admin.propertyTypes`.
- **`__ROUTE_IMPORT_PATH__`** incluye el prefijo de Wayfinder. Si la ruta se llama `admin.propertyTypes.index`, el import suele ser `@/routes/admin/propertyTypes`.
- **`__TABLE_COLSPAN__`** = cantidad de campos de la tabla + 1.
- **`__INITIAL_VALUES_FROM_PROPS__`** (FormModal) sigue el mismo criterio que Update, pero tolerando que el modelo sea `null`:

  ```ts
  name: props.propertyType?.name ?? '',
  active: props.propertyType?.active ?? false,
  property_type_id: String(props.propertyType?.property_type_id ?? ''),
  published_on: props.propertyType?.published_on?.slice(0, 10) ?? '',
  published_at: toDateTimeInput(props.propertyType?.published_at),
  ```

- **Opciones de relación en modo modal:** el controlador `index` devuelve las opciones de cada `foreignId` como props adicionales; `Index.vue` las declara en `__INDEX_PROPS_TYPE__` y las pasa al modal con `__MODAL_PROPS_PASS__` (por ejemplo `:property-types="props.propertyTypes"`). El FormModal las declara en `__CREATE_PROPS_TYPE__` y las usa en los selects.
- **Sin búsqueda:** en modo página eliminá `Search`, `Input`, `usePage`, `watch`, `search`, `applyFilters`, el input y el binding de filtros; en modo modal eliminá `Search`, `Input`, `watch`, `search`, `applyFilters`, el formulario de búsqueda y el uso de `filters.search` (podés dejar `filters` con `per_page` para la paginación). Pasá `:filters="{}"` si el componente lo requiere.
- **Iconos y UI:** reemplazá `__ICON_PACKAGE__` por el paquete real del proyecto (`@lucide/vue`, `lucide-vue-next`, etc.) y verificá que existan `InputError`, `Spinner`, `Card`, `Button`, `Input`, `Label`, `Table`, `Dialog`, `Select`, `Checkbox`, `Tooltip` y `Toaster`. `ButtonDeleteAction` y el FormModal usan `Dialog`; si falta, pedí aprobación para instalarlo (`npx shadcn-vue@latest add dialog`).
- **`per_page`:** `__PER_PAGE_VALUES__`, `__DEFAULT_PER_PAGE__` y `__PER_PAGE_OPTIONS__` deben coincidir entre el controlador, el componente de paginación y la especificación.
- **Request sin `unique`:** si no generás reglas `Rule::unique`, eliminá la línea `$model = $this->route('...');` del template del request.

Si un token queda vacío, eliminá la línea y el bloque que lo contiene, salvo `__CREATE_INERTIA_RENDER__`, que nunca debe quedar vacío.
