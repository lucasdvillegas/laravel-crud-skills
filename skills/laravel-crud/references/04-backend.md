# 04 — Backend

Orden de generación: migración → modelo → factory → seeder → request → controlador → rutas.

## Migración

Archivo:

```text
database/migrations/{YYYY_MM_DD_HHMMSS}_create_{table}_table.php
```

Antes de crearlo, verificá que no exista otra migración para la misma tabla. Si el timestamp colisiona con otro archivo, usá el siguiente segundo.

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('property_types', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('code')->unique();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('property_types');
    }
};
```

Reglas:

- `$table->id()` y `$table->timestamps()` siempre.
- `string` sin longitud explícita usa 255.
- `decimal('price', 12, 2)` para dinero; no uses `float`.
- `boolean` con `->default(false)` si el negocio lo permite.
- `nullable()` solo si la especificación lo indica.
- `unique()` para campos únicos.
- FKs con `constrained()`:

```php
$table->foreignId('property_type_id')
    ->constrained('property_types')
    ->cascadeOnDelete();
```

Si la relación no debe borrar en cascada, usá `restrictOnDelete()` o `nullOnDelete()` según el negocio. Si el proyecto ya tiene un patrón, seguilo.

## Modelo

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class PropertyType extends Model
{
    /** @use HasFactory<\Database\Factories\PropertyTypeFactory> */
    use HasFactory;

    protected $fillable = [
        'name',
        'code',
    ];
}
```

Si el modelo tiene relaciones, agregá solo las que existan y se usen:

```php
use Illuminate\Database\Eloquent\Relations\BelongsTo;

public function propertyType(): BelongsTo
{
    return $this->belongsTo(PropertyType::class);
}
```

No agregues relaciones inversas (`hasMany`) “por completitud”: si el modelo relacionado no existe todavía, PHPStan y el autoload fallan.

Si el modelo tiene `boolean`, `decimal`, `date` o `datetime`, agregá `casts()`:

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

Reglas:

- `$fillable` con todos los campos editables, en `snake_case`.
- `casts()` solo para boolean, decimal, date y datetime.
- Relaciones tipadas.
- `$table` explícito solo si la tabla real no coincide con la convención. Con `Str::snake(Str::pluralStudly())` no debería hacer falta.
- No agregues lógica de negocio en el scaffold. Si el proyecto usa acciones/servicios, dejá el modelo limpio.

## Factory

```php
<?php

namespace Database\Factories;

use App\Models\PropertyType;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<PropertyType>
 */
class PropertyTypeFactory extends Factory
{
    public function definition(): array
    {
        return [
            'name' => fake()->words(2, true),
            'code' => fake()->unique()->slug(),
        ];
    }
}
```

Con relación:

```php
use App\Models\PropertyType;

return [
    'title' => fake()->sentence(4),
    'property_type_id' => PropertyType::factory(),
];
```

Para emails:

```php
'email' => fake()->unique()->safeEmail(),
```

## Seeder

```php
<?php

namespace Database\Seeders;

use App\Models\PropertyType;
use Illuminate\Database\Seeder;

class PropertyTypeSeeder extends Seeder
{
    public function run(): void
    {
        PropertyType::factory(10)->create();
    }
}
```

Si el proyecto usa seeders con datos reales, preguntá si querés datos de ejemplo o solo la estructura. No ejecutes el seeder sin confirmación si la base no es local/testing.

## Form Request

```php
<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class PropertyTypeRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        $propertyType = $this->route('propertyType');

        return [
            'name' => [
                'required',
                'string',
                'max:255',
            ],

            'code' => [
                'required',
                'string',
                'max:255',
                Rule::unique('property_types', 'code')->ignore($propertyType),
            ],
        ];
    }
}
```

Reglas:

- `authorize()` devuelve `true` salvo que el proyecto use policies y el usuario pida autorización.
- `$this->route('{routeParam}')` debe coincidir con el parámetro real de la ruta. Para `property-types` es `property_type`; para `propertyTypes` es `propertyType`.
- En store, `$this->route(...)` es `null`; `Rule::unique(...)->ignore(null)` no ignora nada, que es lo correcto.
- Importá `Rule` solo si hay reglas unique.
- Si no hay unique, eliminá la línea `$propertyType = $this->route(...);`.
- No uses `$this->input()` para validar; usá `$request->validated()` en el controlador.

## Controlador

### Index con búsqueda y paginación

```php
<?php

namespace App\Http\Controllers;

use App\Http\Requests\PropertyTypeRequest;
use App\Models\PropertyType;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class PropertyTypeController extends Controller
{
    public function index(Request $request): Response
    {
        $search = trim((string) $request->string('search'));
        $perPage = (int) $request->integer('per_page', 10);
        $perPage = in_array($perPage, [10, 15, 20], true) ? $perPage : 10;

        $propertyTypes = PropertyType::query()
            ->when($search !== '', function ($query) use ($search) {
                $query->where(function ($query) use ($search) {
                    $query->where('name', 'like', "%{$search}%")
                        ->orWhere('code', 'like', "%{$search}%");
                });
            })
            ->latest()
            ->paginate($perPage)
            ->withQueryString();

        return Inertia::render('PropertyType/Index', [
            'propertyTypes' => $propertyTypes,
            'filters' => [
                'search' => $search,
            ],
        ]);
    }
```

