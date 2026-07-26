<?php

namespace App\Exceptions;

use Illuminate\Auth\AuthenticationException;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Foundation\Exceptions\Handler as ExceptionHandler;
use Illuminate\Http\JsonResponse;
use Illuminate\Validation\ValidationException;
use Illuminate\Http\Exceptions\TooManyRequestsException;
use Illuminate\Http\Exceptions\NotFoundHttpException;
use Symfony\Component\HttpKernel\Exception\MethodNotAllowedHttpException;
use Symfony\Component\HttpKernel\Exception\HttpException;
use Throwable;
use Closure;

class Handler extends ExceptionHandler
{
    protected $dontFlash = [
        'current_password',
        'password',
        'password_confirmation',
    ];

    public function register(): void
    {
        $this->renderable(function (ModelNotFoundException $e, $request) {
            if ($request->expectsJson() || $request->is('api/*')) {
                return $this->jsonResponse(
                    404,
                    'NOT_FOUND',
                    class_basename($e->getModel()) . ' not found'
                );
            }
        });

        $this->renderable(function (ValidationException $e, $request) {
            if ($request->expectsJson() || $request->is('api/*')) {
                return $this->jsonResponse(
                    422,
                    'VALIDATION_ERROR',
                    'Validation failed',
                    ['errors' => $e->errors()]
                );
            }
        });

        $this->renderable(function (AuthenticationException $e, $request) {
            if ($request->expectsJson() || $request->is('api/*')) {
                return $this->jsonResponse(401, 'UNAUTHORIZED', 'Unauthenticated');
            }
        });

        $this->renderable(function (AuthorizationException $e, $request) {
            if ($request->expectsJson() || $request->is('api/*')) {
                return $this->jsonResponse(403, 'FORBIDDEN', 'Forbidden');
            }
        });

        $this->renderable(function (NotFoundHttpException $e, $request) {
            if ($request->expectsJson() || $request->is('api/*')) {
                return $this->jsonResponse(404, 'NOT_FOUND', 'Endpoint not found');
            }
        });

        $this->renderable(function (MethodNotAllowedHttpException $e, $request) {
            if ($request->expectsJson() || $request->is('api/*')) {
                return $this->jsonResponse(405, 'METHOD_NOT_ALLOWED', 'Method not allowed');
            }
        });

        $this->renderable(function (TooManyRequestsException $e, $request) {
            if ($request->expectsJson() || $request->is('api/*')) {
                return $this->jsonResponse(429, 'TOO_MANY_REQUESTS', 'Too many requests. Please try again later.');
            }
        });

        $this->renderable(function (ApiException $e, $request) {
            if ($request->expectsJson() || $request->is('api/*')) {
                return $this->jsonResponse(
                    $e->getStatus(),
                    $e->getErrorCode(),
                    $e->getMessage()
                );
            }
        });

        $this->renderable(function (Throwable $e, $request) {
            if ($request->expectsJson() || $request->is('api/*')) {
                report($e);

                if (class_exists(\Sentry\State\Hub::class)) {
                    try {
                        \Sentry\State\Hub::getCurrent()->captureException($e);
                    } catch (Throwable) {
                    }
                }

                $message = app()->isProduction()
                    ? 'An unexpected error occurred. Please try again.'
                    : $e->getMessage();

                return $this->jsonResponse(500, 'INTERNAL_ERROR', $message);
            }
        });
    }

    protected function jsonResponse(int $status, string $code, string $message, array $extra = []): JsonResponse
    {
        $payload = [
            'success' => false,
            'error' => array_merge([
                'code' => $code,
                'message' => $message,
            ], $extra),
        ];

        return response()->json($payload, $status);
    }

    public function render($request, Throwable $e): JsonResponse
    {
        return parent::render($request, $e);
    }
}
