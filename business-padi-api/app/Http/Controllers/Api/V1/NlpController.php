<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Nlp\TranslateRequest;
use App\Http\Requests\Nlp\TtsRequest;
use App\Services\GhanaNlpService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\StreamedResponse;

class NlpController extends Controller
{
    use ApiResponse;

    public function __construct(
        private GhanaNlpService $nlpService,
    ) {}

    public function tts(TtsRequest $request): StreamedResponse|JsonResponse
    {
        try {
            $result = $this->nlpService->tts(
                $request->text,
                $request->input('language', config('ghannanlp.default_language', 'tw')),
                $request->input('speaker_id'),
            );

            if (isset($result['fallback']) && $result['fallback']) {
                return $this->error($result['reason'] ?? 'TTS service unavailable', 502);
            }

            return response()->stream(function () use ($result) {
                echo $result['audio'];
            }, 200, [
                'Content-Type' => $result['content_type'] ?? 'audio/wav',
                'Content-Disposition' => 'inline; filename="tts_output.wav"',
            ]);
        } catch (\Throwable $e) {
            return $this->error('TTS failed: ' . $e->getMessage(), 500);
        }
    }

    public function translate(TranslateRequest $request): JsonResponse
    {
        try {
            $result = $this->nlpService->translate(
                $request->text,
                $request->lang,
            );

            if (isset($result['fallback']) && $result['fallback']) {
                return $this->error($result['reason'] ?? 'Translation service unavailable', 502);
            }

            return $this->success($result);
        } catch (\Throwable $e) {
            return $this->error('Translation failed: ' . $e->getMessage(), 500);
        }
    }

    public function asr(Request $request): JsonResponse
    {
        try {
            $request->validate([
                'file' => ['required', 'file', 'max:10240', 'mimes:wav,mp3,ogg,flac,webm,m4a'],
                'language' => ['nullable', 'string', 'max:10'],
            ]);

            $file = $request->file('file');
            $audioContent = file_get_contents($file->getRealPath());
            $contentType = $file->getMimeType();

            $result = $this->nlpService->asr(
                $audioContent,
                $contentType,
                $request->input('language', config('ghannanlp.default_language', 'tw')),
            );

            if (isset($result['fallback']) && $result['fallback']) {
                return $this->error($result['reason'] ?? 'ASR service unavailable', 502);
            }

            return $this->success($result);
        } catch (\Illuminate\Validation\ValidationException $e) {
            return $this->error('Validation failed: ' . $e->getMessage(), 422);
        } catch (\Throwable $e) {
            return $this->error('ASR failed: ' . $e->getMessage(), 500);
        }
    }
}
