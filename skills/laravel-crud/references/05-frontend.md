# 05 — Frontend

Antes de escribir, confirmá en el Project Profile:

- `pagesRoot`: `resources/js/pages` o `resources/js/Pages`.
- `componentsRoot`: `resources/js/components` o `resources/js/Components`.
- `typesRoot`: `resources/js/types`.
- Alias `@`.
- Paquete de iconos.
- Librería de formularios.
- Notificaciones.
- Componentes UI disponibles.

## Dependencias de frontend

Si faltan y el usuario aprueba:

```bash
npm install vee-validate yup vue-sonner
npx shadcn-vue@latest add table dialog tooltip select
```

Agregá `checkbox` y `textarea` solo si los campos los necesitan:

```bash
npx shadcn-vue@latest add checkbox textarea
```

Verificá que el layout monte `<Toaster />` de `vue-sonner`. Si el proyecto usa otro sistema de notificaciones, adaptá o quitá los `toast`.

Verificá también que existan `InputError.vue`, `Spinner`, `Card`, `Button`, `Input`, `Label`, `Table`, `Dialog`, `Select`, `Checkbox` y `Tooltip`. Si falta alguno, adaptá o pedí aprobación antes de instalarlo. Reemplazá `@lucide/vue` por el paquete de iconos real.

No instales dependencias sin aprobación. Si no se pueden instalar, usá el fallback de `useForm` de Inertia y componentes nativos.

Si el proyecto no usa shadcn-vue, reemplazá `Card`, `Table`, `Dialog`, `Select`, `Checkbox`, `Button`, `Input` y `Label` por HTML + Tailwind nativo. No importes componentes que no existen.

## Modo de UI: modal o páginas

- **Menos de 4 campos editables (1, 2 o 3):** usar `Index.vue` + `{Model}FormModal.vue` con `Dialog`. No crear `Create.vue` ni `Update.vue`; el modal se encarga de crear y editar.
- **4 o más campos:** usar `Index.vue` + `Create.vue` + `Update.vue`.

En ambos modos el listado siempre importa y usa:

- `TableComponentes/DataTablePagination.vue`
- `TableComponentes/ButtonDeleteAction.vue`

## Archivos

**Modo modal (<4 campos):**

```text
{typesRoot}/{type_file}.ts
{pagesRoot}/{Model}/Index.vue
{componentsRoot}/{Model}/{Model}FormModal.vue
```

**Modo página (>=4 campos):**

```text
{typesRoot}/{type_file}.ts
{pagesRoot}/{Model}/Index.vue
{pagesRoot}/{Model}/Create.vue
{pagesRoot}/{Model}/Update.vue
```

**Siempre, en ambos modos:**

```text
{componentsRoot}/TableComponentes/DataTablePagination.vue
{componentsRoot}/TableComponentes/ButtonDeleteAction.vue
```

Si los componentes de tabla ya existen en el proyecto, usalos tal cual (aunque estén en otra carpeta como `components/`). Si no existen, crealos en `TableComponentes/`.

## Tipo TypeScript

```ts
import type { PropertyType } from './propertyType';

export interface Property {
    id: number;
    title: string;
    description: string;
    property_type_id: number;
    propertyType?: PropertyType;
    price: number;
    active: boolean;
    published_at: string | null;
    created_at: string;
    updated_at: string;
}
```

Reglas:

- Los campos de la base van en `snake_case`.
- Las relaciones `belongsTo` van como propiedad opcional en camelCase (`propertyType?`), porque Eloquent serializa el nombre del método. La FK (`property_type_id`) va en snake_case.
- `decimal` casteado a `float` → `number`.
- `date` → `string` (`YYYY-MM-DD`); `datetime` → `string` (ISO).
- `nullable` → `| null`.
- Importá tipos de relaciones con `import type`.
- Si el proyecto usa UUID/ULID, `id` y las FKs son `string`; verificalo en las migraciones antes de tipar.

## Index.vue

