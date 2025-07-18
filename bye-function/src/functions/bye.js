const { app } = require('@azure/functions');

app.http('bye-function', {
    methods: ['GET'],
    authLevel: 'anonymous',
    route: 'bye-function',
    handler: async (request, context) => {
        context.log('HTTP trigger function processed a request.');

        // Simple Bye response
        return {
            status: 200,
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                message: "Goodbye! See you later!",
                timestamp: new Date().toISOString(),
                method: request.method,
                url: request.url,
                functionName: "bye-function"
            })
        };
    }
});
