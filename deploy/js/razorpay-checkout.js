/**
 * Razorpay Checkout integration for billing-admin.
 *
 * WIRING (2 edits to existing files):
 *
 * 1. deploy/index.html — add before your billing-admin.js script tag:
 *      <script src="https://checkout.razorpay.com/v1/checkout.js"></script>
 *      <script src="js/razorpay-checkout.js"></script>
 *
 * 2. js/billing-admin.js — in the 'Process payment' modal, add a second
 *    button next to the existing simulate button:
 *      <button type="button" class="add-card-btn" id="f-rzp">
 *        Pay with Razorpay (test mode)
 *      </button>
 *    and in the modal's wiring section:
 *      $('f-rzp').onclick = () => payWithRazorpay(invId, $('f-method').value, {
 *        onDone: (result) => { toast('Razorpay', result); refreshAll(); },
 *        onError: (msg) => modalError(msg),
 *      });
 *
 * The Vercel functions live at /api/rzp/* on the SAME origin as the
 * dashboard, so no CORS config is needed for them.
 */

async function payWithRazorpay(invoiceId, paymentMethodId, { onDone, onError } = {}) {
  const fail = (msg) => (onError ? onError(msg) : alert(msg));

  if (!invoiceId || !paymentMethodId) {
    return fail('Invoice ID and payment method ID are required.');
  }
  if (typeof Razorpay === 'undefined') {
    return fail('Razorpay Checkout script not loaded — check the script tag in index.html.');
  }

  // ---- 1) Create PENDING payment + Razorpay order (server-side) ----
  let order;
  try {
    const resp = await fetch('/api/rzp/create-order', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ invoiceId, paymentMethodId }),
    });
    order = await resp.json();
    if (!resp.ok) return fail(order.message || 'Could not create payment order.');
  } catch (e) {
    return fail('Network error creating order: ' + e.message);
  }

  // ---- 2) Open the Checkout modal ----
  const rzp = new Razorpay({
    key: order.razorpayKeyId,
    order_id: order.orderId,
    amount: order.amount,
    currency: order.currency,
    name: 'Nexus Billing',
    description: `Invoice payment (internal payment #${order.paymentId})`,

    // ---- 3a) Success: verify signature server-side, then settle ----
    handler: async (rzpResponse) => {
      try {
        const resp = await fetch('/api/rzp/verify', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            paymentId: order.paymentId,
            razorpay_order_id: rzpResponse.razorpay_order_id,
            razorpay_payment_id: rzpResponse.razorpay_payment_id,
            razorpay_signature: rzpResponse.razorpay_signature,
          }),
        });
        const data = await resp.json();
        if (!resp.ok) return fail(data.message || 'Payment verification failed.');
        if (onDone) onDone(data.result); // SETTLED | ALREADY_SETTLED
      } catch (e) {
        fail('Network error verifying payment: ' + e.message);
      }
    },

    // ---- 3b) Dismissed: release the in-flight PENDING attempt ----
    modal: {
      ondismiss: async () => {
        try {
          await fetch('/api/rzp/verify', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ paymentId: order.paymentId, cancelled: true }),
          });
        } catch (_) { /* best-effort; a stuck PENDING row is visible in the DB */ }
        if (onDone) onDone('CANCELLED');
      },
    },

    theme: { color: '#6366f1' },
  });

  // Razorpay reports declined cards here (before any settle happens server-side)
  rzp.on('payment.failed', (resp) => {
    // Checkout lets the user retry within the same modal; the final outcome
    // still arrives via handler (success) or ondismiss (gave up).
    console.warn('Razorpay payment attempt failed:', resp.error?.description);
  });

  rzp.open();
}