Estructura recomendada:

```vue
<script setup lang="ts">
import { Head, Link, router, usePage } from '@inertiajs/vue3';
import { Pencil, Plus, Search } from '@lucide/vue';
import { ref, watch } from 'vue';

import ButtonDeleteAction from '@/components/TableComponentes/ButtonDeleteAction.vue';
import DataTablePagination from '@/components/TableComponentes/DataTablePagination.vue';
import { Input } from '@/components/ui/input';
import {
    Table,
    TableBody,
    TableCell,
    TableHead,
    TableHeader,
    TableRow,
} from '@/components/ui/table';

import propertyTypeRoutes from '@/routes/propertyTypes';
import type { PropertyType } from '@/types/propertyType';

defineOptions({
    layout: {
        breadcrumbs: [
            {
                title: 'Tipos de propiedad',
                href: propertyTypeRoutes.index(),
            },
        ],
    },
});

const props = defineProps<{
    propertyTypes: {
        data: PropertyType[];
        current_page: number;
        last_page: number;
        per_page: number;
        total: number;
        from: number | null;
        to: number | null;
    };
}>();

const page = usePage();

const search = ref<string>((page.props.filters as any)?.search ?? '');

watch(
    () => page.props.filters,
    (filters: any) => {
        search.value = filters?.search ?? '';
    },
);

const applyFilters = () => {
    router.get(
        propertyTypeRoutes.index.url(),
        {
            search: search.value || undefined,
            page: 1,
            per_page: props.propertyTypes.per_page,
        },
        {
            preserveScroll: true,
            preserveState: true,
            replace: true,
        },
    );
};

const deleteDescription = (): string => {
    return 'Se eliminará el registro seleccionado. Esta acción no se puede deshacer.';
};

const formatDate = (value?: string | null): string => {
    if (!value) return '—';
    const date = new Date(`${value.slice(0, 10)}T00:00:00`);
    return Number.isNaN(date.getTime())
        ? '—'
        : new Intl.DateTimeFormat('es-AR').format(date);
};

const formatDateTime = (value?: string | null): string => {
    if (!value) return '—';
    const date = new Date(value);
    return Number.isNaN(date.getTime())
        ? '—'
        : new Intl.DateTimeFormat('es-AR', {
              dateStyle: 'short',
              timeStyle: 'short',
          }).format(date);
};

const formatNumber = (value?: number | string | null): string => {
    if (value === null || value === undefined || value === '') return '—';
    const number = typeof value === 'string' ? Number(value) : value;
    if (Number.isNaN(number)) return '—';
    return new Intl.NumberFormat('es-AR', { maximumFractionDigits: 2 }).format(number);
};

const formatBoolean = (value?: boolean | null): string => {
    if (value === null || value === undefined) return '—';
    return value ? 'Sí' : 'No';
};
</script>

<template>
    <Head title="Tipos de propiedad" />

    <div class="flex h-full flex-1 flex-col gap-4 rounded-xl p-4">
        <div class="rounded-xl border p-4">
            <div class="mb-4 flex items-center justify-between gap-2">
                <Link
                    :href="propertyTypeRoutes.create()"
                    class="flex cursor-pointer items-center gap-2 rounded-md bg-primary px-4 py-2 text-sm text-primary-foreground hover:bg-primary/90"
                >
                    <Plus class="h-4 w-4" />
                    Crear tipo de propiedad
                </Link>

                <div class="relative w-[240px]">
                    <Search class="absolute top-1/2 left-2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
                    <Input
                        v-model="search"
                        placeholder="Buscar por nombre o código"
                        class="pl-8"
                        @input="applyFilters()"
                    />
                </div>
            </div>

            <Table>
                <TableHeader>
                    <TableRow>
                        <TableHead class="px-4 py-2">Nombre</TableHead>
                        <TableHead class="px-4 py-2">Código</TableHead>
                        <TableHead class="pr-4 text-right">Acciones</TableHead>
                    </TableRow>
                </TableHeader>

                <TableBody>
                    <TableRow v-for="item in props.propertyTypes.data" :key="item.id">
                        <TableCell class="px-4 py-2">{{ item.name }}</TableCell>
                        <TableCell class="px-4 py-2">{{ item.code }}</TableCell>
                        <TableCell>
                            <div class="flex justify-end gap-2 pr-2">
                                <Link
                                    :href="propertyTypeRoutes.edit(item.id)"
                                    class="cursor-pointer text-blue-500 transition hover:text-blue-700"
                                    aria-label="Editar"
                                >
                                    <Pencil class="h-5 w-5" />
                                </Link>

                                <ButtonDeleteAction
                                    :url="propertyTypeRoutes.destroy.url(item.id)"
                                    title="¿Eliminar tipo de propiedad?"
                                    :description="deleteDescription()"
                                />
                            </div>
                        </TableCell>
                    </TableRow>

                    <TableRow v-if="!props.propertyTypes.data.length">
                        <TableCell :colspan="3" class="px-4 py-8 text-center text-muted-foreground">
                            No hay registros.
                        </TableCell>
                    </TableRow>
                </TableBody>
            </Table>

            <DataTablePagination
                :pagination="props.propertyTypes"
                :route="propertyTypeRoutes.index.url()"
                :filters="{
                    search,
                    per_page: props.propertyTypes.per_page,
                }"
            />
        </div>
    </div>
</template>
```

