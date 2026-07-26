<?php

namespace App\Models;

use App\Enums\LanguagePref;
use App\Enums\SpeakerGender;
use App\Traits\HasUuid;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Profile extends Model
{
    use HasFactory, HasUuid;

    protected $fillable = [
        'user_id',
        'phone',
        'momo',
        'referral_code',
        'user_code',
        'language_pref',
        'sound_enabled',
        'speaker_gender',
        'speech_rate',
        'speech_pitch',
        'avatar_url',
    ];

    protected function casts(): array
    {
        return [
            'language_pref' => LanguagePref::class,
            'sound_enabled' => 'boolean',
            'speaker_gender' => SpeakerGender::class,
            'speech_rate' => 'decimal:1',
            'speech_pitch' => 'decimal:1',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
