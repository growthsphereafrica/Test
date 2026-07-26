<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\RequestException;

class GhanaNlpService
{
    private string $baseUrl;
    private int $timeout;
    private string $primaryApiKey;
    private ?string $secondaryApiKey;
    private array $endpoints;

    public function __construct()
    {
        $this->baseUrl = config('ghannanlp.base_url', 'https://translation-api.ghananlp.org');
        $this->timeout = config('ghannanlp.timeout', 25);
        $this->primaryApiKey = config('ghannanlp.api_key', '');
        $this->secondaryApiKey = config('ghannanlp.api_key_secondary');
        $this->endpoints = config('ghannanlp.endpoints', []);
    }

    public function tts(string $text, string $language, ?string $speakerId = null): array
    {
        return $this->callWithFallback(function (string $apiKey) use ($text, $language, $speakerId) {
            $payload = [
                'text' => $text,
                'language' => $language,
            ];

            if ($speakerId !== null) {
                $payload['speaker_id'] = $speakerId;
            }

            $response = $this->client($apiKey)
                ->timeout($this->timeout)
                ->post($this->baseUrl . $this->endpoints['tts'], $payload);

            $response->throw();

            return [
                'audio' => $response->body(),
                'content_type' => $response->header('Content-Type') ?: 'audio/wav',
            ];
        });
    }

    public function translate(string $text, string $lang): array
    {
        return $this->callWithFallback(function (string $apiKey) use ($text, $lang) {
            $response = $this->client($apiKey)
                ->timeout($this->timeout)
                ->post($this->baseUrl . $this->endpoints['translate'], [
                    'text' => $text,
                    'lang' => $lang,
                ]);

            $response->throw();

            $body = $response->json();

            return [
                'text' => $body['translation'] ?? $body['text'] ?? $body['translated_text'] ?? '',
            ];
        });
    }

    public function asr(string $audioContent, string $contentType, string $language): array
    {
        return $this->callWithFallback(function (string $apiKey) use ($audioContent, $contentType, $language) {
            $response = $this->client($apiKey)
                ->timeout($this->timeout)
                ->attach('file', $audioContent, 'audio.' . $this->extensionFromContentType($contentType), ['Content-Type' => $contentType])
                ->post($this->baseUrl . $this->endpoints['asr'], [
                    'language' => $language,
                ]);

            $response->throw();

            $body = $response->json();

            return [
                'text' => $body['text'] ?? $body['transcription'] ?? '',
            ];
        });
    }

    private function callWithFallback(callable $operation): array
    {
        try {
            return $operation($this->primaryApiKey);
        } catch (RequestException $e) {
            $status = $e->response?->status();

            if ($this->shouldFallback($status) && $this->secondaryApiKey) {
                Log::warning('GhanaNLP primary key failed', ['status' => $status]);

                try {
                    return $operation($this->secondaryApiKey);
                } catch (\Throwable $secondaryException) {
                    Log::error('GhanaNLP secondary key also failed', ['error' => $secondaryException->getMessage()]);

                    return [
                        'fallback' => true,
                        'reason' => 'Both primary and secondary API keys failed: ' . $secondaryException->getMessage(),
                    ];
                }
            }

            throw $e;
        } catch (ConnectionException $e) {
            if ($this->secondaryApiKey) {
                Log::warning('GhanaNLP primary key timed out, trying secondary', ['error' => $e->getMessage()]);

                try {
                    return $operation($this->secondaryApiKey);
                } catch (\Throwable $secondaryException) {
                    Log::error('GhanaNLP secondary key also failed', ['error' => $secondaryException->getMessage()]);

                    return [
                        'fallback' => true,
                        'reason' => 'Both keys failed due to connection error: ' . $secondaryException->getMessage(),
                    ];
                }
            }

            return [
                'fallback' => true,
                'reason' => 'Connection failed: ' . $e->getMessage(),
            ];
        }
    }

    private function shouldFallback(?int $status): bool
    {
        return in_array($status, [401, 403, 429, 500, 502, 503], true);
    }

    private function client(string $apiKey): \Illuminate\Http\Client\PendingRequest
    {
        return Http::withHeaders([
            'Ocp-Apim-Subscription-Key' => $apiKey,
            'Accept' => 'application/json',
        ]);
    }

    private function extensionFromContentType(string $contentType): string
    {
        return match ($contentType) {
            'audio/wav', 'audio/wave' => 'wav',
            'audio/mpeg', 'audio/mp3' => 'mp3',
            'audio/ogg' => 'ogg',
            'audio/flac' => 'flac',
            default => 'wav',
        };
    }
}
