const swaggerDocument = {
  openapi: '3.0.0',
  info: {
    title: 'SaaS Subscription & Billing System API',
    version: '1.0.0',
    description: 'API orchestrating calls to core Oracle Database PL/SQL procedures.'
  },
  servers: [
    {
      url: 'http://localhost:3000/api',
      description: 'Local server'
    }
  ],
  paths: {
    '/users': {
      post: {
        summary: 'Create a new user',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  name: { type: 'string' },
                  email: { type: 'string' },
                  password: { type: 'string' }
                }
              }
            }
          }
        },
        responses: {
          '201': { description: 'User created' }
        }
      }
    },
    '/users/{id}/status': {
      patch: {
        summary: 'Update user status',
        parameters: [
          { name: 'id', in: 'path', required: true, schema: { type: 'integer' } }
        ],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  status: { type: 'string' }
                }
              }
            }
          }
        },
        responses: {
          '200': { description: 'Status updated' }
        }
      }
    },
    '/payment-methods': {
      post: {
        summary: 'Add a payment method',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  userId: { type: 'integer' },
                  cardType: { type: 'string' },
                  lastFour: { type: 'string' },
                  expiryDate: { type: 'string' },
                  stripeToken: { type: 'string' }
                }
              }
            }
          }
        },
        responses: {
          '201': { description: 'Payment method added' }
        }
      }
    },
    '/subscriptions': {
      post: {
        summary: 'Create a subscription',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  userId: { type: 'integer' },
                  planId: { type: 'integer' }
                }
              }
            }
          }
        },
        responses: {
          '201': { description: 'Subscription created' }
        }
      }
    },
    '/subscriptions/active': {
      get: {
        summary: 'Get active subscriptions',
        responses: {
          '200': { description: 'Success' }
        }
      }
    },
    '/subscriptions/{id}/cancel': {
      post: {
        summary: 'Cancel a subscription',
        parameters: [
          { name: 'id', in: 'path', required: true, schema: { type: 'integer' } }
        ],
        responses: {
          '200': { description: 'Subscription canceled' }
        }
      }
    },
    '/invoices/generate': {
      post: {
        summary: 'Generate an invoice',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  subscriptionId: { type: 'integer' }
                }
              }
            }
          }
        },
        responses: {
          '201': { description: 'Invoice generated' }
        }
      }
    },
    '/invoices/pending': {
      get: {
        summary: 'Get pending invoices',
        responses: {
          '200': { description: 'Success' }
        }
      }
    },
    '/payments/process': {
      post: {
        summary: 'Process a payment',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  invoiceId: { type: 'integer' },
                  paymentMethodId: { type: 'integer' },
                  amount: { type: 'number' }
                }
              }
            }
          }
        },
        responses: {
          '201': { description: 'Payment processed' }
        }
      }
    },
    '/dashboard': {
      get: {
        summary: 'Get dashboard summary',
        responses: {
          '200': { description: 'Success' }
        }
      }
    }
  }
};

module.exports = swaggerDocument;
