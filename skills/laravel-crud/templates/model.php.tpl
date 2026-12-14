<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
__RELATION_IMPORTS__

class __MODEL__ extends Model
{
    /** @use HasFactory<\Database\Factories\__MODEL__Factory> */
    use HasFactory;

    protected $fillable = [
__FILLABLE__
    ];

    protected function casts(): array
    {
        return [
__CASTS__
        ];
    }
__RELATIONS__
}
