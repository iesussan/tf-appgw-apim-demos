const { app } = require('@azure/functions');

app.http('hello-function', {
    methods: ['GET'],
    authLevel: 'anonymous',
    route: 'hello-function',
    handler: async (request, context) => {
        context.log('HTTP trigger function processed a request.');

        // Simple Hello World response
        return {
            status: 200,
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                message: "Hello from Hello Function",
                timestamp: new Date().toISOString(),
                method: request.method,
                url: request.url,
                functionName: "hello-function"
            })
        };
    }
});
