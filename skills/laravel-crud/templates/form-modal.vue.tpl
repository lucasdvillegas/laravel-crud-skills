<script setup lang="ts">
import { router } from '@inertiajs/vue3';
import { useForm } from 'vee-validate';
import { computed, ref, watch } from 'vue';
import { toast } from 'vue-sonner';
import * as yup from 'yup';

import InputError from '@/components/InputError.vue';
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
__CREATE_UI_IMPORTS__
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Spinner } from '@/components/ui/spinner';

import __ROUTE_VAR__ from '__ROUTE_IMPORT_PATH__';
import type { __MODEL__ } from '@/types/__TYPE_FILE__';
__CREATE_RELATION_IMPORTS__

const props = defineProps<{
    open: boolean;
    __MODEL_CAMEL__: __MODEL__ | null;
__CREATE_PROPS_TYPE__
}>();

const emit = defineEmits<{
    (e: 'update:open', value: boolean): void;
}>();

const saving = ref(false);
const isEditing = computed(() => props.__MODEL_CAMEL__ !== null);

const schema = yup.object({
__SCHEMA_FIELDS__
});

const getInitialValues = () => ({
__INITIAL_VALUES_FROM_PROPS__
});

const { handleSubmit, defineField, errors, setErrors, resetForm } = useForm({
    validationSchema: schema,
    initialValues: getInitialValues(),
});

__FIELD_DEFINITIONS__

watch(
    () => props.open,
    (open) => {
        if (open) {
            resetForm({ values: getInitialValues() });
            setErrors({});
        }
    },
);

const submit = handleSubmit((values) => {
    saving.value = true;

    const options = {
        preserveScroll: true,
        onSuccess: () => {
            emit('update:open', false);
            toast.success(
                isEditing.value
                    ? 'Registro actualizado correctamente.'
                    : 'Registro creado correctamente.',
            );
        },
        onError: (serverErrors: Record<string, string>) => {
            setErrors(serverErrors);
            toast.error('Revisá los campos del formulario.');
        },
        onFinish: () => {
            saving.value = false;
        },
    };

    if (props.__MODEL_CAMEL__) {
        router.put(
            __ROUTE_VAR__.update.url(props.__MODEL_CAMEL__.id),
            values,
            options,
        );
    } else {
        router.post(__ROUTE_VAR__.store.url(), values, options);
    }
});
</script>

<template>
    <Dialog :open="open" @update:open="emit('update:open', $event)">
        <DialogContent>
            <DialogHeader>
                <DialogTitle>
                    {{ isEditing ? 'Editar __LABEL__' : 'Nuevo __LABEL__' }}
                </DialogTitle>
                <DialogDescription>
                    {{
                        isEditing
                            ? 'Modificá los datos del registro.'
                            : 'Completá la información del nuevo registro.'
                    }}
                </DialogDescription>
            </DialogHeader>

            <form
                id="__MODEL_KEBAB__-form-modal"
                class="grid gap-4"
                @submit.prevent="submit"
            >
                <div class="grid gap-4">
__FORM_FIELDS__
                </div>
            </form>

            <DialogFooter class="gap-2">
                <DialogClose as-child>
                    <Button
                        type="button"
                        variant="secondary"
                        :disabled="saving"
                        class="cursor-pointer"
                    >
                        Cancelar
                    </Button>
                </DialogClose>

                <Button
                    type="submit"
                    form="__MODEL_KEBAB__-form-modal"
                    :disabled="saving"
                    class="cursor-pointer"
                >
                    <Spinner v-if="saving" />
                    {{ isEditing ? 'Actualizar' : 'Guardar' }}
                </Button>
            </DialogFooter>
        </DialogContent>
    </Dialog>
</template>
