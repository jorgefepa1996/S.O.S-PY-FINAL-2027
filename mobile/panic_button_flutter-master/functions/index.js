const functions = require('firebase-functions');
const admin = require('firebase-admin');
const { Resend } = require('resend');
const fs = require('fs');
const path = require('path');

admin.initializeApp();

// Configura tu API Key de Resend. 
// Recomendado: usar firebase functions:config:set resend.key="TU_KEY"
const resend = new Resend(functions.config().resend ? functions.config().resend.key : 're_placeholder');

exports.sendCustomPasswordReset = functions.https.onCall(async (data, context) => {
  const email = data.email;
  
  if (!email) {
    throw new functions.https.HttpsError('invalid-argument', 'El email es obligatorio.');
  }

  try {
    // 1. Generar el link de recuperación oficial de Firebase
    const link = await admin.auth().generatePasswordResetLink(email);
    
    // 2. Cargar la plantilla HTML
    const templatePath = path.join(__dirname, 'email_template.html');
    let htmlContent = fs.readFileSync(templatePath, 'utf8');
    
    // 3. Reemplazar el placeholder del link
    htmlContent = htmlContent.replace(/{{reset_link}}/g, link);
    
    // 4. Enviar el correo con Resend
    const { data: resendData, error } = await resend.emails.send({
      from: 'Panic Button System <onboarding@resend.dev>', // Cambiar a dominio verificado en producción
      to: [email],
      subject: 'Recuperación de Contraseña - Panic Button',
      html: htmlContent,
    });

    if (error) {
      console.error('Error de Resend:', error);
      throw new Error(error.message);
    }

    return { 
      success: true, 
      message: 'Email enviado correctamente' 
    };
  } catch (error) {
    console.error('Error enviando email de recuperación:', error);
    throw new functions.https.HttpsError('internal', 'No se pudo enviar el correo de recuperación: ' + error.message);
  }
});
