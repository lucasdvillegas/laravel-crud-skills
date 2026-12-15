<script setup lang="ts">
import { router } from '@inertiajs/vue3';
import { Trash2 } from '__ICON_PACKAGE__';
import { ref } from 'vue';
import { toast } from 'vue-sonner';

import { Button } from '@/components/ui/button';
import {
    Dialog,
    DialogClose,
    DialogContent,
    DialogDescription,
    DialogFooter,
    DialogHeader,
    DialogTitle,
} from '@/components/ui/dialog';
import {
    Tooltip,
    TooltipContent,
    TooltipProvider,
    TooltipTrigger,
} from '@/components/ui/tooltip';

const props = withDefaults(
    defineProps<{
        url: string;
        title?: string;
        description?: string;
        tooltip?: string;
        confirmLabel?: string;
        cancelLabel?: string;
    }>(),
    {
        title: '¿Eliminar registro?',
        description: 'Esta acción no se puede deshacer.',
        tooltip: 'Eliminar',
        confirmLabel: 'Eliminar',
        cancelLabel: 'Cancelar',
    },
);

const emit = defineEmits<{
    (e: 'deleted'): void;
}>();

const open = ref(false);
const deleting = ref(false);

function confirmDelete(): void {
    deleting.value = true;

    router.delete(props.url, {
        preserveScroll: true,
        onSuccess: () => {
            open.value = false;
            emit('deleted');
            toast.success('Registro eliminado correctamente.');
        },
        onError: (errors) => {
            toast.error(errors.error ?? 'No se pudo eliminar el registro.');
        },
        onFinish: () => {
            deleting.value = false;
        },
    });
}
</script>

<template>
    <TooltipProvider :delay-duration="200">
        <Tooltip>
            <TooltipTrigger as-child>
                <Button
                    variant="ghost"
                    size="icon"
                    class="cursor-pointer text-destructive hover:text-destructive"
                    :aria-label="tooltip"
                    @click="open = true"
                >
                    <Trash2 class="size-4" />
                </Button>
            </TooltipTrigger>
            <TooltipContent>
                {{ tooltip }}
            </TooltipContent>
        </Tooltip>
    </TooltipProvider>

    <Dialog v-model:open="open">
        <DialogContent>
            <DialogHeader>
                <DialogTitle>{{ title }}</DialogTitle>
                <DialogDescription>{{ description }}</DialogDescription>
            </DialogHeader>

            <DialogFooter class="gap-2">
                <DialogClose as-child>
                    <Button variant="secondary" :disabled="deleting" class="cursor-pointer">
                        {{ cancelLabel }}
                    </Button>
                </DialogClose>

                <Button
                    variant="destructive"
                    :disabled="deleting"
                    class="cursor-pointer"
                    @click="confirmDelete"
                >
                    {{ confirmLabel }}
                </Button>
            </DialogFooter>
        </DialogContent>
    </Dialog>
</template>
