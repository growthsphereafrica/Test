<?php

use Illuminate\Support\Facades\Schedule;

Schedule::command('notifications:send')->hourly();
Schedule::command('pension:accumulate')->dailyAt('00:00');
Schedule::command('subscriptions:expire-trials')->dailyAt('06:00');
Schedule::command('referrals:generate-codes')->weekly();
