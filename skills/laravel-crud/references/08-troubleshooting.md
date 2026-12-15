# 08 — Troubleshooting

## Rutas

### `Route [propertytypes.index] not defined`

**Causa:** el nombre de ruta no coincide con el `route_key`.

**Solución:** ejecutá `php artisan route:list --name=propertyTypes` y usá el nombre real. Si la ruta se llama `propertyTypes.index`, los redirects y Wayfinder deben usar `propertyTypes`.

### `Route [admin.propertyTypes.index] not defined`

**Causa:** el grupo de rutas tiene prefijo de nombre y el controlador no lo incluye.

**Solución:** leé el grupo en `routes/web.php` y usá el nombre completo en `redirect()->route(...)`.

### 404 en `/{routeKey}/{id}`

**Causa:** se esperaba una página Show, pero la ruta se generó con `->except(['show'])`.

**Solución:** si no hay Show, es correcto. Si se necesita, agregá el método `show` y la página `Show.vue`, y quitá `except`.

### `Call to undefined method ...Controller::show()`

**Causa:** `Route::resource` incluye `show` por defecto y el controlador no lo implementa.

**Solución:** agregá `->except(['show'])` o implementá `show`.

### La ruta quedó fuera del middleware de auth

**Causa:** se agregó al final de `web.php`, después de cerrar el grupo.

**Solución:** mové el `Route::resource` dentro del grupo correcto.

## Nombres y tablas

### `SQLSTATE: no such table: propertytypes`

**Causa:** la tabla se generó con `strtolower($model).'s'` o `Str::plural` sin snake.

**Solución:** usá `Str::snake(Str::pluralStudly($model))` → `property_types`. Corregí migración, modelo (si tiene `$table`) y cualquier consulta.

### `SQLSTATE: no such table: categorys`

**Causa:** pluralización manual.

**Solución:** `Str::pluralStudly('Category')` → `Categories`; `Str::snake(...)` → `categories`.

### El modelo busca `property_types` pero la migración creó `propertytypes`

**Causa:** nombres inconsistentes entre migración y modelo.

**Solución:** unificá ambos con la fórmula y verificá con `php artisan migrate:status`.

### Colisión de migraciones

**Causa:** dos migraciones con el mismo timestamp.

**Solución:** renombrá una con un segundo distinto y verificá el orden de dependencias.

## Wayfinder

### `Failed to resolve import "@/routes/propertytypes"`

**Causa:** casing incorrecto o Wayfinder no se regeneró.

**Solución:** ejecutá `php artisan wayfinder:generate --no-interaction` (con `--with-form` si el proyecto usa `.form()`), listá `resources/js/routes/` y usá el nombre exacto (`propertyTypes`).

### `Property 'index' does not exist on type ...`

**Causa:** el import es named en vez de default, o el módulo no tiene default export.

**Solución:** usá `import propertyTypeRoutes from '@/routes/propertyTypes'` o importá las funciones nombradas:

```ts
import { index, create, store, edit, update, destroy } from '@/routes/propertyTypes';
```

### El import funciona en Windows/macOS pero falla en Linux/servidores

**Causa:** el sistema de archivos de Windows/macOS suele ser case-insensitive; Linux y la mayoría de los servidores no.

**Solución:** usá el casing exacto de la carpeta generada. No confíes en que “funciona localmente”.

### `Property 'form' does not exist` / `.form is not a function`

**Causa:** regeneraste Wayfinder sin `--with-form` y se perdieron las variantes de formulario.

**Solución:** ejecutá `php artisan wayfinder:generate --with-form --no-interaction` o dejá que el plugin de Vite regenere.

## Formularios y validación

### `The name field is required` aunque el formulario tiene valor

**Causa:** el formulario envía `camelCase` (`firstName`) y el backend valida `snake_case` (`first_name`).

**Solución:** las claves del `useForm`, `initialValues`, `defineField` y el payload deben ser `snake_case`. Solo la variable local puede ser camelCase:

```ts
const [firstName] = defineField('first_name');
```

### El checkbox booleano no se guarda

**Causa:** el campo no se envía cuando está desmarcado, o el backend lo trata como string.

**Solución:** usá `v-model` con un booleano, `required|boolean` en el request y cast `boolean` en el modelo.

### El select envía `"1"` y el backend espera integer

**Causa:** shadcn `Select` usa strings.

**Solución:** el request con `integer` acepta strings numéricos; si el proyecto es estricto, convertí en el controlador o usá un cast. No cambies el tipo de la columna.

### `datetime-local` no muestra el valor en Edit

**Causa:** el backend devuelve un ISO completo (`2026-01-01T10:00:00.000000Z`) y el input espera `YYYY-MM-DDTHH:mm`.

**Solución:**

```ts
const toDateTimeInput = (value?: string | null): string => {
    if (!value) return '';
    const date = new Date(value);
    if (Number.isNaN(date.getTime())) return '';
    const local = new Date(date.getTime() - date.getTimezoneOffset() * 60000);
    return local.toISOString().slice(0, 16);
};

published_at: toDateTimeInput(props.property.published_at),
```

No uses `slice(0, 16)` directo sobre el ISO UTC: muestra otra hora y al guardar desplaza el valor.

### `<Input type="date">` aparece vacío en Edit

**Causa:** el backend devuelve un ISO completo o un datetime y el input espera `YYYY-MM-DD`.

**Solución:**

```ts
published_on: props.property.published_on?.slice(0, 10) ?? '',
```

Para fechas puras, casteá en el modelo con `date:Y-m-d` para que el JSON ya venga como `YYYY-MM-DD`.

### Error de validación de fecha

**Causa:** se validó como `string` en vez de `date`.

