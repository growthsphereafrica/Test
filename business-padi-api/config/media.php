<?php

return [
    'disk' => env('MEDIA_DISK', 'local'),
    'max_image_size' => 10 * 1024 * 1024,
    'max_video_size' => 50 * 1024 * 1024,
    'allowed_image_types' => ['image/jpeg', 'image/png', 'image/webp'],
    'allowed_video_types' => ['video/mp4', 'video/quicktime', 'video/webm'],
    'thumbnail_width' => 300,
    'path_prefix' => 'media',
];
