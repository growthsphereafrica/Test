<?php

namespace App\Http\Requests\Subscription;

use App\Http\Requests\BaseFormRequest;

class UpdatePlanRequest extends BaseFormRequest
{
    public function rules(): array
    {
        return [
            'plan' => ['required', 'string', 'in:free,paid'],
            'payment_reference' => ['nullable', 'string', 'max:255'],
        ];
    }
}
