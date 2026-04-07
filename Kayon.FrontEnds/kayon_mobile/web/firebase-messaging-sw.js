importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js');

// Firebase configuration
const firebaseConfig = {
  apiKey: "REPLACE_ME_FIREBASE_API_KEY",
  authDomain: "kayon-536a2.firebaseapp.com",
  projectId: "kayon-536a2",
  storageBucket: "kayon-536a2.firebasestorage.app",
  messagingSenderId: "1021814915289",
  appId: "1:1021814915289:web:placeholder"
};

// Initialize Firebase
firebase.initializeApp(firebaseConfig);

// Retrieve Firebase Messaging instance
const messaging = firebase.messaging();

// Handle background messages
messaging.onBackgroundMessage((payload) => {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  const notificationTitle =
    (payload.notification && payload.notification.title) ||
    (payload.data && (payload.data.title || payload.data.Title)) ||
    'Notification';
  const notificationOptions = {
    body:
      (payload.notification && payload.notification.body) ||
      (payload.data && (payload.data.body || payload.data.message || payload.data.Message)) ||
      '',
    icon: '/icons/Icon-192.png',
    data: payload.data || {}
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
