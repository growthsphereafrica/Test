<?php

namespace App\Http\Requests\Subscription;

use App\Http\Requests\BaseFormRequest;

class UpdateBillingCycleRequest extends BaseFormRequest
{
    public function rules(): array
    {
        return [
            'billing_cycle' => ['required', 'string', 'in:monthly,yearly'],
        ];
    }
}
