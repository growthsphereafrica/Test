<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\MediaKind;
use App\Http\Controllers\Controller;
use App\Http\Resources\MediaResource;
use App\Models\Media;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class MediaController extends Controller
{
    use ApiResponse;

    public function store(Request $request): JsonResponse
    {
        try {
            $request->validate([
                'file' => ['required', 'file', 'max:51200'],
                'kind' => ['nullable', 'string', 'in:image,video'],
            ]);

            $file = $request->file('file');
            $mimeType = $file->getMimeType();
            $size = $file->getSize();

            $allowedImages = config('media.allowed_image_types', []);
            $allowedVideos = config('media.allowed_video_types', []);
            $maxImage = config('media.max_image_size', 10 * 1024 * 1024);
            $maxVideo = config('media.max_video_size', 50 * 1024 * 1024);

            if (in_array($mimeType, $allowedImages)) {
                $kind = MediaKind::Image;
                if ($size > $maxImage) {
                    return $this->error('Image exceeds maximum size of 10MB', 422);
                }
            } elseif (in_array($mimeType, $allowedVideos)) {
                $kind = MediaKind::Video;
                if ($size > $maxVideo) {
                    return $this->error('Video exceeds maximum size of 50MB', 422);
                }
            } else {
                return $this->error('Unsupported file type: ' . $mimeType, 422);
            }

            $user = $request->user();
            $disk = config('media.disk', 'local');
            $prefix = config('media.path_prefix', 'media');
            $path = "{$prefix}/{$user->id}/";

            $fileName = time() . '_' . Str::random(10) . '.' . $file->getClientOriginalExtension();
            $storedPath = $file->storeAs($path, $fileName, $disk);

            $media = Media::create([
                'user_id' => $user->id,
                'name' => $file->getClientOriginalName(),
                'path' => $storedPath,
                'mime_type' => $mimeType,
                'size' => $size,
                'kind' => $kind,
            ]);

            return $this->success(
                new MediaResource($media),
                'File uploaded successfully',
                201
            );
        } catch (\Illuminate\Validation\ValidationException $e) {
            return $this->error('Validation failed: ' . $e->getMessage(), 422);
        } catch (\Throwable $e) {
            return $this->error('Upload failed: ' . $e->getMessage(), 500);
        }
    }

    public function index(Request $request): JsonResponse
    {
        try {
            $media = $request->user()->media()
                ->orderByDesc('created_at')
                ->paginate($request->input('per_page', 25));

            return $this->paginated($media, MediaResource::class);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch media: ' . $e->getMessage(), 500);
        }
    }

    public function destroy(Request $request, string $id): JsonResponse
    {
        try {
            $media = $request->user()->media()->where('id', $id)->first();

            if (!$media) {
                return $this->error('Media not found', 404);
            }

            $disk = config('media.disk', 'local');
            Storage::disk($disk)->delete($media->path);
            $media->delete();

            return $this->noContent();
        } catch (\Throwable $e) {
            return $this->error('Failed to delete media: ' . $e->getMessage(), 500);
        }
    }
}
