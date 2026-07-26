<?php

namespace App\Exceptions;

use RuntimeException;

class ApiException extends RuntimeException
{
    protected int $statusCode;
    protected string $errorCode;

    public function __construct(int $statusCode, string $message, string $errorCode = 'API_ERROR')
    {
        parent::__construct($message);

        $this->statusCode = $statusCode;
        $this->errorCode = $errorCode;
    }

    public function getStatus(): int
    {
        return $this->statusCode;
    }

    public function getErrorCode(): string
    {
        return $this->errorCode;
    }

    public static function notFound(string $message = 'Resource not found'): static
    {
        return new static(404, $message, 'NOT_FOUND');
    }

    public static function forbidden(string $message = 'Forbidden'): static
    {
        return new static(403, $message, 'FORBIDDEN');
    }

    public static function unprocessable(string $message = 'Unprocessable entity'): static
    {
        return new static(422, $message, 'UNPROCESSABLE');
    }

    public static function conflict(string $message = 'Resource conflict'): static
    {
        return new static(409, $message, 'CONFLICT');
    }

    public static function badRequest(string $message = 'Bad request'): static
    {
        return new static(400, $message, 'BAD_REQUEST');
    }

    public static function unauthorized(string $message = 'Unauthorized'): static
    {
        return new static(401, $message, 'UNAUTHORIZED');
    }

    public static function tooManyRequests(string $message = 'Too many requests'): static
    {
        return new static(429, $message, 'TOO_MANY_REQUESTS');
    }
}
