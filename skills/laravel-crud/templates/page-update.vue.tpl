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
__CREATE_UI_IMPORTS__
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Spinner } from '@/components/ui/spinner';

import __ROUTE_VAR__ from '__ROUTE_IMPORT_PATH__';
import type { __MODEL__ } from '@/types/__TYPE_FILE__';
__CREATE_RELATION_IMPORTS__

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
    __MODEL_CAMEL__: __MODEL__;
__CREATE_PROPS_TYPE__
}>();

const saving = ref(false);

const schema = yup.object({
__SCHEMA_FIELDS__
});

const { handleSubmit, defineField, errors, setErrors } = useForm({
    validationSchema: schema,
    initialValues: {
__INITIAL_VALUES__
    },
});

__FIELD_DEFINITIONS__

const submit = handleSubmit((values) => {
    saving.value = true;

    router.put(__ROUTE_VAR__.update.url(props.__MODEL_CAMEL__.id), values, {
        preserveScroll: true,
        onSuccess: () => {
            toast.success('Registro actualizado correctamente.');
        },
        onError: (serverErrors) => {
            setErrors(serverErrors);
            toast.error('Error al actualizar el registro.');
        },
        onFinish: () => {
            saving.value = false;
        },
    });
});
</script>

<template>
    <Head title="Editar __LABEL__" />

    <Card class="m-4 flex h-full flex-col shadow-none">
        <CardHeader>
            <CardTitle>Editar __LABEL__</CardTitle>
            <CardDescription>
                Modifica la información del registro.
            </CardDescription>
        </CardHeader>

        <CardContent class="flex-1">
            <form
                id="edit-__MODEL_CAMEL__-form"
                class="flex h-full flex-col"
                @submit.prevent="submit"
            >
                <div class="grid grid-cols-1 gap-6 lg:grid-cols-2">
__FORM_FIELDS__
                </div>
            </form>
        </CardContent>

        <CardFooter class="flex justify-end gap-4 p-4">
            <Button
                type="submit"
                form="edit-__MODEL_CAMEL__-form"
                :disabled="saving"
                class="cursor-pointer shadow-none"
            >
                <Spinner v-if="saving" />
                Actualizar
            </Button>

            <Button
                as-child
                variant="outline"
                :disabled="saving"
                class="cursor-pointer shadow-none"
            >
                <Link :href="__ROUTE_VAR__.index()">Cancelar</Link>
            </Button>
        </CardFooter>
    </Card>
</template>