`preserveState: true` evita que el input pierda foco en Inertia 3. Si querés evitar una request por tecla, agregá debounce o dispará la búsqueda con Enter.

Reglas:

- Si no hay búsqueda, eliminá el input, `search`, `applyFilters`, `watch`, `usePage` y los imports `Search` e `Input`; pasá `:filters="{}"` o solo `per_page` si el componente lo requiere.
- **Siempre** usá `DataTablePagination` y `ButtonDeleteAction` en el listado. Si no existen, creá los componentes compartidos; no uses un botón de eliminar inline ni omitas la paginación.
- Si el componente usa otras opciones de `per_page` (`25`, `50`), actualizá `__PER_PAGE_VALUES__`, `__DEFAULT_PER_PAGE__` y `__PER_PAGE_OPTIONS__` en las plantillas.
- Para relaciones: `{{ item.propertyType?.name ?? '—' }}`.
- Para booleanos: `{{ formatBoolean(item.active) }}`.
- Para fechas puras: `formatDate(item.published_on)`.
- Para datetime: `formatDateTime(item.published_at)`.
- Para decimales: `formatNumber(item.price)` con `Intl.NumberFormat`.
- Si el proyecto ya maneja flash global, quitá los `toast` locales de éxito (`ButtonDeleteAction`, `FormModal` y páginas) y dejá que el backend muestre el mensaje.
- **Todos los `<Button>`** deben llevar `cursor-pointer` explícito en el `class` (incluidos crear, editar, guardar, cancelar, paginación, `ButtonDeleteAction` y modal). Los `<Link>` con apariencia de botón también.

## Modo modal (<4 campos)

Cuando el CRUD tiene 1, 2 o 3 campos, `Index.vue` maneja el alta y la edición con un `FormModal` y no existen `Create.vue`/`Update.vue`. Usá `templates/page-index-modal.vue.tpl` y `templates/form-modal.vue.tpl` como referencia. Patrón de referencia del proyecto: `resources/js/pages/OperationType/Index.vue` + `resources/js/components/OperationType/OperationTypeFormModal.vue`.

### Index.vue en modo modal

Puntos clave:

