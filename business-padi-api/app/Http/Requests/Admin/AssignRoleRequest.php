<?php

namespace App\Http\Requests\Admin;

use App\Http\Requests\BaseFormRequest;

class AssignRoleRequest extends BaseFormRequest
{
    public function rules(): array
    {
        return [
            'user_id' => ['required', 'uuid', 'exists:users,id'],
            'role' => ['required', 'string', 'in:admin,user'],
        ];
    }
}
