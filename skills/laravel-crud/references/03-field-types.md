# 03 — Tipos de campo y mapeos

Cada campo de la especificación se traduce a seis lugares:

1. Migración.
2. Reglas del Form Request.
3. Cast del modelo (si aplica).
4. Factory.
5. Tipo TypeScript.
6. Control de formulario Vue.

## Tabla maestra

| Tipo | Migración | Validación | Cast | Factory | TypeScript | Input |
| --- | --- | --- | --- | --- | --- | --- |
| `string` | `$table->string('name');` | `required`, `string`, `max:255` | — | `fake()->words(2, true)` | `string` | `<Input>` |
| `text` | `$table->text('body');` | `required`, `string` | — | `fake()->sentence()` | `string` | `<Textarea>` o `<Input>` |
| `longText` | `$table->longText('body');` | `required`, `string` | — | `fake()->paragraph()` | `string` | `<Textarea>` o `<Input>` |
| `integer` | `$table->integer('stock');` | `required`, `integer` | — | `fake()->numberBetween(1, 100)` | `number` | `<Input type="number">` |
| `decimal` | `$table->decimal('price', 12, 2);` | `required`, `numeric` | `float` | `fake()->randomFloat(2, 1, 1000)` | `number` | `<Input type="number" step="0.01">` |
| `boolean` | `$table->boolean('active')->default(false);` | `required`, `boolean` | `boolean` | `fake()->boolean()` | `boolean` | `<Checkbox>` |
| `date` | `$table->date('published_on');` | `required`, `date` | `date:Y-m-d` | `fake()->date()` | `string` | `<Input type="date">` |
| `datetime` | `$table->dateTime('published_at');` | `required`, `date` | `datetime` | `fake()->dateTime()` | `string` | `<Input type="datetime-local">` |
| `foreignId` | `$table->foreignId('x_id')->constrained('xs');` | `required`, `integer`, `exists:xs,id` | — | `X::factory()` | `number` | `<Select>` |

## Modificadores

### `nullable`

Migración:

```php
$table->string('subtitle')->nullable();
```

Validación:

```php
'subtitle' => ['nullable', 'string', 'max:255'],
```

TypeScript:

```ts
subtitle: string | null;
```

Formulario: mismo control, sin `required`. Para strings y fechas usá `''`; para booleanos usá `false`; para números nullable usá `null` o `''` con una transformación de yup (ver `05-frontend.md`).

### `unique`

Migración:

```php
$table->string('code')->unique();
```

Validación:

```php
use Illuminate\Validation\Rule;

'code' => [
    'required',
    'string',
    'max:255',
    Rule::unique('property_types', 'code')->ignore($propertyType),
],
```

Donde `$propertyType = $this->route('propertyType');`.

En el factory, usá un valor único:

```php
'code' => fake()->unique()->slug(),
```

En el tipo: `string`.

### `default`

Migración:

```php
$table->boolean('active')->default(true);
$table->string('status')->default('draft');
```

El factory puede seguir generando un valor, o respetar el default si no se especifica.

## Reglas de validación por tipo

### string

```php
'name' => ['required', 'string', 'max:255'],
```

Si el campo tiene un máximo distinto, usá ese máximo. Si es un slug, agregá `alpha_dash` solo si el proyecto lo usa.

### text / longText

```php
'body' => ['required', 'string'],
```

No agregues `max:255` a un texto largo.

### integer

```php
'stock' => ['required', 'integer'],
```

Si es un contador no negativo: `'min:0'`.

### decimal

```php
'price' => ['required', 'numeric'],
```

Si es dinero no negativo: `'min:0'`.

### boolean

```php
'active' => ['required', 'boolean'],
```

El formulario envía `true`/`false`. Si el checkbox no se envía, Laravel puede recibir el campo ausente; el formulario generado siempre lo envía con `v-model`.

### date / datetime

```php
'published_on' => ['required', 'date'],
'published_at' => ['required', 'date'],
```

No uses `'string'` para fechas: rompe la validación real y el formato.

### foreignId

```php
'property_type_id' => ['required', 'integer', 'exists:property_types,id'],
```

Si es nullable:

```php
'property_type_id' => ['nullable', 'integer', 'exists:property_types,id'],
```

## Casts del modelo

Agregá casts solo para los tipos que los necesitan:

```php
protected function casts(): array
{
    return [
        'active' => 'boolean',
        'price' => 'float',
        'published_on' => 'date:Y-m-d',
        'published_at' => 'datetime',
    ];
}
```

- `boolean`: evita que el JSON devuelva `0`/`1`.
- `float`: evita que un decimal vuelva como string y rompa TypeScript.
- `date:Y-m-d`: serializa una fecha pura como `YYYY-MM-DD`, sin hora ni zona horaria.
- `datetime`: serializa un ISO completo; en el frontend convertí a hora local.

No agregues casts para `string`, `text`, `integer` o `foreignId` salvo que el proyecto ya lo haga.

## Labels

Si la especificación no trae `label`, derivá uno legible:

```text
name             -> Nombre
property_type_id -> Tipo de propiedad
published_at     -> Publicado el
```

Para relaciones, el label debe describir la relación, no el `_id`:

```text
property_type_id -> Tipo de propiedad
```

Si el idioma de la UI es español, usá títulos naturales y capitalización de oración.

## Búsqueda

elegí columnas de texto reales:

- `name`, `title`, `code`, `email`, `slug`, `description`.
- No busques en `id`, `boolean`, `date`, `decimal` ni FKs.
- Si hay muchas columnas de texto, limitá a 1–3 para no generar consultas enormes.
- Si no hay columnas de texto, no generes búsqueda.

Snippet para varias columnas:

```php
$query->where(function ($query) use ($search) {
    $query->where('name', 'like', "%{$search}%")
        ->orWhere('code', 'like', "%{$search}%");
});
```

Para una sola columna:

```php
$query->where('name', 'like', "%{$search}%");
```

## Formatos en la tabla

| Tipo | Celda |
| --- | --- |
| string/text | `{{ item.name ?? '—' }}` |
| boolean | `{{ formatBoolean(item.active) }}` |
| date | `{{ formatDate(item.published_on) }}` |
| datetime | `{{ formatDateTime(item.published_at) }}` |
| decimal | `{{ formatNumber(item.price) }}` |
| foreignId | `{{ item.propertyType?.name ?? '—' }}` |

`formatDate`, `formatDateTime`, `formatNumber` y `formatBoolean` son helpers locales de la página, no utilidades globales inventadas.

## Criterio de cierre

Cada campo aparece en los seis lugares, con el mismo nombre `snake_case`, el tipo correcto y reglas coherentes entre backend y frontend.