**Solución:** usá `'date'` en el request.

### Unique falla al editar el mismo registro

**Causa:** falta `->ignore($model)`.

**Solución:**

```php
Rule::unique('property_types', 'code')->ignore($propertyType)
```

Si la ruta usa kebab-case, el parámetro es `property_type` y el request debe hacer `$this->route('property_type')`.

## Relaciones

### La tabla muestra `—` en la relación

**Causa:** falta eager loading, el nombre de la relación no coincide o no hay registro relacionado. Sin `with()`, Eloquent hace lazy loading (N+1) por cada fila.

**Solución:** agregá `->with('propertyType')` en el index y verificá el método `propertyType()` en el modelo. La clave del JSON es el nombre del método (`propertyType`, camelCase).

### `SQLSTATE: foreign key constraint fails` al crear

**Causa:** el ID enviado no existe o la tabla relacionada está vacía.

**Solución:** verificá el `exists` del request, el valor del select y que el seeder de la relación se haya ejecutado.

### `SQLSTATE: foreign key constraint fails` al eliminar

**Causa:** la FK es restrictiva y el registro tiene hijos.

**Solución:** capturá `QueryException` y devolvé un error legible, o cambiá la política de borrado si el negocio lo permite.

## Frontend

### `Failed to resolve import "@/components/ui/table"`

**Causa:** el componente shadcn no está instalado.

**Solución:** pedí aprobación y ejecutá:

```bash
npx shadcn-vue@latest add table
```

O usá un fallback nativo si el proyecto no usa shadcn.

### `Failed to resolve import "@/components/..."`

**Causa:** casing incorrecto (`Components` vs `components`) o el componente no existe.

**Solución:** verificá la carpeta real y el alias `@`.

### `vue-tsc` marca props inexistentes

**Causa:** la página declara props que el controlador no envía, o viceversa.

**Solución:** alineá `Inertia::render(..., [...])` con `defineProps<{...}>()`.

### El toast de éxito aparece dos veces

**Causa:** el backend usa flash global y la página/`FormModal`/`ButtonDeleteAction` también muestra un toast local.

**Solución:** elegí un solo mecanismo. Si existe `initializeFlashToast`, quitá los `toast` locales de éxito de `FormModal`, `ButtonDeleteAction` y páginas, y dejá el flash del backend.

### `Failed to resolve import "@/components/ui/dialog"`

**Causa:** falta el componente `Dialog` de shadcn-vue, necesario para el `FormModal` y `ButtonDeleteAction`.

**Solución:** pedí aprobación y ejecutá:

```bash
npx shadcn-vue@latest add dialog
```

### El modal no se abre o se muestra vacío en edición

**Causa:** `Index.vue` no está pasando el item editado o el modal no está vinculado con `v-model:open`.

**Solución:** verificá:

```vue
<PropertyTypeFormModal
    v-model:open="formModalOpen"
    :property-type="editingItem"
/>
```

`editingItem` debe ser `null` para crear y el registro completo para editar. El modal debe declarar `open: boolean` y `propertyType: PropertyType | null` y emitir `update:open`.

### El modal conserva los datos del registro anterior o no se resetea

**Causa:** falta el `watch` sobre `props.open` con `resetForm`.

**Solución:** al abrir el modal, ejecutá:

```ts
watch(
    () => props.open,
    (open) => {
        if (open) {
            resetForm({ values: getInitialValues() });
            setErrors({});
        }
    },
);
```

`getInitialValues()` debe usar `props.propertyType?.campo ?? default` para tolerar creación (`null`) y edición.

### 404 en `/operationTypes/create` o `/operationTypes/{id}/edit`

**Causa:** es un CRUD en **modo modal (<4 campos)**; esas rutas no existen a propósito.

**Solución:** no agregues `create`/`edit` al controlador ni `Create.vue`/`Update.vue`. El alta y la edición se abren desde los botones del `Index.vue` en un `FormModal` con `Dialog`. La ruta debe usar `->only(['index', 'store', 'update', 'destroy'])`.

### Falta `ButtonDeleteAction` o `DataTablePagination`

**Causa:** no se crearon/reutilizaron los componentes compartidos.

**Solución:** creá ambos en `resources/js/components/TableComponentes/` usando las plantillas, o importá los existentes del proyecto. El `Index.vue` debe importar y renderizar los dos; `ButtonDeleteAction` recibe `:url="route.destroy.url(item.id)"`, `title` y `description`.

### Botones sin `cursor-pointer`

**Causa:** se confió solo en el estilo base del componente `Button` o se olvidaron los botones del modal, la paginación o `ButtonDeleteAction`.

**Solución:** agregá `cursor-pointer` explícito a cada `<Button>` y a los enlaces con apariencia de botón. Revisá con:

```bash
grep -rn "<Button" resources/js/pages resources/js/components | grep -v "cursor-pointer"
```

### El sidebar no muestra el CRUD

**Causa:** falta la entrada o el import del route helper.

**Solución:** agregá la entrada en el array real de navegación y verificá que el icono exista.

## Calidad

### Pint reformatea archivos no relacionados

**Causa:** ejecutaste Pint sobre todo el proyecto.

**Solución:** usá `vendor/bin/pint --dirty` o formateá solo los archivos del CRUD.

### PHPStan falla por tipos de relación

**Causa:** falta el tipo de retorno o el `@property` del modelo.

**Solución:** tipá la relación (`BelongsTo`, `HasMany`) y, si el proyecto usa generics, seguí su patrón.

### El build falla solo en producción

**Causa:** casing de imports, variables de entorno o componentes no incluidos.

**Solución:** reproducí con `npm run build` y corregí el import exacto. No agregues `// @ts-ignore`.