- Importa `ButtonDeleteAction` y `DataTablePagination` desde `@/components/TableComponentes/`, `Button` desde `@/components/ui/button` y `{Model}FormModal` desde `@/components/{Model}/{Model}FormModal.vue`.
- Recibe `filters: { search?: string; per_page?: number }` por props y las opciones de relaciones (`propertyTypes`, etc.) si el CRUD tiene `foreignId`.
- Mantiene:
  ```ts
  const search = ref(props.filters.search ?? '');
  const formModalOpen = ref(false);
  const editingItem = ref<PropertyType | null>(null);

  function openCreateModal(): void {
      editingItem.value = null;
      formModalOpen.value = true;
  }

  function openEditModal(item: PropertyType): void {
      editingItem.value = item;
      formModalOpen.value = true;
  }
  ```
- El botón **Nuevo** es un `<Button type="button" class="cursor-pointer" @click="openCreateModal">` con `<Plus />`.
- El botón **Editar** de cada fila es un `<Button variant="ghost" size="icon" class="cursor-pointer" aria-label="Editar" @click="openEditModal(item)">` dentro de un `Tooltip` (no es un `<Link>`).
- Cada fila usa:
  ```vue
  <ButtonDeleteAction
      :url="propertyTypeRoutes.destroy.url(item.id)"
      title="¿Eliminar tipo de propiedad?"
      :description="deleteDescription()"
  />
  ```
- El buscador usa un `<form @submit.prevent="applyFilters">` y `preserveState: true`; `applyFilters` envía `search`, `page: 1` y `per_page`.
- Siempre renderiza `DataTablePagination` con `filters` que incluyan `search` y `per_page`.
- Al final del template renderiza el modal:
  ```vue
  <PropertyTypeFormModal
      v-model:open="formModalOpen"
      :property-type="editingItem"
      :property-types="props.propertyTypes"
  />
  ```
  El `:property-types` solo se pasa si el modal tiene un select de esa relación; si no hay relaciones, se omite. El prop del modelo va en kebab-case (`:property-type`, `:operation-type`, etc.).

### FormModal.vue

- Props:
  ```ts
  const props = defineProps<{
      open: boolean;
      propertyType: PropertyType | null;
      // opciones de relaciones si corresponden:
      propertyTypes?: Array<{ id: number; name: string }>;
  }>();
  ```
- Emite `update:open`:
  ```ts
  const emit = defineEmits<{
      (e: 'update:open', value: boolean): void;
  }>();
  ```
- Usa `isEditing = computed(() => props.propertyType !== null)`.
- Usa `Dialog` de shadcn-vue (`Dialog`, `DialogContent`, `DialogHeader`, `DialogTitle`, `DialogDescription`, `DialogFooter`, `DialogClose`) y `Button`, `Input`, `Label`, `Spinner`, `InputError`.
- Reset del formulario al abrir:
  ```ts
  const getInitialValues = () => ({
      name: props.propertyType?.name ?? '',
      active: props.propertyType?.active ?? false,
      property_type_id: String(props.propertyType?.property_type_id ?? ''),
  });

  const { handleSubmit, defineField, errors, setErrors, resetForm } = useForm({
      validationSchema: schema,
      initialValues: getInitialValues(),
  });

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
- El submit distingue crear/editar con `router.post` / `router.put` y en `onSuccess` emite `update:open` con `false` y cierra el modal. En `onError` hace `setErrors(serverErrors)` y muestra toast.
- Si el modelo tiene un campo `datetime`, incluí el helper `toDateTimeInput` dentro del `FormModal` y usalo en `getInitialValues()` (misma función que en `Update.vue`).
- El footer tiene **Cancelar** (`DialogClose` + `<Button type="button" variant="secondary" class="cursor-pointer">`) y **Guardar/Actualizar** (`<Button type="submit" form="...-form-modal" class="cursor-pointer">` con `<Spinner v-if="saving" />`). Ambos con `cursor-pointer`.
- El id del formulario debe ser único por modelo, por ejemplo `property-type-form-modal`, y el botón submit lo referencia con `form="property-type-form-modal"`.

## Create.vue (solo modo página, >=4 campos)

```vue
<script setup lang="ts">
import { Head, Link, router } from '@inertiajs/vue3';
import { useForm } from 'vee-validate';
import { ref } from 'vue';
import { toast } from 'vue-sonner';
import * as yup from 'yup';

