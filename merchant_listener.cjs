const express = require('express');
const app = express();
app.use(express.json());

app.post('/webhooks', (req, res) => {
    console.log('\n--- 📦 Webhook Received! ---');
    console.log('Event Type:', req.body.event || req.body.event_type || 'Unknown');
    console.log('Full Payload:', JSON.stringify(req.body, null, 2));
    
    // Always send 200 OK so the worker stops retrying
    res.status(200).send('OK');
    console.log('✅ Sent 200 OK back to Gateway');
});

app.listen(9000, '0.0.0.0', () => {
    console.log('🚀 Merchant Listener active on port 9000');
});