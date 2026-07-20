/**
 * POST /api/rzp/create-order
 * body: { invoiceId, paymentMethodId }
 *
 * 1. Calls ORDS  POST /payments/initiate  -> creates PENDING payment row,
 *    returns our payment_id + authoritative amount (never trust the browser
 *    for amounts).
 * 2. Creates a Razorpay Order for that amount (server-side; needs key_secret).
 * 3. Returns what the Checkout widget needs.
 *
 * Env vars (Vercel > Project > Settings > Environment Variables):
 *   RAZORPAY_KEY_ID      rzp_test_...
 *   RAZORPAY_KEY_SECRET  (test secret)
 *   ORDS_BASE            https://oracleapex.com/ords/saas_billing_system/billing
 *   ORDS_API_SECRET      same value as BILLING_CONFIG.ORDS_API_SECRET
 */
export default async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ message: 'Method not allowed' });
  }

  const { invoiceId, paymentMethodId } = req.body || {};
  if (!invoiceId || !paymentMethodId) {
    return res.status(400).json({ message: 'invoiceId and paymentMethodId are required' });
  }

  try {
    // ---- 1) Initiate in Oracle (source of truth for the amount) ----
    const initResp = await fetch(`${process.env.ORDS_BASE}/payments/initiate`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'User-Agent': 'Mozilla/5.0 (compatible; billing-ops-vercel/1.0)',
        'X-Api-Secret': process.env.ORDS_API_SECRET,
      },
      body: JSON.stringify({
        invoice_id: invoiceId,
        payment_method_id: paymentMethodId,
      }),
    });
    const initText = await initResp.text();
    let init;
    try {
      init = JSON.parse(initText);
    } catch {
      console.error('ORDS returned non-JSON, status', initResp.status, ':', initText.slice(0, 200));
      return res.status(502).json({
        message: `ORDS returned ${initResp.status} with non-JSON body — check ORDS_BASE`,
      });
    }
    if (!initResp.ok) {
      return res.status(400).json({ message: init.message || 'Payment initiation failed' });
    }

    // ---- 2) Create the Razorpay order ----
    // NOTE: test-mode Razorpay accounts accept INR out of the box; other
    // currencies need account activation. For the demo we create the order
    // in INR using the invoice's numeric amount directly (no FX) — be
    // upfront about this simplification in the README.
    const auth = Buffer.from(
      `${process.env.RAZORPAY_KEY_ID}:${process.env.RAZORPAY_KEY_SECRET}`
    ).toString('base64');

    const orderResp = await fetch('https://api.razorpay.com/v1/orders', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Basic ${auth}`,
      },
      body: JSON.stringify({
        amount: Math.round(init.amount * 100),   // smallest currency unit (paise)
        currency: 'INR',
        receipt: `payment_${init.paymentId}`,
        notes: { invoice_id: String(invoiceId), oracle_payment_id: String(init.paymentId) },
      }),
    });
    const order = await orderResp.json();
    if (!orderResp.ok) {
      return res.status(502).json({ message: order?.error?.description || 'Razorpay order creation failed' });
    }

    // ---- 3) Give the widget what it needs (never the secret) ----
    return res.status(200).json({
      orderId: order.id,
      razorpayKeyId: process.env.RAZORPAY_KEY_ID,
      paymentId: init.paymentId,
      amount: order.amount,
      currency: order.currency,
    });
  } catch (err) {
    console.error('create-order error:', err);
    return res.status(500).json({ message: 'Internal error creating order' });
  }
}