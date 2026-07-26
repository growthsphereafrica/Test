
SELECT cron.schedule(
  'send-notifications-hourly',
  '0 * * * *',
  $$
  SELECT
    net.http_post(
      url:='https://aohqkmjonzkqostnigea.supabase.co/functions/v1/send-notifications',
      headers:='{"Content-Type": "application/json", "Authorization": "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFvaHFrbWpvbnprcW9zdG5pZ2VhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzA4MTYzNDMsImV4cCI6MjA4NjM5MjM0M30.QHAK5iRwoEf-9sFhCxaMxRaCopMHICiANARFYsD6lPU"}'::jsonb,
      body:='{}'::jsonb
    ) as request_id;
  $$
);
