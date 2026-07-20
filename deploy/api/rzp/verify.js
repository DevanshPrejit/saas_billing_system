/**
 * POST /api/rzp/verify
 *
 * Success path body (from Checkout handler):
 *   { paymentId, razorpay_order_id, razorpay_payment_id, razorpay_signature }
 * Cancel path body (user dismissed the modal):
 *   { paymentId, cancelled: true }
 *
 * Verifies Razorpay's HMAC-SHA256 signature:
 *   expected = HMAC_SHA256(order_id + "|" + payment_id, key_secret)
 * then settles the payment in Oracle via ORDS. The DB procedure
 * (proc_settle_payment) is idempotent, so replays of this call are safe.
 */
import crypto from 'crypto';

async function settleInOracle(paymentId, txnRef, success, failureReason) {
  const resp = await fetch(`${process.env.ORDS_BASE}/payments/settle`, {
    method: 'POST',
    headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'User-Agent': 'Mozilla/5.0 (compatible; billing-ops-vercel/1.0)',
        'X-Api-Secret': process.env.ORDS_API_SECRET,
      },
    body: JSON.stringify({
      payment_id: paymentId,
      gateway_txn_ref: txnRef,
      success: success ? 'Y' : 'N',
      failure_reason: failureReason || null,
    }),
  });
  const data = await resp.json();
  if (!resp.ok) throw new Error(data.message || 'Settle failed');
  return data; // { result: "SETTLED" | "FAILED" | "ALREADY_SETTLED" }
}

export default async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ message: 'Method not allowed' });
  }

  const {
    paymentId,
    cancelled,
    razorpay_order_id,
    razorpay_payment_id,
    razorpay_signature,
  } = req.body || {};

  if (!paymentId) {
    return res.status(400).json({ message: 'paymentId is required' });
  }

  try {
    // ---- Cancel path: user closed the Checkout modal ----
    // Settle as FAILED so the PENDING row doesn't block re-initiation
    // (proc_initiate_payment allows only one in-flight attempt per invoice).
    if (cancelled) {
      const data = await settleInOracle(
        paymentId,
        `cancelled_${paymentId}_${Date.now()}`,   // unique synthetic ref
        false,
        'Checkout dismissed by user'
      );
      return res.status(200).json({ result: data.result, cancelled: true });
    }

    if (!razorpay_order_id || !razorpay_payment_id || !razorpay_signature) {
      return res.status(400).json({ message: 'Missing Razorpay verification fields' });
    }

    // ---- Verify the signature ----
    const expected = crypto
      .createHmac('sha256', process.env.RAZORPAY_KEY_SECRET)
      .update(`${razorpay_order_id}|${razorpay_payment_id}`)
      .digest('hex');

    // timingSafeEqual prevents timing side-channel comparison attacks
    const valid =
      expected.length === razorpay_signature.length &&
      crypto.timingSafeEqual(Buffer.from(expected), Buffer.from(razorpay_signature));

    if (!valid) {
      // Record the attempt as FAILED — a bad signature means the "success"
      // claim didn't come from Razorpay. Do NOT mark anything paid.
      await settleInOracle(
        paymentId,
        `sigfail_${paymentId}_${Date.now()}`,
        false,
        'Signature verification failed'
      );
      return res.status(400).json({ message: 'Invalid payment signature' });
    }

    // ---- Signature valid: atomic settle in Oracle ----
    const data = await settleInOracle(paymentId, razorpay_payment_id, true, null);
    return res.status(200).json({ result: data.result });
  } catch (err) {
    console.error('verify error:', err);
    return res.status(500).json({ message: 'Internal error verifying payment' });
  }
}