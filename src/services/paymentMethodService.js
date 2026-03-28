const ordsClient = require('../config/ordsClient');

const addPaymentMethod = async ({ p_user_id, p_card_type, p_last_four, p_expiry_date, p_stripe_token }) => {
  const payload = {
    userId: p_user_id,
    cardType: p_card_type,
    lastFour: p_last_four,
    expiryDate: p_expiry_date,
    stripeToken: p_stripe_token
  };

  const response = await ordsClient.post('/payment-methods', payload);
  return response.data.paymentMethodId;
};

module.exports = {
  addPaymentMethod
};
