const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

const db = admin.firestore();

exports.sendBookingConfirmation = functions.firestore
  .document("bookings/{bookingId}")
  .onCreate(async (snap, context) => {
    const booking = snap.data();
    const bookingId = context.params.bookingId;

    try {
      const userDoc = await db.collection("users").doc(booking.userId).get();
      const user = userDoc.exists ? userDoc.data() : null;

      const emailHtml = generateBookingConfirmationEmail(
        booking,
        bookingId,
        user,
      );

      await db.collection("mail").add({
        to: booking.email || (user ? user.email : ""),
        message: {
          subject: `Booking Confirmation - Uppaveli Beach Hotel #${bookingId.substring(0, 8)}`,
          html: emailHtml,
        },
      });

      await sendAdminNotification(booking, bookingId, user);

      return null;
    } catch (error) {
      console.error("Error sending booking confirmation:", error);
      return null;
    }
  });

async function sendAdminNotification(booking, bookingId, user) {
  const adminEmail = "YOUR_ADMIN_EMAIL@example.com";

  const adminHtml = generateAdminNotificationEmail(booking, bookingId, user);

  return db.collection("mail").add({
    to: adminEmail,
    message: {
      subject: `New Booking Received - ${booking.roomName || "Room"}`,
      html: adminHtml,
    },
  });
}

function generateBookingConfirmationEmail(booking, bookingId, user) {
  const userName = user ? user.displayName : booking.guestName || "Guest";
  const userPhone = user ? user.phoneNumber : booking.phone || "N/A";

  return `
    <!DOCTYPE html>
    <html>
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <style>
        body { font-family: 'Arial', sans-serif; background-color: #f5f5f5; margin: 0; padding: 20px; }
        .container { max-width: 600px; margin: 0 auto; background: white; border-radius: 12px; overflow: hidden; box-shadow: 0 4px 12px rgba(0,0,0,0.1); }
        .header { background: linear-gradient(135deg, #D4AF37 0%, #C5A028 100%); padding: 30px 20px; text-align: center; color: white; }
        .header h1 { margin: 0; font-size: 28px; font-weight: 600; }
        .header p { margin: 10px 0 0 0; font-size: 14px; opacity: 0.95; }
        .content { padding: 30px 20px; }
        .booking-id { background: #f9f9f9; padding: 15px; border-radius: 8px; text-align: center; margin-bottom: 25px; border-left: 4px solid #D4AF37; }
        .booking-id strong { color: #D4AF37; font-size: 18px; }
        .details-table { width: 100%; border-collapse: collapse; margin: 20px 0; }
        .details-table tr { border-bottom: 1px solid #eee; }
        .details-table td { padding: 12px 8px; }
        .details-table td:first-child { font-weight: 600; color: #555; width: 40%; }
        .details-table td:last-child { color: #333; }
        .highlight { background: #fffbf0; padding: 20px; border-radius: 8px; border: 2px solid #D4AF37; margin: 20px 0; }
        .footer { background: #f9f9f9; padding: 20px; text-align: center; font-size: 13px; color: #666; }
        .button { display: inline-block; background: #D4AF37; color: white; padding: 12px 30px; text-decoration: none; border-radius: 6px; font-weight: 600; margin: 15px 0; }
      </style>
    </head>
    <body>
      <div class="container">
        <div class="header">
          <h1>Booking Confirmed</h1>
          <p>Thank you for choosing Uppaveli Beach Hotel</p>
        </div>
        <div class="content">
          <div class="booking-id">
            <strong>Booking Reference: ${bookingId.substring(0, 12).toUpperCase()}</strong>
          </div>
          <p>Dear ${userName},</p>
          <p>Your booking has been successfully confirmed! We're excited to welcome you to Uppaveli Beach Hotel.</p>
          <table class="details-table">
            <tr><td>Guest Name</td><td>${userName}</td></tr>
            <tr><td>Email</td><td>${booking.email || user?.email || "N/A"}</td></tr>
            <tr><td>Phone</td><td>${userPhone}</td></tr>
            <tr><td>Check-in</td><td>${formatDate(booking.checkIn)}</td></tr>
            <tr><td>Check-out</td><td>${formatDate(booking.checkOut)}</td></tr>
            <tr><td>Room</td><td>${booking.roomName || "Standard Room"}</td></tr>
            <tr><td>Guests</td><td>${booking.adults || 1} Adult(s), ${booking.children || 0} Child(ren)</td></tr>
            <tr><td><strong>Total Amount</strong></td><td><strong>LKR ${(booking.total || booking.price || 0).toLocaleString()}</strong></td></tr>
            <tr><td>Status</td><td style="color: #D4AF37; font-weight: 600;">Confirmed</td></tr>
          </table>
          <div class="highlight">
            <h3 style="margin-top: 0; color: #D4AF37;">Important Information</h3>
            <ul style="margin: 10px 0; padding-left: 20px;">
              <li>Check-in time: 2:00 PM</li>
              <li>Check-out time: 12:00 PM</li>
              <li>Please bring a valid ID for verification</li>
              <li>Cancellation policy applies as per our terms</li>
            </ul>
          </div>
          <p style="text-align: center;">
            <a href="https://uppavelihotel.com/bookings" class="button">View Booking Details</a>
          </p>
          <p>If you have any questions or special requests, please don't hesitate to contact us.</p>
          <p>We look forward to hosting you!</p>
          <p style="margin-top: 30px;">
            <strong>Uppaveli Beach Hotel Team</strong><br>
            +94 26 222 3456<br>
            info@uppavelihotel.com
          </p>
        </div>
        <div class="footer">
          <p>This is an automated confirmation email. Please do not reply to this email.</p>
          <p>&copy; 2026 Uppaveli Beach Hotel. All rights reserved.</p>
        </div>
      </div>
    </body>
    </html>
  `;
}

