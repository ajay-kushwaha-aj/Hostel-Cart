import { onRequest } from 'firebase-functions/v2/https';

/**
 * Lightweight HTTPS health check endpoint for uptime monitoring.
 * Returns only non-sensitive service status metadata.
 */
export const healthCheck = onRequest((req, res) => {
  if (req.method !== 'GET' && req.method !== 'HEAD') {
    res.status(405).json({ status: 'method_not_allowed' });
    return;
  }
  res.status(200).json({
    service: 'hostelcart-functions',
    status: 'ok',
    timestamp: new Date().toISOString(),
  });
});
