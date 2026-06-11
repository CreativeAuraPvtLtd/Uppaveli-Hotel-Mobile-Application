const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

function getProjectId() {
  if (process.env.GCLOUD_PROJECT || process.env.GOOGLE_CLOUD_PROJECT) {
    return process.env.GCLOUD_PROJECT || process.env.GOOGLE_CLOUD_PROJECT;
  }

  try {
    const firebasercPath = path.join(__dirname, '..', '.firebaserc');
    if (fs.existsSync(firebasercPath)) {
      const firebaserc = JSON.parse(fs.readFileSync(firebasercPath, 'utf8'));
      if (firebaserc.projects && firebaserc.projects.default) {
        return firebaserc.projects.default;
      }
    }
  } catch (error) {
    console.warn('Could not read .firebaserc:', error.message);
  }

  return null;
}

if (!admin.apps.length) {
  const projectId = getProjectId();

  if (projectId) {
    console.log(`Using Firebase project: ${projectId}`);
    admin.initializeApp({ projectId });
  } else {
    console.error('Could not determine Firebase project ID.');
    console.error('Set GCLOUD_PROJECT env var or ensure .firebaserc exists.');
    process.exit(1);
  }
}

const db = admin.firestore();

/**
 * Seed app_versions collection with the "current" document.
 * Run from functions folder: node seed-app-version.js
 */
async function seedAppVersion() {
  const currentVersion = {
    version: '1.0.5',
    buildNumber: 11,
    isMandatory: false,
    updateMessage: 'Bug fixes and performance improvements.',
    updateUrl: '',
    releaseDate: admin.firestore.FieldValue.serverTimestamp(),
  };

  try {
    await db.collection('app_versions').doc('current').set(currentVersion, {
      merge: true,
    });
    console.log('app_versions/current created/updated:', currentVersion);
  } catch (error) {
    console.error('Error seeding app version:', error);
    throw error;
  }
}

seedAppVersion()
  .then(() => {
    console.log('Done.');
    process.exit(0);
  })
  .catch((error) => {
    console.error('Error:', error);
    process.exit(1);
  });
