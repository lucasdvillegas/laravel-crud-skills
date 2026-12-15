# 06 — Relaciones y selects

El scaffold soporta relaciones `belongsTo` mediante `foreignId` + select. Las relaciones `hasMany`/`belongsToMany` se agregan solo si el usuario las pide; no las inventes.

## Especificación

```yaml
fields:
  - name: property_type_id
    type: foreignId
    related: PropertyType
    label: Tipo de propiedad
    nullable: false
    on_delete: cascade   # cascade | restrict | null
    display: name        # columna visible en el select y la tabla
```

Reglas:

- `related` es el nombre Studly del modelo relacionado.
- El método de relación suele ser `Str::camel($related)` (`PropertyType` → `propertyType`); si el modelo ya usa otro nombre, usá ese.
- `display` debe ser una columna real (`name`, `title`, `code`). Si no sabés, leé el modelo/migración.
- No derives la tabla del nombre del campo sin verificar; usá el modelo relacionado.
- Si la relación es opcional, `nullable: true` y `on_delete: null`.

## Patrón por defecto: FK a `id`

Este es el patrón recomendado y el que usa el scaffold por defecto.

### Migración

```php
$table->foreignId('property_type_id')
    ->constrained('property_types')
    ->cascadeOnDelete();
```

Opciones:

```php
->restrictOnDelete();   // impide borrar el padre
->nullOnDelete();       // pone null; requiere ->nullable()
```

Si la tabla relacionada no sigue la convención:

```php
->constrained('custom_table');
```

**No uses `foreignId('property_type_id')->constrained('property_types', 'code')`**: `foreignId` crea un entero y `code` suele ser string; la FK falla por tipo. Si necesitás una FK a `code`, mirá la sección “FK real a code”.

Si el modelo relacionado no tiene factory, no uses `Related::factory()` en la factory del hijo: creá primero la factory del relacionado o usá un ID existente.

### Modelo

```php
use Illuminate\Database\Eloquent\Relations\BelongsTo;

public function propertyType(): BelongsTo
{
    return $this->belongsTo(PropertyType::class);
}
```

El nombre de la relación (`propertyType`) es el que Eloquent serializa en el JSON: no lo cambies a `property_type` en el frontend.

Si la FK no sigue la convención:

```php
return $this->belongsTo(PropertyType::class, 'type_id', 'id');
```

Agregá la relación inversa solo si el usuario la necesita o si el CRUD la usa:

```php
public function properties(): HasMany
{
    return $this->hasMany(Property::class);
}
```

No agregues relaciones inversas “por completitud” si no se van a usar.

### Form Request

```php
'property_type_id' => [
    'required',
    'integer',
    'exists:property_types,id',
],
```

Si es nullable:

```php
'property_type_id' => ['nullable', 'integer', 'exists:property_types,id'],
```

No uses `exists` sin tabla/columna explícitas si el proyecto tiene nombres custom.

### Controlador

#### Index

```php
$properties = Property::query()
    ->with('propertyType')
    ->when($search !== '', function ($query) use ($search) {
        $query->where('title', 'like', "%{$search}%");
    })
    ->latest()
    ->paginate($perPage)
    ->withQueryString();
```

Sin `with()`, Eloquent hace lazy loading (N+1); la relación puede ser `null` si no hay registro relacionado o si el proyecto deshabilita lazy loading.

#### Create / Edit (solo modo página)

En modo página (4 o más campos):

```php
'propertyTypes' => PropertyType::query()
    ->orderBy('name')
    ->get(['id', 'name']),
```

Si el display es `code`:

```php
->get(['id', 'code'])
```

El nombre de la prop (`propertyTypes`) debe coincidir con la que declara la página.

#### Modo modal (<4 campos)

En modo modal no existen `create()`/`edit()` ni `Create.vue`/`Update.vue`. Las opciones del select se devuelven en el `index` y se pasan al modal a través de `Index.vue`:

```php
return Inertia::render('Property/Index', [
    'properties' => $properties,
    'filters' => [
        'search' => $search,
        'per_page' => $perPage,
    ],
    'propertyTypes' => PropertyType::query()
        ->orderBy('name')
        ->get(['id', 'name']),
]);
```

En `Index.vue` declarás la prop (`propertyTypes: Array<{ id: number; name: string }>;`) y la pasás al modal:

```vue
<PropertyFormModal
    v-model:open="formModalOpen"
    :property="editingItem"
    :property-types="props.propertyTypes"
/>
```

