<script setup lang="ts">
import { Head, Link, router, usePage } from '@inertiajs/vue3';
import { Pencil, Plus, Search } from '__ICON_PACKAGE__';
import { ref, watch } from 'vue';

import ButtonDeleteAction from '@/components/TableComponentes/ButtonDeleteAction.vue';
import DataTablePagination from '@/components/TableComponentes/DataTablePagination.vue';
import { Input } from '@/components/ui/input';
__INDEX_UI_IMPORTS__
import {
    Table,
    TableBody,
    TableCell,
    TableHead,
    TableHeader,
    TableRow,
} from '@/components/ui/table';

import __ROUTE_VAR__ from '__ROUTE_IMPORT_PATH__';
__INDEX_TYPE_IMPORT__
__INDEX_RELATION_IMPORTS__

defineOptions({
    layout: {
        breadcrumbs: [
            {
                title: '__LABEL_PLURAL__',
                href: __ROUTE_VAR__.index(),
            },
        ],
    },
});

const props = defineProps<{
    __MODEL_PLURAL__: {
        data: __MODEL__[];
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
        __ROUTE_VAR__.index.url(),
        {
            search: search.value || undefined,
            page: 1,
            per_page: props.__MODEL_PLURAL__.per_page,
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
    <Head title="__LABEL_PLURAL__" />

    <div class="flex h-full flex-1 flex-col gap-4 rounded-xl p-4">
        <div class="rounded-xl border p-4">
            <div class="mb-4 flex items-center justify-between gap-2">
                <Link
                    :href="__ROUTE_VAR__.create()"
                    class="flex cursor-pointer items-center gap-2 rounded-md bg-primary px-4 py-2 text-sm text-primary-foreground hover:bg-primary/90"
                >
                    <Plus class="h-4 w-4" />
                    Crear __LABEL__
                </Link>

                <div class="relative w-[240px]">
                    <Search class="absolute top-1/2 left-2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
                    <Input
                        v-model="search"
                        placeholder="__SEARCH_PLACEHOLDER__"
                        class="pl-8"
                        @input="applyFilters()"
                    />
                </div>
            </div>

            <Table>
                <TableHeader>
                    <TableRow>
__TABLE_HEADERS__
                        <TableHead class="pr-4 text-right">Acciones</TableHead>
                    </TableRow>
                </TableHeader>

                <TableBody>
                    <TableRow v-for="item in props.__MODEL_PLURAL__.data" :key="item.id">
__TABLE_ROWS__
                        <TableCell>
                            <div class="flex justify-end gap-2 pr-2">
                                <Link
                                    :href="__ROUTE_VAR__.edit(item.id)"
                                    class="cursor-pointer text-blue-500 transition hover:text-blue-700"
                                    aria-label="Editar"
                                >
                                    <Pencil class="h-5 w-5" />
                                </Link>

                                <ButtonDeleteAction
                                    :url="__ROUTE_VAR__.destroy.url(item.id)"
                                    title="¿Eliminar __LABEL__?"
                                    :description="deleteDescription()"
                                />
                            </div>
                        </TableCell>
                    </TableRow>

                    <TableRow v-if="!props.__MODEL_PLURAL__.data.length">
                        <TableCell
                            :colspan="__TABLE_COLSPAN__"
                            class="px-4 py-8 text-center text-muted-foreground"
                        >
                            No hay registros.
                        </TableCell>
                    </TableRow>
                </TableBody>
            </Table>

            <DataTablePagination
                :pagination="props.__MODEL_PLURAL__"
                :route="__ROUTE_VAR__.index.url()"
                :filters="{
                    search,
                    per_page: props.__MODEL_PLURAL__.per_page,
                }"
            />
        </div>
    </div>
</template>
