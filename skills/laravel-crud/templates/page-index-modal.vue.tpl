<script setup lang="ts">
import { Head, router } from '@inertiajs/vue3';
import { Pencil, Plus, Search } from '__ICON_PACKAGE__';
import { ref, watch } from 'vue';

import __MODEL__FormModal from '@/components/__MODEL__/__MODEL__FormModal.vue';
import ButtonDeleteAction from '@/components/TableComponentes/ButtonDeleteAction.vue';
import DataTablePagination from '@/components/TableComponentes/DataTablePagination.vue';
import { Button } from '@/components/ui/button';
import {
    Card,
    CardContent,
    CardDescription,
    CardHeader,
    CardTitle,
} from '@/components/ui/card';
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
import {
    Tooltip,
    TooltipContent,
    TooltipProvider,
    TooltipTrigger,
} from '@/components/ui/tooltip';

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
    filters: {
        search?: string;
        per_page?: number;
    };
__INDEX_PROPS_TYPE__
}>();

const search = ref<string>(props.filters.search ?? '');
const formModalOpen = ref(false);
const editingItem = ref<__MODEL__ | null>(null);

watch(
    () => props.filters.search,
    (value) => {
        search.value = value ?? '';
    },
);

function applyFilters(): void {
    router.get(
        __ROUTE_VAR__.index.url(),
        {
            search: search.value.trim() || undefined,
            per_page: props.__MODEL_PLURAL__.per_page,
            page: 1,
        },
        {
            preserveState: true,
            preserveScroll: true,
            replace: true,
        },
    );
}

function openCreateModal(): void {
    editingItem.value = null;
    formModalOpen.value = true;
}

function openEditModal(item: __MODEL__): void {
    editingItem.value = item;
    formModalOpen.value = true;
}

function deleteDescription(): string {
    return 'Se eliminará el registro seleccionado. Esta acción no se puede deshacer.';
}
</script>

<template>
    <Head title="__LABEL_PLURAL__" />

    <div class="flex h-full flex-1 flex-col gap-4 p-4">
        <TooltipProvider :delay-duration="200">
            <Card class="shadow-none">
                <CardHeader>
                    <CardTitle>__LABEL_PLURAL__</CardTitle>
                    <CardDescription>
                        Administrá los registros de __LABEL_PLURAL__.
                    </CardDescription>
                </CardHeader>

                <CardContent>
                    <div
                        class="mb-4 flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between"
                    >
                        <Button
                            type="button"
                            class="cursor-pointer"
                            @click="openCreateModal"
                        >
                            <Plus class="size-4" />
                            Nuevo __LABEL__
                        </Button>

                        <div class="w-full sm:max-w-xs">
                            <form @submit.prevent="applyFilters">
                                <div class="relative w-full">
                                    <Search
                                        class="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground"
                                    />
                                    <Input
                                        v-model="search"
                                        type="search"
                                        placeholder="__SEARCH_PLACEHOLDER__"
                                        class="pl-9"
                                        aria-label="Buscar"
                                    />
                                </div>
                            </form>
                        </div>
                    </div>

                    <div class="overflow-hidden rounded-md border">
                        <Table>
                            <TableHeader>
                                <TableRow>
__TABLE_HEADERS__
                                    <TableHead class="px-4 text-right">
                                        Acciones
                                    </TableHead>
                                </TableRow>
                            </TableHeader>

                            <TableBody>
                                <TableRow
                                    v-for="item in props.__MODEL_PLURAL__.data"
                                    :key="item.id"
                                >
__TABLE_ROWS__
                                    <TableCell class="px-4">
                                        <div class="flex justify-end gap-1">
                                            <Tooltip>
                                                <TooltipTrigger as-child>
                                                    <Button
                                                        variant="ghost"
                                                        size="icon"
                                                        aria-label="Editar"
                                                        class="cursor-pointer"
                                                        @click="openEditModal(item)"
                                                    >
                                                        <Pencil class="size-4" />
                                                    </Button>
                                                </TooltipTrigger>
                                                <TooltipContent>
                                                    Editar
                                                </TooltipContent>
                                            </Tooltip>

                                            <ButtonDeleteAction
                                                :url="
                                                    __ROUTE_VAR__.destroy.url(
                                                        item.id,
                                                    )
                                                "
                                                title="¿Eliminar __LABEL__?"
                                                :description="deleteDescription()"
                                            />
                                        </div>
                                    </TableCell>
                                </TableRow>

                                <TableRow v-if="!props.__MODEL_PLURAL__.data.length">
                                    <TableCell
                                        :colspan="__TABLE_COLSPAN__"
                                        class="py-8 text-center text-muted-foreground"
                                    >
                                        No hay registros.
                                    </TableCell>
                                </TableRow>
                            </TableBody>
                        </Table>
                    </div>

                    <DataTablePagination
                        :pagination="props.__MODEL_PLURAL__"
                        :route="__ROUTE_VAR__.index.url()"
                        :filters="{
                            search: filters.search,
                            per_page: props.__MODEL_PLURAL__.per_page,
                        }"
                    />
                </CardContent>
            </Card>
        </TooltipProvider>

        <__MODEL__FormModal
            v-model:open="formModalOpen"
            :__MODEL_KEBAB__="editingItem"
            __MODAL_PROPS_PASS__
        />
    </div>
</template>
