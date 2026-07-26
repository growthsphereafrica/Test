<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class SmsService
{
    private string $provider;
    private array $hubtelConfig;
    private array $twilioConfig;

    public function __construct()
    {
        $this->provider = config('sms.provider', 'hubtel');
        $this->hubtelConfig = config('sms.hubtel', []);
        $this->twilioConfig = config('sms.twilio', []);
    }

    public function send(string $phone, string $message): bool
    {
        return match ($this->provider) {
            'hubtel' => $this->sendViaHubtel($phone, $message),
            'twilio' => $this->sendViaTwilio($phone, $message),
            default => false,
        };
    }

    private function sendViaHubtel(string $phone, string $message): bool
    {
        try {
            $apiKey = $this->hubtelConfig['api_key'] ?? '';
            $apiSecret = $this->hubtelConfig['api_secret'] ?? '';
            $senderId = $this->hubtelConfig['sender_id'] ?? 'BusinessPadi';

            $response = Http::withBasicAuth($apiKey, $apiSecret)
                ->timeout(15)
                ->post('https://sms.hubtel.com/v1/messages/send', [
                    'sender' => $senderId,
                    'receiver' => $phone,
                    'message' => $message,
                ]);

            $response->throw();

            return true;
        } catch (\Throwable $e) {
            Log::error('Hubtel SMS failed', [
                'phone' => $phone,
                'error' => $e->getMessage(),
            ]);

            return false;
        }
    }

    private function sendViaTwilio(string $phone, string $message): bool
    {
        try {
            $accountSid = $this->twilioConfig['account_sid'] ?? '';
            $authToken = $this->twilioConfig['auth_token'] ?? '';
            $from = $this->twilioConfig['from'] ?? '';

            $url = sprintf(
                'https://api.twilio.com/2010-04-01/Accounts/%s/Messages.json',
                $accountSid
            );

            $response = Http::withBasicAuth($accountSid, $authToken)
                ->timeout(15)
                ->asForm()
                ->post($url, [
                    'From' => $from,
                    'To' => $phone,
                    'Body' => $message,
                ]);

            $response->throw();

            return true;
        } catch (\Throwable $e) {
            Log::error('Twilio SMS failed', [
                'phone' => $phone,
                'error' => $e->getMessage(),
            ]);

            return false;
        }
    }
}
