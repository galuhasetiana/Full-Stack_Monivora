<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use Illuminate\Auth\Notifications\VerifyEmail;
use Illuminate\Notifications\Messages\MailMessage;

class AppServiceProvider extends ServiceProvider
{
    public function boot(): void
    {
        // Kustomisasi email verifikasi MONIVORA
        VerifyEmail::toMailUsing(function ($notifiable, $url) {
            return (new MailMessage)
                ->subject('Verifikasi Email - MONIVORA')
                ->greeting('Halo ' . $notifiable->name . '!')
                ->line('Terima kasih telah mendaftar di MONIVORA.')
                ->line('Klik tombol di bawah untuk memverifikasi email Anda:')
                ->action('Verifikasi Email', $url)
                ->line('Link verifikasi ini akan kadaluarsa dalam 60 menit.')
                ->line('Jika Anda tidak membuat akun ini, abaikan email ini.')
                ->salutation('Salam, Tim MONIVORA');
        });
    }
}