import InputError from '@/components/InputError.vue';
import { Button } from '@/components/ui/button';
import {
    Card,
    CardContent,
    CardDescription,
    CardFooter,
    CardHeader,
    CardTitle,
} from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Spinner } from '@/components/ui/spinner';

import propertyTypeRoutes from '@/routes/propertyTypes';

defineOptions({
    layout: {
        breadcrumbs: [
            {
                title: 'Tipos de propiedad',
                href: propertyTypeRoutes.index(),
            },
        ],
    },
});

const saving = ref(false);

const schema = yup.object({
    name: yup.string().required().label('Nombre'),
    code: yup.string().required().label('Código'),
});

const { handleSubmit, defineField, errors, setErrors } = useForm({
    validationSchema: schema,
    initialValues: {
        name: '',
        code: '',
    },
});

const [name] = defineField('name');
const [code] = defineField('code');

const submit = handleSubmit((values) => {
    saving.value = true;

    router.post(propertyTypeRoutes.store.url(), values, {
        preserveScroll: true,
        onSuccess: () => {
            toast.success('Tipo de propiedad creado correctamente.');
        },
        onError: (serverErrors) => {
            setErrors(serverErrors);
            toast.error('Error al crear el tipo de propiedad.');
        },
        onFinish: () => {
            saving.value = false;
        },
    });
});
</script>
```

Formulario:

```vue
<template>
    <Head title="Crear tipo de propiedad" />

    <Card class="m-4 flex h-full flex-col shadow-none">
        <CardHeader>
            <CardTitle>Crear tipo de propiedad</CardTitle>
            <CardDescription>
                Completa la información del nuevo registro.
            </CardDescription>
        </CardHeader>

        <CardContent class="flex-1">
            <form
                id="create-propertyType-form"
                class="flex h-full flex-col"
                @submit.prevent="submit"
            >
                <div class="grid grid-cols-1 gap-6 lg:grid-cols-2">
                    <div class="grid gap-2">
                        <Label for="name">Nombre</Label>
                        <Input id="name" v-model="name" />
                        <InputError :message="errors.name" />
                    </div>

                    <div class="grid gap-2">
                        <Label for="code">Código</Label>
                        <Input id="code" v-model="code" />
                        <InputError :message="errors.code" />
                    </div>
                </div>
            </form>
        </CardContent>

        <CardFooter class="flex justify-end gap-4 p-4">
            <Button
                type="submit"
                form="create-propertyType-form"
                :disabled="saving"
                class="cursor-pointer shadow-none"
            >
                <Spinner v-if="saving" />
                Guardar
            </Button>

            <Button
                as-child
                variant="outline"
                :disabled="saving"
                class="cursor-pointer shadow-none"
            >
                <Link :href="propertyTypeRoutes.index()">Cancelar</Link>
            </Button>
        </CardFooter>
    </Card>
</template>
```

## Update.vue (solo modo página, >=4 campos)

Igual que Create, pero:

```ts
const props = defineProps<{
    propertyType: PropertyType;
}>();

const { handleSubmit, defineField, errors, setErrors } = useForm({
    validationSchema: schema,
    initialValues: {
        name: props.propertyType.name,
        code: props.propertyType.code,
    },
});

const submit = handleSubmit((values) => {
    saving.value = true;

    router.put(propertyTypeRoutes.update.url(props.propertyType.id), values, {
        preserveScroll: true,
        onSuccess: () => {
            toast.success('Tipo de propiedad actualizado correctamente.');
        },
        onError: (serverErrors) => {
            setErrors(serverErrors);
            toast.error('Error al actualizar el tipo de propiedad.');
        },
        onFinish: () => {
            saving.value = false;
        },
    });
});
```

Para `datetime-local`, convertí el ISO a hora local antes de inicializar:

```ts
const toDateTimeInput = (value?: string | null): string => {
    if (!value) return '';
    const date = new Date(value);
    if (Number.isNaN(date.getTime())) return '';
    const local = new Date(date.getTime() - date.getTimezoneOffset() * 60000);
    return local.toISOString().slice(0, 16);
};

