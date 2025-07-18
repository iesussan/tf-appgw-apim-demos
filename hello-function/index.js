// Punto de entrada principal para Azure Functions
// Este archivo carga todas las funciones definidas en src/functions/

const { app } = require('@azure/functions');

// Cargar la función hello
require('./src/functions/hello');

module.exports = app;
