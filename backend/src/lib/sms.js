// Twilio SMS sender (REST API via fetch — no SDK dependency).
// Config (env):
//   TWILIO_ACCOUNT_SID      AC... account SID (required to send)
//   TWILIO_AUTH_TOKEN       or TWILIO_API_KEY_SECRET with TWILIO_API_KEY_SID=SK...
//   TWILIO_FROM_NUMBER      E.164 sender, e.g. +14155238886
//   TWILIO_MESSAGING_SERVICE_SID  MG... (alternative to FROM_NUMBER)
// Returns { sent, sid?, error?, configured }

function twilioConfig() {
  const accountSid = process.env.TWILIO_ACCOUNT_SID || '';
  const apiKeySid = process.env.TWILIO_API_KEY_SID || '';
  const apiKeySecret = process.env.TWILIO_API_KEY_SECRET || '';
  const authToken = process.env.TWILIO_AUTH_TOKEN || '';
  const fromNumber = process.env.TWILIO_FROM_NUMBER || '';
  const messagingServiceSid = process.env.TWILIO_MESSAGING_SERVICE_SID || '';

  const authUser = apiKeySid || accountSid;
  const authPass = apiKeySecret || authToken;
  const configured = Boolean(accountSid && authUser && authPass && (fromNumber || messagingServiceSid));
  return { accountSid, authUser, authPass, fromNumber, messagingServiceSid, configured };
}

async function sendSms(to, body) {
  const cfg = twilioConfig();
  if (!cfg.configured) {
    return { sent: false, configured: false, error: 'Twilio not configured (need TWILIO_ACCOUNT_SID, auth token/key and TWILIO_FROM_NUMBER or TWILIO_MESSAGING_SERVICE_SID)' };
  }
  try {
    const form = new URLSearchParams({ To: to, Body: body });
    if (cfg.messagingServiceSid) form.set('MessagingServiceSid', cfg.messagingServiceSid);
    else form.set('From', cfg.fromNumber);

    const res = await fetch(`https://api.twilio.com/2010-04-01/Accounts/${cfg.accountSid}/Messages.json`, {
      method: 'POST',
      headers: {
        Authorization: 'Basic ' + Buffer.from(`${cfg.authUser}:${cfg.authPass}`).toString('base64'),
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: form.toString(),
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok) {
      return { sent: false, configured: true, error: data.message || `Twilio HTTP ${res.status}` };
    }
    return { sent: true, configured: true, sid: data.sid };
  } catch (e) {
    return { sent: false, configured: true, error: e.message };
  }
}

module.exports = { sendSms, twilioConfig };