initialValues: {
    published_at: toDateTimeInput(props.property.published_at),
}
```

Al enviar, Laravel acepta `YYYY-MM-DDTHH:mm` con la regla `date`. Si el proyecto exige un formato específico, transformalo antes del `router.put`.

Para `<Input type="date">`, inicializá con `props.property.published_on?.slice(0, 10) ?? ''`. No uses `new Date` ni el ISO completo: el input espera `YYYY-MM-DD`.

## Valores iniciales por tipo

| Tipo | Create | Update |
| --- | --- | --- |
| string / text / longText | `''` | `props.model.field ?? ''` |
| integer / decimal | `''` | `props.model.field ?? ''` |
| integer / decimal nullable | `null` | `props.model.field ?? null` |
| boolean | `false` | `Boolean(props.model.field)` |
| date | `''` | `props.model.field?.slice(0, 10) ?? ''` |
| datetime | `''` | `toDateTimeInput(props.model.field)` |
| foreignId (FK a id) | `''` | `String(props.model.field ?? '')` |
| foreignId (FK a code) | `''` | `props.model.field ?? ''` |

No inicialices un booleano con `''`: `yup.boolean().required()` falla. No inicialices un número nullable con `''` sin transformación: yup lo castea a `NaN`.

## Mapeo de controles

### string / text

```vue
<div class="grid gap-2">
    <Label for="name">Nombre</Label>
    <Input id="name" v-model="name" />
    <InputError :message="errors.name" />
</div>
```

### longText / text largo

Si existe `@/components/ui/textarea`:

```vue
<div class="grid gap-2">
    <Label for="body">Contenido</Label>
    <Textarea id="body" v-model="body" />
    <InputError :message="errors.body" />
</div>
```

Si no existe, usá `Input` o pedí aprobación para agregar el componente.

### integer / decimal

```vue
<Input id="price" v-model="price" type="number" step="0.01" />
```

Para enteros, sin `step` o `step="1"`.

### boolean

```vue
<div class="flex items-center gap-2">
    <Checkbox id="active" v-model="active" />
    <Label for="active">Activo</Label>
    <InputError :message="errors.active" />
</div>
```

### date

```vue
<Input id="published_on" v-model="publishedOn" type="date" />
```

### datetime

```vue
<Input id="published_at" v-model="publishedAt" type="datetime-local" />
```

### foreignId / select

```vue
<div class="grid gap-2">
    <Label for="property_type_id">Tipo de propiedad</Label>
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
    <InputError :message="errors.property_type_id" />
</div>
```

Props:

```ts
const props = defineProps<{
    propertyTypes: Array<{ id: number; name: string }>;
}>();
```

Initial value:

```ts
property_type_id: '',
```

En Update:

```ts
property_type_id: String(props.property.property_type_id ?? ''),
```

Reglas:

- Los valores de shadcn `Select` son strings.
- El backend valida `integer` + `exists`; un string numérico pasa.
- Si la relación usa una FK a `code`, seguí el patrón “FK real a `code`” de `06-relationships.md`; no mezcles `id` y `code`.
- El schema de yup para el select es `yup.string().required()`.

## Esquema yup por tipo

```ts
// string/text
name: yup.string().required().label('Nombre'),

// integer
stock: yup.number().integer().typeError('Ingresá un número entero').required().label('Stock'),

// decimal
price: yup.number().typeError('Ingresá un número').required().label('Precio'),

// boolean
active: yup.boolean().required().label('Activo'),

// date/datetime
published_at: yup.string().required().label('Publicado el'),

// foreignId
property_type_id: yup.string().required().label('Tipo de propiedad'),
```

### Números nullable

`yup.number().nullable()` solo no alcanza si el input entrega `''`: yup lo castea a `NaN`. Usá una transformación:

```ts
const emptyToNull = (value: unknown, original: unknown) =>
    original === '' || original === null || original === undefined ? null : value;