Notas:

- Si no hay búsqueda, eliminá el `when` y el `filters` (o pasá `filters: ['search' => '']` si la página lo espera).
- Si hay relaciones, agregá `->with('propertyType')` antes de `paginate`.
- `withQueryString()` conserva los filtros en los links de paginación.
- Los valores de `per_page` deben coincidir con los del componente de paginación.

### Create y Edit con opciones de selects

```php
    public function create(): Response
    {
        return Inertia::render('PropertyType/Create');
    }

    public function edit(PropertyType $propertyType): Response
    {
        return Inertia::render('PropertyType/Update', [
            'propertyType' => $propertyType,
        ]);
    }
```

Si el modelo tiene relaciones `belongsTo`, agregá las opciones del select en ambas respuestas:

```php
    public function create(): Response
    {
        return Inertia::render('Property/Create', [
            'propertyTypes' => PropertyType::query()
                ->orderBy('name')
                ->get(['id', 'name']),
        ]);
    }

    public function edit(Property $property): Response
    {
        return Inertia::render('Property/Update', [
            'property' => $property,
            'propertyTypes' => PropertyType::query()
                ->orderBy('name')
                ->get(['id', 'name']),
        ]);
    }
```

- Pasá solo las columnas necesarias (`id` y la columna visible).
- Si la relación usa `code` en vez de `id`, ajustá la validación `exists` y el valor del select.
- Si no hay relaciones, no agregues props vacías.

### Store, Update y Destroy

```php
    public function store(PropertyTypeRequest $request): RedirectResponse
    {
        PropertyType::create($request->validated());

        return redirect()->route('propertyTypes.index');
    }

    public function update(PropertyTypeRequest $request, PropertyType $propertyType): RedirectResponse
    {
        $propertyType->update($request->validated());

        return redirect()->route('propertyTypes.index');
    }

    public function destroy(PropertyType $propertyType): RedirectResponse
    {
        try {
            $propertyType->delete();
        } catch (\Illuminate\Database\QueryException) {
            return back()->withErrors([
                'error' => 'No se puede eliminar porque tiene registros relacionados.',
            ]);
        }

        return redirect()->route('propertyTypes.index');
    }
}
```

- Si el proyecto usa flash (`->with('success', ...)`), seguí ese patrón.
- No agregues `show` si la ruta lo excluye.
- Si el proyecto usa transacciones para operaciones compuestas, respetalo.

## Rutas

Leé `routes/web.php` y ubicá el grupo correcto:

```php
Route::middleware(['auth', 'verified'])->group(function () {
    Route::inertia('dashboard', 'Dashboard')->name('dashboard');

    // ...
    Route::resource('propertyTypes', PropertyTypeController::class)->except(['show']);
});
```

Si el grupo usa prefijo de nombre, los redirects y el import de Wayfinder lo incluyen:

```php
Route::middleware(['auth', 'verified'])->name('admin.')->group(function () {
    Route::resource('propertyTypes', PropertyTypeController::class)->except(['show']);
});
```

- Redirect: `redirect()->route('admin.propertyTypes.index')`.
- Wayfinder: `@/routes/admin/propertyTypes`.
- Template: `__ROUTE_NAME__ = admin.propertyTypes` y `__ROUTE_IMPORT_PATH__ = @/routes/admin/propertyTypes`.

Reglas:

1. Agregá el `use App\Http\Controllers\PropertyTypeController;` junto a los imports existentes.
2. Insertá el resource dentro del mismo grupo/middleware que los CRUDs existentes.
3. Si no hay CRUDs, ubicá la ruta donde el proyecto registra las pantallas autenticadas; si no está claro, preguntá.
4. No la agregues después de `require` si eso la deja fuera del grupo.
5. Evitá duplicados: si `Route::resource('propertyTypes'` ya existe, no la repitas.
6. Usá `->except(['show'])` salvo que exista método `show` y página Show.
7. Si el grupo tiene prefijo de nombre, no lo olvides en los redirects.

## Orden de imports

En el controlador, el orden típico del proyecto es:

```php
use App\Http\Requests\PropertyTypeRequest;
use App\Models\PropertyType;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;
```

Mantené el orden que use el proyecto (Pint puede reordenar).

## Criterio de cierre

- La migración corre sin errores.
- El modelo tiene `$fillable`, casts y relaciones.
- El request valida todos los campos y unique en update.
- El controlador tiene index/create/store/edit/update/destroy.
- `route:list` muestra las rutas esperadas y los parámetros coinciden con los métodos.
