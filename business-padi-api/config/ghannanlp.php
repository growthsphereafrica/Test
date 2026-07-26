<?php

return [
    'api_key' => env('GHANANLP_API_KEY'),
    'api_key_secondary' => env('GHANANLP_API_KEY_SECONDARY'),
    'timeout' => 25,
    'base_url' => 'https://translation-api.ghananlp.org',
    'endpoints' => [
        'tts' => '/tts/v1/tts',
        'translate' => '/v1/translate',
        'asr' => '/asr/v1/transcribe',
    ],
    'cache_ttl' => 3600,
    'default_language' => 'tw',
];
