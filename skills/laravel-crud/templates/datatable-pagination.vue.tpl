<script setup lang="ts">
import { router } from '@inertiajs/vue3';
import { ChevronLeft, ChevronRight } from '__ICON_PACKAGE__';

import { Button } from '@/components/ui/button';
import {
    Select,
    SelectContent,
    SelectItem,
    SelectTrigger,
    SelectValue,
} from '@/components/ui/select';

interface Pagination {
    current_page: number;
    last_page: number;
    per_page: number;
    total: number;
    from?: number | null;
    to?: number | null;
}

const props = withDefaults(
    defineProps<{
        pagination: Pagination;
        route: string;
        filters?: Record<string, string | undefined>;
    }>(),
    {
        filters: () => ({}),
    },
);

const goToPage = (page: number) => {
    router.get(props.route, {
        ...props.filters,
        page,
        per_page: props.pagination.per_page,
    });
};

const changePerPage = (value: any) => {
    router.get(
        props.route,
        {
            ...props.filters,
            page: 1,
            per_page: Number(value),
        },
        {
            preserveState: true,
            preserveScroll: true,
        },
    );
};

const pages = () => {
    return Array.from({ length: props.pagination.last_page }, (_, index) => index + 1);
};
</script>

<template>
    <div class="flex items-center justify-between p-4">
        <div class="flex items-center gap-4 text-sm">
            <span>
                {{ pagination.from ?? 0 }} - {{ pagination.to ?? 0 }} de
                {{ pagination.total }} registros
            </span>

            <Select
                :model-value="String(pagination.per_page)"
                @update:model-value="changePerPage"
            >
                <SelectTrigger class="w-[90px] cursor-pointer">
                    <SelectValue />
                </SelectTrigger>

                <SelectContent>
__PER_PAGE_OPTIONS__
                </SelectContent>
            </Select>
        </div>

        <div class="flex items-center gap-1">
            <Button
                variant="outline"
                size="sm"
                :disabled="pagination.current_page === 1"
                class="cursor-pointer"
                @click="goToPage(pagination.current_page - 1)"
            >
                <ChevronLeft class="h-4 w-4" />
            </Button>

            <Button
                v-for="page in pages()"
                :key="page"
                size="sm"
                :variant="page === pagination.current_page ? 'default' : 'outline'"
                class="cursor-pointer"
                @click="goToPage(page)"
            >
                {{ page }}
            </Button>

            <Button
                variant="outline"
                size="sm"
                :disabled="pagination.current_page === pagination.last_page"
                class="cursor-pointer"
                @click="goToPage(pagination.current_page + 1)"
            >
                <ChevronRight class="h-4 w-4" />
            </Button>
        </div>
    </div>
</template>
