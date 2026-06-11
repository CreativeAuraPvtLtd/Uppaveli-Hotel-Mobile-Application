const admin = require('firebase-admin');

if (!admin.apps.length) {
    admin.initializeApp();
}

const db = admin.firestore();

async function seedAdmins() {
    const adminUIDs = [
        'YOUR_ADMIN_UID_HERE',
    ];

    for (const uid of adminUIDs) {
        try {
            await db.collection('admins').doc(uid).set({
                isAdmin: true,
                createdAt: admin.firestore.FieldValue.serverTimestamp(),
            }, { merge: true });

            console.log(`Admin created/updated: ${uid}`);
        } catch (error) {
            console.error(`Error creating admin ${uid}:`, error);
        }
    }

    console.log('Admin seeding complete.');
}

seedAdmins()
    .then(() => {
        console.log('Done.');
        process.exit(0);
    })
    .catch((error) => {
        console.error('Error:', error);
        process.exit(1);
    });