El `FormModal` declara la misma prop y la usa en el `<Select>`. Si el CRUD tiene menos de 4 campos y no tiene relaciones, no agregues props de opciones.

#### Store / Update

`$request->validated()` ya incluye la FK. No la asignes a mano:

```php
Property::create($request->validated());
$property->update($request->validated());
```

### Tipo TypeScript

```ts
import type { PropertyType } from './propertyType';

export interface Property {
    id: number;
    property_type_id: number;
    propertyType?: PropertyType;
    // ...
}
```

Si la FK es nullable:

```ts
property_type_id: number | null;
propertyType?: PropertyType | null;
```

La FK (`property_type_id`) va en snake_case; la relación (`propertyType`) en camelCase, igual que el método del modelo.

### Formulario

```ts
const props = defineProps<{
    propertyTypes: Array<{ id: number; name: string }>;
}>();

const [propertyTypeId] = defineField('property_type_id');
```

```vue
<Select v-model="propertyTypeId">
    <SelectTrigger id="property_type_id">
        <SelectValue placeholder="Seleccionar tipo" />
    </SelectTrigger>
    <SelectContent>
        <SelectItem
            v-for="option in props.propertyTypes"
            :key="option.id"
            :value="String(option.id)"
        >
            {{ option.name }}
        </SelectItem>
    </SelectContent>
</Select>
```

En Update:

```ts
initialValues: {
    property_type_id: String(props.property.property_type_id ?? ''),
}
```

En Create:

```ts
initialValues: {
    property_type_id: '',
}
```

### Tabla Index

```vue
<TableCell class="px-4 py-2">
    {{ item.propertyType?.name ?? '—' }}
</TableCell>
```

## FK real a `code`

Si la tabla relacionada usa `code` como clave y querés una FK real a esa columna, **no uses `foreignId`**. Usá una columna string y una FK explícita.

### Migración

```php
$table->string('property_type_code');
$table->foreign('property_type_code')
    ->references('code')
    ->on('property_types');
```

La columna `code` del padre debe ser única (índice único).

### Modelo

```php
public function propertyType(): BelongsTo
{
    return $this->belongsTo(PropertyType::class, 'property_type_code', 'code');
}
```

Agregá `property_type_code` al `$fillable`.

### Form Request

```php
'property_type_code' => [
    'required',
    'string',
    'exists:property_types,code',
],
```

### Tipo TypeScript

```ts
property_type_code: string;
propertyType?: PropertyType;
```

### Formulario

```ts
const [propertyTypeCode] = defineField('property_type_code');
```

```vue
<Select v-model="propertyTypeCode">
    <SelectTrigger id="property_type_code">
        <SelectValue placeholder="Seleccionar tipo" />
    </SelectTrigger>
    <SelectContent>
        <SelectItem
            v-for="option in props.propertyTypes"
            :key="option.code"
            :value="option.code"
        >
            {{ option.name }}
        </SelectItem>
    </SelectContent>
</Select>
```

Opciones en Create/Edit:

```php
->get(['code', 'name'])
```

Initial value en Update:

```ts
property_type_code: props.property.property_type_code,
```

No mezcles los dos patrones: o guardás `property_type_id` (integer) o `property_type_code` (string), no ambos con el mismo select.

## Borrado con FK restrictiva

Si la FK usa `restrictOnDelete()`, el `destroy` puede lanzar `QueryException`. Manejalo:

```php
use Illuminate\Database\QueryException;

try {
    $property->delete();
} catch (QueryException) {
    return back()->withErrors([
        'error' => 'No se puede eliminar porque tiene registros relacionados.',
    ]);
}
```

El frontend recibe el error en `onError` y puede mostrar un toast. Si el proyecto usa flash, usá `->with('error', ...)`.

## Relaciones muchos-a-muchos o hasMany

No forman parte del scaffold por defecto. Si el usuario las pide:

- Migración pivote o FK en el hijo.
- Método tipado en ambos modelos.
- Validación de array (`array`, `min:1`, `exists`).
- Sincronización en una transacción.
- Formulario con checkboxes o selector múltiple.
- Página de detalle o sección expandible en Index.

Antes de implementarlas, leé cómo el proyecto ya maneja relaciones complejas y seguí ese patrón. No inventes una arquitectura nueva.

## Criterio de cierre

- La FK existe con el tipo correcto y la acción de borrado elegida.
- El modelo tiene la relación tipada.
- El request valida `exists`.
- El controlador carga la relación con `with`.
- El select muestra la columna correcta.
- La tabla no muestra `null` por falta de eager loading.
