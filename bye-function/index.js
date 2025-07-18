// Punto de entrada principal para Azure Functions
// Este archivo carga todas las funciones definidas en src/functions/

const { app } = require('@azure/functions');

// Cargar la función bye
require('./src/functions/bye');

module.exports = app;
