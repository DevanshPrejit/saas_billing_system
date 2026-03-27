const paymentMethodService = require('../services/paymentMethodService');
const { sendSuccess } = require('../utils/response');

const addPaymentMethod = async (req, res, next) => {
  try {
    const { userId, cardType, lastFour, expiryDate, stripeToken } = req.body;

    // Basic validation
    if (!userId || !cardType || !lastFour || !expiryDate || !stripeToken) {
      const error = new Error('Missing required fields: userId, cardType, lastFour, expiryDate, stripeToken');
      error.status = 400;
      throw error;
    }

    const paymentMethodId = await paymentMethodService.addPaymentMethod({
      p_user_id: userId,
      p_card_type: cardType,
      p_last_four: lastFour,
      p_expiry_date: expiryDate, // "YYYY-MM" format string
      p_stripe_token: stripeToken
    });

    sendSuccess(res, { paymentMethodId, userId, cardType, lastFour }, 'Payment method added successfully', 201);
  } catch (err) {
    next(err);
  }
};

module.exports = {
  addPaymentMethod
};
