/**
 * Nexus Billing API Client
 * Calls Oracle APEX ORDS REST module `billing.v1` directly (no Node proxy).
 */

const API_URL = 'https://oracleapex.com/ords/saas_billing_system/billing';

const API = {

    async request(endpoint, options = {}) {
        const url = `${API_URL}${endpoint}`;
        try {
            const response = await fetch(url, {
                headers: {
                    'Content-Type': 'application/json',
                    ...options.headers
                },
                ...options
            });

            if (!response.ok) {
                let message = `HTTP ${response.status}`;
                const rawBody = await response.text();

                if (rawBody) {
                    try {
                        const errJson = JSON.parse(rawBody);
                        message = errJson.message || errJson.error || message;
                    } catch (parseError) {
                        message = rawBody;
                    }
                }

                throw new Error(message);
            }

            const payload = await response.json();

            if (payload && typeof payload === 'object' && 'success' in payload && 'data' in payload) {
                return payload;
            }

            return { success: true, data: payload };
        } catch (error) {
            console.error(`API Error on ${endpoint}:`, error);
            throw error;
        }
    },

    // --- USER APIS ---
    async createUser(name, email, phone, country) {
        const defaultTimezone = Intl.DateTimeFormat().resolvedOptions().timeZone || 'UTC';
        return this.request('/users', {
            method: 'POST',
            body: JSON.stringify({ 
                name, 
                email, 
                phone: phone || '000-000-0000', 
                country: country || 'United States',
                timezone: defaultTimezone 
            })
        });
    },

    async getAllUsers() {
        const result = await this.request('/users?limit=1000');
        result.data = result.data.items || [];
        return result;
    },

    async updateUserStatus(userId, status) {
        return this.request(`/users/${userId}/status`, {
            method: 'PUT',
            body: JSON.stringify({ status })
        });
    },

    // --- PAYMENT METHOD APIS ---
    async addPaymentMethod(userId, cardType, provider, lastFour) {
        return this.request('/payment-methods', {
            method: 'POST',
            body: JSON.stringify({
                userid: userId,
                cardtype: cardType,
                provider: provider,
                lastfour: lastFour
            })
        });
    },

    // --- SUBSCRIPTION APIS ---
    async createSubscription(userId, planId) {
        return this.request('/subscriptions', {
            method: 'POST',
            body: JSON.stringify({ userid: userId, planid: planId })
        });
    },

    async getActiveSubscriptions() {
        const result = await this.request('/subscriptions/active?limit=1000');
        result.data = result.data.items || [];
        return result;
    },

    async cancelSubscription(subscriptionId) {
        return this.request(`/subscriptions/${subscriptionId}/cancel`, {
            method: 'POST',
            body: JSON.stringify({})
        });
    },

    // --- INVOICE APIS ---
    async generateInvoice(subscriptionId) {
        return this.request('/invoices/generate', {
            method: 'POST',
            body: JSON.stringify({ subscriptionid: subscriptionId })
        });
    },

    async getPendingInvoices() {
        const result = await this.request('/invoices/pending?limit=1000');
        result.data = result.data.items || [];
        return result;
    },

    // --- PAYMENT APIS ---
    async processPayment(invoiceId, paymentMethodId, amount) {
        return this.request('/payments/process', {
            method: 'POST',
            body: JSON.stringify({ invoiceid: invoiceId, paymentmethodid: paymentMethodId })
        });
    },

    // --- DASHBOARD API ---
    async getDashboardMetrics() {
        const result = await this.request('/dashboard');
        const items = result.data.items || [];
        result.data = items.length > 0 ? items[0] : {};
        return result;
    }
};