function generateAdminNotificationEmail(booking, bookingId, user) {
  const userName = user ? user.displayName : booking.guestName || "Guest";
  const userPhone = user ? user.phoneNumber : booking.phone || "N/A";

  return `
    <!DOCTYPE html>
    <html>
    <head>
      <meta charset="utf-8">
      <style>
        body { font-family: Arial, sans-serif; background-color: #f5f5f5; margin: 0; padding: 20px; }
        .container { max-width: 600px; margin: 0 auto; background: white; border-radius: 8px; overflow: hidden; }
        .header { background: #D4AF37; padding: 20px; color: white; }
        .content { padding: 20px; }
        table { width: 100%; border-collapse: collapse; }
        td { padding: 8px; border-bottom: 1px solid #eee; }
        .label { font-weight: bold; width: 40%; }
      </style>
    </head>
    <body>
      <div class="container">
        <div class="header">
          <h2 style="margin: 0;">New Booking Received</h2>
        </div>
        <div class="content">
          <p><strong>Booking ID:</strong> ${bookingId}</p>
          <table>
            <tr><td class="label">Guest</td><td>${userName}</td></tr>
            <tr><td class="label">Email</td><td>${booking.email || user?.email || "N/A"}</td></tr>
            <tr><td class="label">Phone</td><td>${userPhone}</td></tr>
            <tr><td class="label">Check-in</td><td>${formatDate(booking.checkIn)}</td></tr>
            <tr><td class="label">Check-out</td><td>${formatDate(booking.checkOut)}</td></tr>
            <tr><td class="label">Room</td><td>${booking.roomName || "N/A"}</td></tr>
            <tr><td class="label">Guests</td><td>${booking.adults || 1} Adults, ${booking.children || 0} Children</td></tr>
            <tr><td class="label">Total</td><td>LKR ${(booking.total || 0).toLocaleString()}</td></tr>
          </table>
        </div>
        <p style="padding: 20px; text-align: center; background: #f9f9f9; margin: 0;">
          Login to admin panel to manage this booking.
        </p>
      </div>
    </body>
    </html>
  `;
}

function formatDate(timestamp) {
  if (!timestamp) return "N/A";

  try {
    const date = timestamp.toDate ? timestamp.toDate() : new Date(timestamp);
    return date.toLocaleDateString("en-US", {
      weekday: "short",
      year: "numeric",
      month: "short",
      day: "numeric",
    });
  } catch (error) {
    return timestamp.toString();
  }
}

exports.sendPushNotification = functions.firestore
  .document("notifications/{notificationId}")
  .onCreate(async (snap, context) => {
    const notification = snap.data();
    const notificationId = context.params.notificationId;

    if (notification.isActive === false) {
      return null;
    }

    try {
      const tokensSnapshot = await db.collection("user_tokens").get();

      if (tokensSnapshot.empty) {
        return null;
      }

      const tokens = [];
      tokensSnapshot.forEach((doc) => {
        const data = doc.data();
        if (data.token) {
          tokens.push(data.token);
        }
      });

      if (tokens.length === 0) {
        return null;
      }

      const message = {
        notification: {
          title: notification.title || "New Notification",
          body: notification.message || "",
        },
        data: {
          notificationId: notificationId,
          click_action: "FLUTTER_NOTIFICATION_CLICK",
        },
        tokens: tokens,
      };

      const response = await admin.messaging().sendEachForMulticast(message);

      const invalidTokens = [];
      response.responses.forEach((resp, idx) => {
        if (!resp.success) {
          const errorCode = resp.error?.code;
          if (
            errorCode === "messaging/invalid-registration-token" ||
            errorCode === "messaging/registration-token-not-registered"
          ) {
            invalidTokens.push(tokens[idx]);
          }
        }
      });

      if (invalidTokens.length > 0) {
        const batch = db.batch();
        const tokensToDelete = await db
          .collection("user_tokens")
          .where("token", "in", invalidTokens)
          .get();

        tokensToDelete.forEach((doc) => {
          batch.delete(doc.ref);
        });

        await batch.commit();
      }

      return null;
    } catch (error) {
      console.error("Error sending push notification:", error);
      return null;
    }
  });
