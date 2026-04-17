const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.onPartnerConnect = functions.firestore
  .document("users/{userId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    if (before.partnerId === after.partnerId) return null;

    // Yeni partner bağlandı
    if (!before.partnerId && after.partnerId) {
      const partnerDoc = await admin.firestore()
        .collection("users").doc(after.partnerId).get();
      const partnerToken = partnerDoc.data()?.fcmToken;
      const myName = after.displayName || "Biri";

      if (partnerToken) {
        await admin.messaging().send({
          token: partnerToken,
          notification: {
            title: "Yeni Bağlantı! 🤝",
            body: `${myName} ile bağlantı kuruldu!`,
          },
        });
      }
    }

    // Partner bağlantısı kesildi
    if (before.partnerId && !after.partnerId) {
      const partnerDoc = await admin.firestore()
        .collection("users").doc(before.partnerId).get();
      const partnerToken = partnerDoc.data()?.fcmToken;
      const myName = before.displayName || "Biri";

      if (partnerToken) {
        await admin.messaging().send({
          token: partnerToken,
          notification: {
            title: "Bağlantı Kesildi",
            body: `${myName} bağlantıyı kesti.`,
          },
        });
      }
    }

    return null;
  });

exports.onNewProof = functions.firestore
  .document("proofLogs/{logId}")
  .onCreate(async (snap, context) => {
    const data = snap.data();
    const receiverDoc = await admin.firestore()
      .collection("users").doc(data.receiverId).get();
    const receiverToken = receiverDoc.data()?.fcmToken;
    const senderDoc = await admin.firestore()
      .collection("users").doc(data.senderId).get();
    const senderName = senderDoc.data()?.displayName || "Partnerin";

    if (receiverToken) {
      await admin.messaging().send({
        token: receiverToken,
        notification: {
          title: "Yeni Kanıt! 📸",
          body: `${senderName} kanıt gönderdi! 🔥 ${data.streakAtTime} günlük seri!`,
        },
      });
    }

    return null;
  });