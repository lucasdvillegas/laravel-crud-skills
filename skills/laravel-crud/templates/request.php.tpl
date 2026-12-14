<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
__RULE_IMPORT__

class __MODEL__Request extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        $__MODEL_CAMEL__ = $this->route('__ROUTE_PARAM__');

        return [
__RULES__
        ];
    }
}