price: yup
    .number()
    .nullable()
    .transform(emptyToNull)
    .label('Precio'),
```

Con `initialValues: { price: null }`. Si el proyecto prefiere `''` como valor vacío, la transformación lo convierte a `null` antes de validar.

## Fallback sin vee-validate/yup

Si el proyecto no tiene esas dependencias y el usuario no quiere instalarlas, usá el `useForm` de Inertia:

```ts
import { useForm } from '@inertiajs/vue3';

const form = useForm({
    name: '',
    code: '',
});

const submit = () => {
    form.post(propertyTypeRoutes.store.url(), {
        preserveScroll: true,
        onSuccess: () => toast.success('Creado correctamente.'),
        onError: () => toast.error('Revisá los campos.'),
    });
};
```

En el template:

```vue
<Input id="name" v-model="form.name" />
<InputError :message="form.errors.name" />
```

No agregues validación de cliente si el proyecto no la usa. La validación del Form Request sigue siendo la fuente de verdad.

## Notificaciones

- Si existe `vue-sonner`, usá `toast.success` / `toast.error`.
- Verificá que el layout monte `<Toaster />`; si no está, los toasts no se ven.
- `ButtonDeleteAction` y `FormModal` muestran toast local de éxito/error; si el proyecto usa flash global, quitalos y dejá que el backend muestre el mensaje.
- Si no hay ninguno, no inventes una librería. Mostrá errores con `InputError` y un mensaje inline.

## Componentes compartidos

Siempre creá o reutilizá estos dos componentes en el listado, en ambos modos:

```text
{componentsRoot}/TableComponentes/DataTablePagination.vue
{componentsRoot}/TableComponentes/ButtonDeleteAction.vue
```

Antes de crearlos, verificá si el proyecto ya tiene `DataTablePagination` o `ButtonDeleteAction` (por ejemplo en `components/TableComponentes/` o en otra carpeta) y usalos tal cual. Si no existen, copiá las plantillas y ajustá imports/estilos al proyecto. **No omitas ninguno de los dos** en el `Index.vue`.

`ButtonDeleteAction` recibe `url`, `title`, `description`, `tooltip`, `confirmLabel` y `cancelLabel`, y emite `deleted`. Usa `Dialog` y `Tooltip`, no `AlertDialog`. Si el proyecto no tiene `tooltip`, eliminá el wrapper `Tooltip*` y dejá el `Button` como trigger del `Dialog`. Si no tiene `dialog`, pedí aprobación para instalarlo (`npx shadcn-vue@latest add dialog`).

Todos los `<Button>` de `DataTablePagination` y `ButtonDeleteAction` deben tener `cursor-pointer` explícito en su `class`.

No sobreescribas componentes existentes: pueden tener cambios del equipo (por ejemplo, soporte de `status` o flash).

## Sidebar

Buscá el archivo real (`AppSidebar.vue`, `NavMain.vue`, `navigation.ts`). Agregá:

1. Import del route helper.
2. Import del icono si no está.
3. Entrada en el array de navegación.

Si el sidebar usa un tipo `NavItem`, respetalo. Si usa `href` string, usá `route.index.url()` en vez de la función.

No dupliques la entrada si ya existe.

## Criterio de cierre

- Los imports resuelven (rutas, tipos, UI).
- Las props de cada página/componente coinciden con lo que devuelve el controlador.
- El formulario envía `snake_case`.
- Si el CRUD tiene menos de 4 campos, existen `Index.vue` + `{Model}FormModal.vue` y no existen `Create.vue`/`Update.vue`.
- El `Index.vue` importa y usa `DataTablePagination` y `ButtonDeleteAction`.
- Todos los `<Button>` tienen `cursor-pointer` explícito.
- La búsqueda y la paginación funcionan.
- `vue-tsc` y el build pasan.
