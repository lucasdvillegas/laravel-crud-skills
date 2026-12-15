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

__CREATE_PROPS_BLOCK__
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

    router.post(__ROUTE_VAR__.store.url(), values, {
        preserveScroll: true,
        onSuccess: () => {
            toast.success('Registro creado correctamente.');
        },
        onError: (serverErrors) => {
            setErrors(serverErrors);
            toast.error('Error al crear el registro.');
        },
        onFinish: () => {
            saving.value = false;
        },
    });
});
</script>

<template>
    <Head title="Crear __LABEL__" />

    <Card class="m-4 flex h-full flex-col shadow-none">
        <CardHeader>
            <CardTitle>Crear __LABEL__</CardTitle>
            <CardDescription>
                Completa la información del nuevo registro.
            </CardDescription>
        </CardHeader>

        <CardContent class="flex-1">
            <form
                id="create-__MODEL_CAMEL__-form"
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
                form="create-__MODEL_CAMEL__-form"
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
                <Link :href="__ROUTE_VAR__.index()">Cancelar</Link>
            </Button>
        </CardFooter>
    </Card>
</template>
